
## Round 47 - make spring reward routes physically reachable

Added three deterministic spring-shard route checks and discovered two real bugs: springs launched only about four tiles into rewards five to six tiles high, and jump-release clamped spring velocity on the next tick. Springs now have a stronger launch and a protected 35-tick ascent independent of jump release. Three reward platforms became one-way.

The stronger trajectory required landing adjustments: Spire banks moved from 24 to 23 and 88 to 87. These restored Spire deaths to **83**, with zero steady/expert deaths and **1.23 shards/run** instead of 0.67. Moving its floater later caused failures and was reverted. Underlight improved to **117 deaths**, Causeway is **96**, Gardens **21**. All expert traces are zero-death.

Final result: **768/768 finishes, 0 crashes, 15/15 mechanics checks**, including all three real spring-shard routes. Demo remains a clean 20 seconds.

Next: improve shard-route feedback and verify the chimney's wall-kick shard with a scripted movement check.
