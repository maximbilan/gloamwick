
## Round 41 - journey-wide collection summary

Reverted unsuccessful moving-platform-aware bot probes and additional Underlight/Spire geometry experiments; their measured results were unchanged or worse. Improved completionist feedback instead: the ending now reports exact wisps and shards gathered across all four levels, alongside score and journey time.

Refactored ending data into a typed stats struct and verified a 100x32 snapshot showing `WISPS 184/224 | SHARDS 5/8`. Full suite: **768/768 finishes, 0 crashes, 12/12 mechanics checks**. Demo remains 20 seconds.

Next: add per-beacon collection details so players can decide whether to explore before leaving a level.
