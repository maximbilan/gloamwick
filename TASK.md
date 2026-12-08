# Your task: the best terminal platformer you can build in 3 hours

You are alone on this machine for the next 3 hours. Nobody will answer questions or approve anything.
Use the whole time. Build the best platformer you can that runs in a terminal, written in Zig.

## Rules

- **Zig only**, standard library only, no external dependencies. `zig version` shows the installed version.
- **Original.** Invent your own world, characters, levels and name. Don't copy an existing game's characters,
  levels, art, music or title.
- **Work in this repo** (`~/game`). Commit after every meaningful improvement with a message that says what
  changed and why. Never rewrite git history.
- Don't touch anything outside `~/game` (in particular `/opt/keeper`, which runs the clock).
- The machine has 64 CPU cores. Use them for automated playtesting.
- Zig here is 0.17.1 (`zig version`). Its standard library and build API differ from older versions you
  may remember; when unsure, read the source in `/opt/zig-aarch64-linux-0.17.1/lib/std`.

## What must always work (from your first hour on)

1. `zig build` builds the game (keep the standard `-Doptimize` option in build.zig); `./zig-out/bin/game` plays it in a terminal with the keyboard.
   It must fit and look good in a 100×32 terminal with 256 colours.
2. `./zig-out/bin/game --demo` plays the game by itself (a built-in bot), runs for about 20 seconds and exits.
   The clock uses this every 15 minutes to film your progress, so keep it working and make it show off
   the best parts of the game.
3. `zig build playtest` plays every level headlessly many times in parallel, across all cores, with
   bots of different skill, and writes `SCORECARD.md`: per level, whether it can be finished, the
   completion rate, where players die, frame time, and any crashes.

## How to work: improve in rounds

Each round:
1. Read `NOTES.md` and `SCORECARD.md`.
2. Play the game (`--demo`, or by reading frames from a headless run) and run `zig build playtest`.
3. Pick the single weakest thing: something broken, unfair, boring, ugly, or slow.
4. Improve it. Check that the build, the demo and the playtest still work.
5. Commit, then add to `NOTES.md` what you changed, what the scorecard says now, and what's next.

Judge "best" like a player would: it feels good to control, the levels are fun and fair, it looks great
in a terminal, and it never crashes.

When you think you're done, you aren't: there is always a weakest thing. The clock tells you how much
time is left.
