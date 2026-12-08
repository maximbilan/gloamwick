
## Round 24 - readable in-world score feedback

Added floating labels for wisp and shard pickups, checkpoint rekindling, springs, glass breaks, projectile dashes, stomps, and dash kills. Labels rise, fade, use local sky colors, and clear on respawn. Preserved the dash-hit flag so dash kills are not mislabeled as stomps.

A rendered multi-wisp jump initially produced overlapping `++++100` text, so nearby popups now stack vertically. The same frame now shows four readable `+100` labels on separate rows. Full suite: **768/768 finishes, 0 crashes, 11/11 mechanics checks**. Demo remains a clean 20 seconds.

Next: improve the demo's scene transitions so region changes feel intentional rather than instantaneous cuts.
