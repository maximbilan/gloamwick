#!/bin/bash
# Account-wide spend alerts at $50 / $150 / $250 of gross monthly spend (credits NOT subtracted,
# otherwise the alerts would never fire). Sent to the same subscribers as the existing
# "My Monthly Cost Budget". Budgets lag real spend by hours; the live guard is keeper/cost.sh.
#   infra/budget.sh create | delete
set -euo pipefail
unset AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN
export AWS_PROFILE=personal-profile AWS_REGION=us-east-1
ACCT=$(aws sts get-caller-identity --query Account --output text)
NAME=kimi-platformer-alerts
if [ "${1:-}" = "delete" ]; then aws budgets delete-budget --account-id "$ACCT" --budget-name "$NAME" && echo "deleted $NAME"; exit; fi
[ "${1:-}" = "create" ] || { echo "usage: budget.sh create|delete"; exit 1; }
SUBS=$(aws budgets describe-subscribers-for-notification --account-id "$ACCT" --budget-name "My Monthly Cost Budget" \
  --notification NotificationType=ACTUAL,ComparisonOperator=GREATER_THAN,Threshold=100,ThresholdType=PERCENTAGE \
  --query 'Subscribers' --output json)
python3 - "$SUBS" > /tmp/kp-notifs.json <<'PY'
import json, sys
subs = json.loads(sys.argv[1])
print(json.dumps([{"Notification": {"NotificationType": "ACTUAL", "ComparisonOperator": "GREATER_THAN",
    "Threshold": t, "ThresholdType": "ABSOLUTE_VALUE"}, "Subscribers": subs} for t in (50, 150, 250)]))
PY
cat > /tmp/kp-budget.json <<JSON
{"BudgetName":"$NAME","BudgetType":"COST","TimeUnit":"MONTHLY","BudgetLimit":{"Amount":"250","Unit":"USD"},
 "CostTypes":{"IncludeCredit":false,"IncludeRefund":false,"IncludeTax":true,"IncludeSupport":true,
  "IncludeSubscription":true,"IncludeOtherSubscription":true,"IncludeRecurring":true,"IncludeUpfront":true,
  "IncludeDiscount":true,"UseBlended":false,"UseAmortized":false}}
JSON
aws budgets create-budget --account-id "$ACCT" --budget file:///tmp/kp-budget.json \
  --notifications-with-subscribers file:///tmp/kp-notifs.json
echo "created $NAME (alerts at \$50 / \$150 / \$250 gross)"
