
## Round 78 - declutter the Spire checkpoint approach

Traced the Aurora Spire's 30 deaths at `120,18–19` to the floater at tile 121 contacting novices as their delayed jump began. Tested moving and raising the floater: horizontal moves disrupted the following vertical-platform approach or increased deaths, while raising it shifted the collision hotspot upward. Removed the floater instead, retaining the checkpoint and vertical-platform challenge.

Spire deaths dropped from **71 to 57** (−20%), damage deaths from **49 to 36**, and both `120` collision hotspots were eliminated. Shard collection remained **0.91/run**, with median, p90, and best scores unchanged at **4750 / 5900 / 5900**.

Full suite: **1536/1536 finishes, 0 crashes, 31/31 mechanics and renderer checks**. Demo remains 20 seconds. Build and unit tests pass.

Next: investigate the Causeway's 16 falls at tile `42,25`, now the largest single death hotspot.
