
## Round 33 - roof-aware steady-bot jumps

Rejected two changes that made measured results worse: an Underlight rootlight platform and longer human coyote/buffer windows. The real issue was steady bots using an 11-frame jump beneath Underlight ceilings and dying more than novices. A universal 9-frame hold fixed that region but hurt open-sky levels.

Steady bots now detect a solid roof and use 9-frame holds there, retaining 11 frames in open sky. Underlight deaths **477 -> 362 (-24.1%)**, steady deaths **251 -> 136**, p90 **41.35 -> 34.32 s**. Other regions retain their better metrics. Total deaths across the suite fell **1,211 -> 1,096**, with sensible novice > steady > expert ordering everywhere. Completion remains **768/768**, crashes **0**, mechanics **12/12**, and the demo is 20 seconds.

Next: reduce the remaining early Underlight fall peak without changing steady/expert physics again.
