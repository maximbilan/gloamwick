
## Round 87 - remove the redundant Underlight checkpoint spike

Re-tested the Underlight checkpoint spike after removing the final double spikes. Earlier removal merely relocated deaths to the finale; with that destination gone, removing the single spike at tile 105 now produces a genuine improvement. The sentry at 109 and three earlier double-spike encounters remain.

Underlight deaths dropped from **40 to 34** (−15%), damage deaths from **22 to 15** (−32%), and novice deaths from **32 to 26**. The `104,19–20` cluster is eliminated, scores remain **3450 / 3850 / 4350**, and overall suite deaths dropped from **129 to 123**.

Full suite: **1536/1536 finishes, 0 crashes, 32/32 mechanics and renderer checks**. Demo remains 20 seconds. Build and unit tests pass.

Next: investigate the Aurora Spire's 10 damage deaths at `144,19–20`, now the largest remaining localized cluster and part of the highest-death level.
