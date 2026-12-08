# Gloamwick

A terminal platformer in Zig, written by an AI left alone for 3 hours.

Kimi K3.1 got an empty folder, Zig 0.17.1, a 64-core machine and one brief ([`TASK.md`](TASK.md)): build the
best terminal platformer you can, keep it playable at all times, and keep improving it until the clock runs
out. Nobody edited the code. All 100 commits before this README are the model's, as the history shows.

```text
  G L O A M W I C K    III - THE UNDERLIGHT                                            SPARK PILOT
  NIX  light  <3<3<3   wisps 00/53      shards 0/2   score 000250       time 00:00.81
  ────────────────────────────────────────────────────────────────────────────────────────────────
▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓
 │                │                │                │                │       ·        │
 │                │                │                │                │    ·           │
 │                │                │                │       ·        │                │
 │                │          ·     │                │                │                ·
 │                │                │                │    ·           ·
 │                │                │                ·
 │                │    ·           ·
 │                ·
 ·                      ·                                                            ·
                        ·                                                            ·   ·
                        ·                                                            ·          ·
                        ·                                                            ·
                        ·                                                            ·
                   ✦✦✦✧✧·                                                            ·
✦✦✧✧✧✧                  ·                         ✦✦✧✧✧✧✧                            ·
  ┊               ▓▓▓▓▓▓▓✧✧✦✦✦✦✦                         ▓▓▓▓▓▓▓▓▓      ✧✧✧✧✧✦✦      ·
 ▄▄▄   _         _    _ ·       _    _       ◆ _    _         _    _         _    _  ·      _    _
  ┊ _        ♧_  . _        ▄▄▄ . _ ♧     ═══════_         _    _         _    _  .      _    _  ·
 _         _  . _.   ⌁    ┄┄┄┄REKINDLED  _    _  .  .   _    _  ⌁    . _.   _       . _.   _     │
  .   . _  Ω·_▲▲      ._  . _    ··∙◆ _    _         _   ._ ↟.      _⚑   _   .   . _    _. ⚑     ◈_
▀    ▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀══ ▀▀▀▀▀▀•¨▀▀▀▀▀▀▀▀▀▀▀▀▀▀═══ _▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀     ▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀
█    █████████████████████   ████·█████████████████     █████████████████     ██████████████████████
█    █████████████████████   ██████████████████████     █████████████████     ██████████████████████
  ────────────────────────────────────────────────────────────────────────────────────────────────
  A/D move  SPACE jump/wall-kick  S+SPACE drop  X dash  R retry  P pause  Q quit  M motion
  The roots remember every fallen star
  DASH READY    route  ──────────────────◆───────────────────────◆───◆───────────────────────
  Autonomous courier | deterministic 60 Hz simulation                           100x32 | 256 colours
```

## Play

