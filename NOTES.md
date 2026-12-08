
## Round 74 - safe Underlight gap landing

Traced the Underlight's 174 deaths at `146,20` to the final walker patrolling onto the gap landing. Players could take a side hit on the same tick they landed, with no ground reaction window, immediately before the double-spike challenge. Removed that redundant walker while retaining the spikes and both earlier walkers.

Underlight deaths dropped from **252 to 56** (−78%), novice deaths from **129 to 46**, steady deaths from **123 to 10**, and damage deaths from **232 to 36**. Mean completion time improved from **21.63 s to 20.67 s**. The `146,20` hotspot is eliminated.

Full suite: **1536/1536 finishes, 0 crashes, 31/31 mechanics and renderer checks**. Demo remains 20 seconds. Build and unit tests pass.

Next: investigate the Aurora Spire's 122 falls at tile `43,25`, now the largest single death hotspot.
