#!/bin/bash
# Kimi Code Stop hook: when a turn ends before the deadline, block once and push the next round.
# Exit 2 + stderr = block with that message; exit 0 = allow. A continuation turn can't be blocked
# again (Kimi Code ignores it to prevent loops), so keeper.sh starts a new run after that.
in=$(cat)
END=$(cat /opt/keeper/state/deadline 2>/dev/null || echo 0)
now=$(date +%s)
active=$(printf '%s' "$in" | python3 -c 'import json,sys; print(json.load(sys.stdin).get("stop_hook_active", False))' 2>/dev/null)
if [ "$now" -lt "$END" ] && [ "$active" != "True" ]; then
  left=$(( (END - now) / 60 ))
  echo "Not done: $left minutes left on the clock. Run zig build playtest, read SCORECARD.md, pick the weakest thing in the game and improve it. Commit and update NOTES.md." >&2
  exit 2
fi
exit 0
