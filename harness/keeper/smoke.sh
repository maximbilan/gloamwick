#!/bin/bash
# Pre-flight, run as the agent user before the real clock starts: tools, config, one Kimi call,
# then a 4-minute mini run of the keeper to prove the loop, the Stop hook and the final capture.
# Moves its output aside afterwards so the real run starts from an empty ~/game.
set -u
export PATH=$HOME/.local/bin:$PATH AWS_REGION=us-east-1
B=$(cat /opt/keeper/state/bucket)
echo "== tools"; zig version; command -v kimi && kimi --version
export KIMI_API_KEY=$(python3 -c 'from aws_bedrock_token_generator import provide_token; print(provide_token(region="us-east-1"))')
echo "== config"; kimi doctor config
echo "== one call"; (cd /tmp && timeout 180 kimi -p "Reply with the single word OK." --output-format stream-json | tail -c 800); echo
echo "== mini run (4 min)"
RUN_MIN=4 COST_CAP=3 ROUND_MAX_MIN=2 /opt/keeper/keeper.sh
echo "== results"
cat ~/logs/keeper.log
echo "stop hook fired: $(grep -l 'Not done:' ~/logs/round-*.jsonl 2>/dev/null | wc -l) of $(ls ~/logs/round-*.jsonl | wc -l) rounds"
git -C ~/game log --oneline | head -5
cat ~/checkpoints/final/timing 2>/dev/null; tail -5 ~/checkpoints/final/build.txt 2>/dev/null
echo "== move smoke output aside"
aws s3 mv "s3://$B/" "s3://$B/smoke/" --recursive --exclude 'keeper/*' --exclude 'smoke/*' --only-show-errors
mkdir -p ~/smoke && mv ~/game ~/logs ~/checkpoints ~/smoke/
mv /opt/keeper/state/deadline /opt/keeper/state/start /opt/keeper/state/DONE ~/smoke/ 2>/dev/null
echo "smoke done"
