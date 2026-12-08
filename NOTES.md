
## Round 70 - level-data integrity checks

Added structural validation for every region: exactly one exit, at least one checkpoint, bounded level length, entity capacity, nonempty wisp data, and shard totals matching their route-marker metadata. This protects future level edits from silent structural regressions.

Full suite: **1536/1536 finishes, 0 crashes, 23/23 mechanics checks**. Demo remains 20 seconds.

Next: add deterministic verification that reduced motion leaves simulation results byte-for-byte unchanged.
