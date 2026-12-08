#!/bin/bash
# Proves the Stop hook: with a deadline 10 minutes away, a one-word task should not end after
# "OK"; the hook should send Kimi back to work once. Run as the agent user.
export KIMI_API_KEY=$(python3 -c 'from aws_bedrock_token_generator import provide_token; print(provide_token(region="us-east-1"))')
echo $(( $(date +%s) + 600 )) > /opt/keeper/state/deadline
mkdir -p /tmp/hooktest && cd /tmp/hooktest
timeout --signal=INT 100 kimi -p "Reply with the single word OK." --output-format stream-json > out.jsonl 2> err.txt
echo "exit $?"
mkdir -p ~/smoke && mv /opt/keeper/state/deadline ~/smoke/deadline-hooktest
echo "lines: $(wc -l < out.jsonl)"; cut -c1-240 out.jsonl | head -20
tail -5 err.txt
