
## Round 80 - Gardens spike landing window

Traced the Drizzle Gardens' 13 damage deaths at `125,20` to long jump-and-dash arcs over the floater landing immediately beside the double spikes at tiles 126–127. Shifted both spikes one tile right to 127–128, preserving the hazard width while providing a landing reaction window.

Gardens deaths dropped from **42 to 29** (−31%), damage deaths from **27 to 14**, novice deaths from **40 to 28**, and steady deaths from **2 to 1**. The `125,20` hotspot is eliminated. Mean completion time improved from **18.68 s to 18.42 s**, median score from **2550 to 2700**, and p90 score from **3400 to 3550**.

Full suite: **1536/1536 finishes, 0 crashes, 31/31 mechanics and renderer checks**. Demo remains 20 seconds. Build and unit tests pass.

Next: investigate the Gardens' 12 damage deaths at tile `120,19`, now the largest single death hotspot.
