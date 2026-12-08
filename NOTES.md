# Gloamwick development notes

## Round 0 - playable foundation

Built an original four-level terminal platformer starring Nix, a spark-courier. The deterministic 60 Hz simulation includes acceleration, variable jumps, coyote time, jump buffering, wall-kicks, air dashes, springs, wind, moving platforms, patrol and floating enemies, checkpoints, collectibles, particles, scoring, and camera motion. Added a 100x32, 256-colour renderer, raw keyboard controls, a timed autonomous demo, and a 64-worker headless playtest suite.

Baseline verification: `zig build` succeeds; `--demo` exits normally after 20 seconds; playtest runs 192 trials with zero crashes. The first trace finishes level 1 but not levels 2-4, so navigation and obstacle fairness are the immediate priorities.

Next: use bot traces and death heatmaps to make every expert run finish, then improve completion rates for less precise bots.
