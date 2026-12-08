
## Round 73 - forgiving Causeway platform transfer

Traced the Causeway's dominant novice deaths to dashes that passed below the elevated landing before reaching it. Added a low three-tile catch platform at the start of the crossing, keeping the moving-platform route and final gap intact. Causeway deaths dropped from **344 to 192** (−44%), novice deaths from **339 to 190**, and mean completion time from **22.43 s to 21.23 s**. The former 115–116 death hotspot is eliminated.

Also completed renderer invariant checks for all four level frames, the title, and the ending: dimensions, cursor rows, cell contents, and valid UTF-8 are verified. Corrected the playtest console's total check count.

Full suite: **1536/1536 finishes, 0 crashes, 31/31 mechanics and renderer checks**. Demo remains 20 seconds. Build and unit tests pass.

Next: investigate the Underlight's 174 damage deaths at tile `146,20`, now the largest single death hotspot.
