
## Round 94 - Spire vertical-gap recovery

Added compact low recovery support at tiles 128–130 beneath the Aurora Spire's vertical moving platform, retaining a three-tile final jump to ground at 134 and the elevated platform route.

Spire deaths dropped from **21 to 13** (−38%), fall deaths from **15 to 7**, and novice deaths from **21 to 13**. The `135,25` hotspot is eliminated, scores remain **3850 / 5900 / 5900**, and overall suite deaths dropped from **75 to 67**.

Full suite: **1536/1536 finishes, 0 crashes, 32/32 mechanics and renderer checks**. Demo remains 20 seconds. Build and unit tests pass.

Next: investigate the Causeway's eight damage deaths at `147,19–20`, now the largest remaining localized cluster.
