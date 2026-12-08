
## Round 64 - reproducible HUD snapshots

Extended `--skill` and `--seed` to `--snapshot`, preserving the original default snapshot seed. This allows exact visual inspection of novice death frames using the same controls as `--watch`. Verified the marker legend in a custom snapshot and confirmed player position is never overwritten.

Full suite remains **1536/1536 finishes, 0 crashes, 21/21 mechanics checks**. Demo remains 20 seconds.

Next: reduce visual ambiguity between wisps and the player by refining their shapes during dashes and invulnerability.
