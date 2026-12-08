#!/bin/bash
# Removes everything launch.sh created. The bucket is copied to out/ first and deleted only with
# --delete-bucket. The budget (infra/budget.sh) is kept on purpose.
set -uo pipefail
unset AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN
export AWS_PROFILE=personal-profile AWS_REGION=us-east-1
HERE=$(cd "$(dirname "$0")" && pwd); ROOT=$(dirname "$HERE")
source "$HERE/state.env"

# Instances tagged for the project, whatever state.env says
IDS=$(aws ec2 describe-instances --filters Name=tag:project,Values=kimi-platformer \
  Name=instance-state-name,Values=pending,running,stopping,stopped --query 'Reservations[].Instances[].InstanceId' --output text)
if [ -n "$IDS" ]; then
  aws ec2 terminate-instances --instance-ids $IDS >/dev/null && aws ec2 wait instance-terminated --instance-ids $IDS
  echo "terminated $IDS"
fi
[ -n "${SG:-}" ] && aws ec2 delete-security-group --group-id "$SG" && echo "deleted $SG"

aws iam remove-role-from-instance-profile --instance-profile-name kimi-platformer-runner --role-name kimi-platformer-runner 2>/dev/null
aws iam delete-instance-profile --instance-profile-name kimi-platformer-runner 2>/dev/null
aws iam delete-role-policy --role-name kimi-platformer-runner --policy-name kimi-platformer 2>/dev/null
aws iam detach-role-policy --role-name kimi-platformer-runner --policy-arn arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore 2>/dev/null
aws iam delete-role --role-name kimi-platformer-runner 2>/dev/null && echo "deleted role kimi-platformer-runner"

mkdir -p "$ROOT/out/bucket"
aws s3 sync "s3://$BUCKET" "$ROOT/out/bucket" --only-show-errors && echo "copied s3://$BUCKET to out/bucket"
if [ "${1:-}" = "--delete-bucket" ]; then aws s3 rb "s3://$BUCKET" --force && echo "deleted $BUCKET"; fi

echo "left over (should be empty):"
aws resourcegroupstaggingapi get-resources --tag-filters Key=project,Values=kimi-platformer --query 'ResourceTagMappingList[].ResourceARN' --output text
