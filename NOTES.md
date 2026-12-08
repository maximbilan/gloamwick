
## Round 22 - shard compass on the route bar

Tested replacing the Spire's tile-120 floater with a walker. Novice deaths improved, but total deaths rose from 221 to 254 and every expert seed took a death, so reverted the change. Instead addressed the persistent near-zero shard discovery rate without altering combat balance.

Added actual uncollected-shard positions to the HUD route bar. Magenta markers appear alongside the player marker and disappear on pickup; player position takes precedence in a shared cell. Verified the marker in a rendered 100x32 frame. Full suite: **768/768 finishes, 0 crashes, 11/11 mechanics checks**. Demo remains 20 seconds.

Next: finish command-line help and clean-build verification, then continue tuning from the scorecard.
