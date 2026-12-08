
## Round 15 - richer run-quality metrics

Added median and p90 run time alongside mean and longest run, plus average wisp and shard collection per level. Added shard totals to the in-game HUD. Current medians are about 23-30 seconds, while p90 captures retry-heavy runs around 46-48 seconds.

Scorecard remains **768/768 finishes, 0 crashes, 10/10 mechanics checks**, with 32-35 µs ReleaseFast render frames. The new collection metric shows bots gather only about 5 wisps per level and almost no shards, so optional-route feedback is the next target.

Next: make the expert demo bot collect safe nearby wisps without compromising the full completion suite.
