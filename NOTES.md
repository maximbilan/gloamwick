
## Round 71 - reduced-motion simulation parity

Added a 600-tick parity check with identical inputs in normal and reduced-motion instances. Player position/velocity, map tiles, entity activity/positions, score, deaths, and collectibles all match exactly. This proves the accessibility toggle is display-only.

Full suite: **1536/1536 finishes, 0 crashes, 24/24 mechanics checks**. Demo remains 20 seconds.

Next: add equivalent deterministic replay verification for identical bot seeds.
