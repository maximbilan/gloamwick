#!/bin/bash
# The clock: keeps Kimi Code working on ~/game for RUN_MIN minutes, round after round.
# Runs as the `agent` user inside tmux. Every round is one `kimi -p` run; a Stop hook adds a
# continuation inside each run, and this loop starts the next run until time is up.
#   RUN_MIN=180 COST_CAP=150 /opt/keeper/keeper.sh
set -uo pipefail
RUN_MIN=${RUN_MIN:-180}
COST_CAP=${COST_CAP:-150}        # USD, checked after every round (CloudWatch token metrics x list price)
ROUND_MAX_MIN=${ROUND_MAX_MIN:-40}
K=/opt/keeper; G=$HOME/game; L=$HOME/logs
mkdir -p "$L" "$G"
START=$(date +%s); END=$((START + RUN_MIN * 60))
echo "$END" > "$K/state/deadline"; echo "$START" > "$K/state/start"

token() {  # short-term Bedrock API key from the instance role (valid up to 12 h)
  python3 -c 'from aws_bedrock_token_generator import provide_token; print(provide_token(region="us-east-1"))'
}

cd "$G"
[ -d .git ] || { git init -q; git config user.name "Kimi K3.1"; git config user.email "kimi@localhost"; }
cp "$K/TASK.md" "$G/TASK.md"

"$K/recorder.sh" >> "$L/recorder.log" 2>&1 &   # films --demo every 15 min
REC=$!

round=0
while [ "$(date +%s)" -lt "$END" ]; do
  now=$(date +%s); left=$(( (END - now) / 60 )); elapsed=$(( (now - START) / 60 ))
  export KIMI_API_KEY="$(token)"
  if [ $round -eq 0 ]; then
    prompt="$(cat TASK.md)"$'\n\n'"The clock has started: you have $RUN_MIN minutes."
    cont=()
  else
    prompt="Round $round. $elapsed minutes in, $left minutes left of $RUN_MIN. Read NOTES.md and SCORECARD.md, run the playtest, pick the weakest thing in the game, improve it, commit, update NOTES.md. Don't stop early."
    # a fresh session every hour keeps the context small; NOTES.md and git carry the memory
    if [ $(( elapsed % 60 )) -lt 2 ] && [ $round -gt 1 ]; then cont=(); else cont=(-c); fi
  fi
  limit=$(( left < ROUND_MAX_MIN ? left : ROUND_MAX_MIN )); [ $limit -lt 1 ] && limit=1
  echo "$(date -u +%FT%TZ) round $round start, $left min left, limit $limit min, ${cont[*]:-new session}" | tee -a "$L/keeper.log"
  timeout --signal=INT --kill-after=30 "${limit}m" \
    kimi "${cont[@]}" -p "$prompt" --output-format stream-json > "$L/round-$(printf %03d $round).jsonl" 2> "$L/round-$(printf %03d $round).err"
  echo "$(date -u +%FT%TZ) round $round exit $?" | tee -a "$L/keeper.log"
  spent=$("$K/cost.sh" "$START")
  echo "$(date -u +%FT%TZ) spend so far: \$$spent" | tee -a "$L/keeper.log"
  if python3 -c "import sys; sys.exit(0 if float('$spent') >= $COST_CAP else 1)"; then
    echo "cost cap \$$COST_CAP reached, stopping" | tee -a "$L/keeper.log"; break
  fi
  round=$((round + 1))
done

echo "$(date -u +%FT%TZ) time is up after $round rounds" | tee -a "$L/keeper.log"
kill $REC 2>/dev/null
"$K/recorder.sh" --once final >> "$L/recorder.log" 2>&1
"$K/upload.sh" final
touch "$K/state/DONE"
