
## Round 72 - same-seed deterministic replay

Added independent same-seed replay verification for the Causeway. Completion, crash state, ticks, deaths, score, collectibles, furthest position, combined heat, and every exact death-tile count match. This strengthens the reproducibility guarantee behind bot reports and snapshots.

Full suite: **1536/1536 finishes, 0 crashes, 25/25 mechanics checks**. Demo remains 20 seconds.

Next: add renderer invariants for row/column counts and valid UTF-8 output to the automated checks.
