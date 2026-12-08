
## Round 2 - a better filming window and valid frames

Changed `--demo` into a 20-second, four-scene showcase. The same expert bot and normal physics play five-second stretches of all four regions, ending at the Aurora Spire beacon. This exposes moving platforms, headwinds, springs, shades, checkpoints, and the goal in every filming window.

Read actual rendered snapshots and fixed a UTF-8 separator that had been treated as individual bytes, plus a clipped footer. Snapshot output is now valid UTF-8 and fits the 100x32 frame. Final demo score arithmetic uses widened integers. Verified clean 20-second demo exit under `timeout` and reran the scorecard: still **160/192 finishes**, zero crashes.

Next: lower the later-level death counts and improve weak-bot success without removing the obstacles that make the game interesting.