You need [Zig 0.17.1](https://ziglang.org/download/) and a terminal of at least 100×32 with 256 colours.

```sh
zig build -Doptimize=ReleaseSafe
./zig-out/bin/game            # play
./zig-out/bin/game --demo     # the built-in bot plays for about 20 s
zig build playtest            # bots play every level on all your cores and rewrite SCORECARD.md
```

A/D or the arrow keys move, Space jumps and wall-kicks, X dashes in the air, S+Space drops through a
platform, R retries, P pauses, Q quits.

Four levels: the Drizzle Gardens, the Copperwind Causeway, the Underlight and the Aurora Spire. Collect
wisps and shards, reach the end, get a rank.

## How it was made

| | |
|---|---|
| Model | Kimi K3.1 (Moonshot AI) on Amazon Bedrock, through the Kimi Code CLI 2.9.1 |
| Machine | AWS `c8g.16xlarge`: 64 Graviton4 cores, 128 GB |
| Time | 180 minutes, 31 rounds, 8 December 2026 |
| Result | 2,808 lines of Zig, standard library only, 100 commits |
| Cost | $92.51 in model tokens (1,495 calls) and about $8.50 of compute |

A bash loop was the clock ([`harness/keeper/keeper.sh`](harness/keeper/keeper.sh)). Each round was one
headless run of the agent, capped at 40 minutes. When a run ended, the loop started the next one with
"N minutes in, M left: read NOTES.md and SCORECARD.md, run the playtest, improve the weakest thing". Between
rounds the model's memory was git and the `NOTES.md` it kept itself. Every 15 minutes a separate checkout of
the latest commit was built and its `--demo` recorded as text frames, for the time-lapse.

| Clock | Commits | Lines of Zig | Latest commit |
|---|---:|---:|---|
| 0:15 | 4 | 1,719 | Improve checkpoint fairness and achieve full bot completion |
| 1:00 | 33 | 2,464 | Add windrest landing to long Causeway jump |
| 2:00 | 73 | 2,751 | Verify same seed deterministic replay |
| 3:00 | 100 | 2,808 | Add recovery to the Gardens late gap |

## The self-improvement loop

The brief ([`TASK.md`](TASK.md)) asks for rounds: read `NOTES.md` and `SCORECARD.md`, play the game, pick the
single weakest thing ("broken, unfair, boring, ugly, or slow"), fix it, check that the build, the demo and
the playtest still work, commit, update the notes. "When you think you're done, you aren't."

- **The measurement came first.** The first commit, 5 minutes in, was 1,901 lines including the parallel
  bot playtester.
- **The measurement improved too:** 768 bot runs per check by minute 30, 1,536 by 1 h 30, then same-seed
  replay checks.
- **259 playtest runs in 3 hours**, about one every 40 seconds, inside 1,725 tool calls (611 shell commands,
  564 edits, 124 file writes).
- **The scores:** at minute 5 the bots finished 22% of their runs with about 15 deaths per run; by minute 12,
  100%. It then made the test harder (768 runs per check at minute 28, 1,536 at 1 h 30) and ended at 23 deaths
  in 1,536 runs, 0.015 per run.
- **It optimized what the bots can see.** Bots can tell broken and unfair, not boring or ugly, so the last
  hour went to recovery platforms, fewer spikes and forgiving spike grazes.

## The money

| | |
|---|---|
| Re-reading its own context (401 million cached tokens) | $80.14 |
| Writing, code and thinking included (396 thousand output tokens) | $7.92 |
| Cache writes and uncached input | $4.45 |
| The 64-core machine (average CPU 0.35%) | about $8.50 |

About 1,000 tokens read for every token written. Without prompt caching the same run would have cost about
$1,600. By hour: $28, $38, $26, for 2,464, 287 and 57 net new lines of Zig.

## What stood out

- **Most of the game existed by minute 15**, all four levels included. The code stopped growing after about
  2 h 15 min.
- **It built its own QA.** `zig build playtest` runs bots of three skill levels through every level, 1,536
  runs per check on 64 cores, and writes a scorecard with deaths by cause and a death heatmap.
- **Then it optimized the scorecard.** The last hour is mostly levels getting easier ("Add recovery to the
  Spire vertical gap", "Remove the redundant final Spire spike"). Bot deaths on the first level went from
  75 in 192 runs at the 1-hour mark to 8 in 384 at the end. Every bot finishes every level.
- **The first two hours were three rounds**: it never stopped on its own and was cut off by the 40-minute cap
  each time. After a fresh session at 2:00 it declared itself done 27 times in the last hour, about every two
  minutes, and the clock sent it back each time.
- **It didn't know Zig 0.17.** Its first builds failed on standard-library and build-API changes; it fixed
  them one compiler error at a time. One line was added to the brief before the run, pointing it at the std
  source on the machine.

## The harness

[`harness/`](harness/) has everything that ran it: the clock, the Stop hook, the recorder, the cost check
and the AWS scripts (launch, boot, teardown, budget alerts). The Stop hook was meant to send the agent back
to work whenever it said it was done; in `kimi -p` mode the CLI exits before the hook's answer can start a
new turn, so the clock loop did that job. Read the scripts before running them: they create billable AWS
resources and assume an AWS CLI profile named `personal-profile` in `us-east-1`.

## License

MIT. See [LICENSE](LICENSE).
