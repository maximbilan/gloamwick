
## Round 13 - measured terminal rendering

Added 120-frame ANSI render benchmarks on live states to every level's scorecard section. Debug rendering costs 0.37-0.42 ms/frame; ReleaseFast costs **32-35 µs/frame**. Mean encoded frames are 11-13 KB, and full simulation plus render benchmarks still complete in about 0.02 seconds in ReleaseFast.

Current scorecard: **768/768 finishes, 0 crashes, 8/8 mechanics checks**. Release demo remains a clean 20 seconds.

Next: look for gameplay edge cases not covered by forward-running bots, especially wall-jump movement and moving-platform carry.
