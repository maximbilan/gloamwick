
## Round 10 - 768-run soak test and reproducible failures

Expanded playtesting to **768 runs**: 192 per level and 64 per skill per level, across 64 workers. Corrected the death report to select actual top-ten frequency tiles, scaled skill denominators, and added unfinished seed/furthest-trial diagnostics. Added `--skill` and hexadecimal `--seed` to `--watch` for exact reproduction.

The larger sample initially found one novice Underlight timeout. Detailed tracing showed it was still moving normally at tile 129 when the 75-second cap hit, not stuck. Reverted two unnecessary geometry experiments and raised only the simulation allowance to 90 seconds. Current result: **768/768 finishes, 0 crashes, 7/7 mechanics checks**, in about 0.05 seconds of wall time.

Next: verify optimized builds and exercise scripted keyboard input, then continue with any remaining gameplay or presentation weakness.
