#!/bin/bash
# Runs one shell command on the instance as root through SSM Run Command (no SSH, no open ports,
# no Session Manager plugin needed) and prints its output.
#   infra/ssm.sh 'tail -5 /home/agent/logs/keeper.log'
set -euo pipefail
unset AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN
export AWS_PROFILE=personal-profile AWS_REGION=us-east-1
source "$(cd "$(dirname "$0")" && pwd)/state.env"
params=$(python3 -c 'import json,sys; print(json.dumps({"commands":[sys.argv[1]],"executionTimeout":["3600"]}))' "$1")
CID=$(aws ssm send-command --instance-ids "$IID" --document-name AWS-RunShellScript \
  --parameters "$params" --query Command.CommandId --output text)
while :; do
  sleep 4
  st=$(aws ssm get-command-invocation --command-id "$CID" --instance-id "$IID" --query Status --output text 2>/dev/null || echo Pending)
  case $st in Pending|InProgress|Delayed) ;; *) break ;; esac
done
aws ssm get-command-invocation --command-id "$CID" --instance-id "$IID" \
  --query '[StandardOutputContent, StandardErrorContent]' --output text
echo "[$st]"
