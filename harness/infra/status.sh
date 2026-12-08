#!/bin/bash
# One look at the run: clock, rounds, spend, latest commits, latest checkpoint.
"$(cd "$(dirname "$0")" && pwd)/ssm.sh" 'cd /home/agent
echo "clock: $(( ($(cat /opt/keeper/state/deadline 2>/dev/null || date +%s) - $(date +%s)) / 60 )) min left"; ls /opt/keeper/state
tail -6 logs/keeper.log 2>/dev/null
echo "spend: \$$(sudo -u agent /opt/keeper/cost.sh "$(cat /opt/keeper/state/start 2>/dev/null || date +%s)")"
sudo -u agent git -C game log --oneline 2>/dev/null | head -8; echo "$(sudo -u agent git -C game rev-list --count HEAD 2>/dev/null) commits"
ls checkpoints 2>/dev/null | tail -3; uptime'
