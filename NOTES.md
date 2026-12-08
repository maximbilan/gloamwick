
## Round 81 - gentler Gardens checkpoint approach

Traced the Gardens' 12 damage deaths at `120,19` to novice jumps beginning at tile 120 and intersecting the floater at 121 before clearing its hitbox. Removed this redundant introductory-level floater; walkers, a sentry, spikes, and the optional wall-kick shard encounter remain.

Gardens deaths dropped from **29 to 20** (−31%), damage deaths from **14 to 5**, and novice deaths from **28 to 19**. The `120,19` hotspot is eliminated. Median and p90 scores remain **2700** and **3550**, and the longest run improved from **2130 to 2069 ticks**.

Full suite: **1536/1536 finishes, 0 crashes, 31/31 mechanics and renderer checks**. Demo remains 20 seconds. Build and unit tests pass.

Next: investigate the Causeway's 11 falls at tile `135,25`, tied for the largest single death hotspot and part of the highest-death level.
