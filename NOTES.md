
## Round 11 - optimized build and real terminal verification

Verified `zig build -Doptimize=ReleaseFast` and the full suite in that mode: **768/768 finishes, 0 crashes, 7/7 mechanics checks**, about 0.01 seconds of suite wall time. Release demo exits normally at 20 seconds. Also ran the game in a pseudo-terminal, sent Space to leave the title and Q from gameplay, and confirmed exit code 0 plus cursor and alternate-screen restoration.

Next: add dash-breakable brittle glass as an optional reward-room mechanic, with a dedicated physics check.
