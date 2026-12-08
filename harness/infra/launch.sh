#!/bin/bash
# Creates everything for the run, tagged project=kimi-platformer, and starts the instance.
# Run only after the plan is approved. Teardown: infra/teardown.sh.
set -euo pipefail
unset AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN
export AWS_PROFILE=personal-profile AWS_REGION=us-east-1
HERE=$(cd "$(dirname "$0")" && pwd); ROOT=$(dirname "$HERE"); STATE=$HERE/state.env
TYPE=${TYPE:-c8g.16xlarge}
TAG='Key=project,Value=kimi-platformer'
ACCT=$(aws sts get-caller-identity --query Account --output text)
[ -f "$STATE" ] && source "$STATE"
BUCKET=${BUCKET:-kimi-platformer-$(openssl rand -hex 4)}
echo "BUCKET=$BUCKET" > "$STATE"

# 1. Bucket for checkpoints, logs and the final game (private)
aws s3api head-bucket --bucket "$BUCKET" 2>/dev/null || aws s3api create-bucket --bucket "$BUCKET" >/dev/null
aws s3api put-public-access-block --bucket "$BUCKET" --public-access-block-configuration \
  BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
aws s3api put-bucket-tagging --bucket "$BUCKET" --tagging 'TagSet=[{Key=project,Value=kimi-platformer}]'
aws s3 sync "$ROOT/keeper" "s3://$BUCKET/keeper" --only-show-errors

# 2. Instance role: Kimi K3.1 on Bedrock, its token metrics, this bucket, Session Manager. Nothing else.
cat > /tmp/kp-trust.json <<EOF
{"Version":"2012-10-17","Statement":[{"Effect":"Allow","Principal":{"Service":"ec2.amazonaws.com"},"Action":"sts:AssumeRole"}]}
EOF
cat > /tmp/kp-policy.json <<EOF
{"Version":"2012-10-17","Statement":[
 {"Effect":"Allow","Action":["bedrock:InvokeModel","bedrock:InvokeModelWithResponseStream"],"Resource":[
   "arn:aws:bedrock:*::foundation-model/moonshotai.kimi-k3.1",
   "arn:aws:bedrock:::foundation-model/moonshotai.kimi-k3.1",
   "arn:aws:bedrock:*:$ACCT:inference-profile/global.moonshotai.kimi-k3.1",
   "arn:aws:bedrock:*:$ACCT:inference-profile/us.moonshotai.kimi-k3.1"]},
 {"Effect":"Allow","Action":"bedrock:CallWithBearerToken","Resource":"*"},
 {"Effect":"Allow","Action":"cloudwatch:GetMetricData","Resource":"*"},
 {"Effect":"Allow","Action":"s3:ListBucket","Resource":"arn:aws:s3:::$BUCKET"},
 {"Effect":"Allow","Action":["s3:GetObject","s3:PutObject"],"Resource":"arn:aws:s3:::$BUCKET/*"}]}
EOF
aws iam get-role --role-name kimi-platformer-runner >/dev/null 2>&1 || {
  aws iam create-role --role-name kimi-platformer-runner --assume-role-policy-document file:///tmp/kp-trust.json --tags $TAG >/dev/null
  aws iam attach-role-policy --role-name kimi-platformer-runner --policy-arn arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore
  aws iam create-instance-profile --instance-profile-name kimi-platformer-runner --tags $TAG >/dev/null
  aws iam add-role-to-instance-profile --instance-profile-name kimi-platformer-runner --role-name kimi-platformer-runner
  sleep 12  # IAM propagation
}
aws iam put-role-policy --role-name kimi-platformer-runner --policy-name kimi-platformer --policy-document file:///tmp/kp-policy.json

# 3. Security group with no inbound rules (access is through Session Manager only)
VPC=$(aws ec2 describe-vpcs --filters Name=isDefault,Values=true --query 'Vpcs[0].VpcId' --output text)
SG=$(aws ec2 describe-security-groups --filters Name=group-name,Values=kimi-platformer Name=vpc-id,Values=$VPC --query 'SecurityGroups[0].GroupId' --output text)
[ "$SG" = "None" ] && SG=$(aws ec2 create-security-group --group-name kimi-platformer --description "kimi-platformer: no inbound" \
  --vpc-id "$VPC" --tag-specifications "ResourceType=security-group,Tags=[{$TAG}]" --query GroupId --output text)
echo "SG=$SG" >> "$STATE"

# 4. The instance
AMI=$(aws ssm get-parameter --name /aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-arm64 --query Parameter.Value --output text)
sed "s/__BUCKET__/$BUCKET/g" "$HERE/user-data.sh" > /tmp/kp-user-data.sh
IID=$(aws ec2 run-instances --image-id "$AMI" --instance-type "$TYPE" \
  --iam-instance-profile Name=kimi-platformer-runner --security-group-ids "$SG" \
  --instance-initiated-shutdown-behavior terminate --metadata-options HttpTokens=required \
  --block-device-mappings 'DeviceName=/dev/xvda,Ebs={VolumeSize=60,VolumeType=gp3,DeleteOnTermination=true}' \
  --user-data file:///tmp/kp-user-data.sh \
  --tag-specifications "ResourceType=instance,Tags=[{$TAG},{Key=Name,Value=kimi-platformer}]" "ResourceType=volume,Tags=[{$TAG}]" \
  --query 'Instances[0].InstanceId' --output text)
echo "IID=$IID" >> "$STATE"
echo "launched $IID ($TYPE) in us-east-1; bucket $BUCKET"
