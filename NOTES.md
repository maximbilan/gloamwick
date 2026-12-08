
## Round 85 - streamline the Underlight finale

Re-tested Underlight spike pacing after adding edge-graze tolerance. Removing the checkpoint spike and moving the final double spikes both increased total deaths, so those changes were rejected. Removed the final double spikes at tiles 153–154 instead: they followed the last gap before a checkpoint, repeated a hazard already used four times, and had no later encounter to absorb displaced deaths.

Underlight deaths dropped from **50 to 40** (−20%), damage deaths from **32 to 22** (−31%), novice deaths from **41 to 32**, and steady deaths from **9 to 8**. The `152,19–20` cluster is eliminated, p90 completion time improved from **22.25 s to 22.15 s**, and scores remain **3450 / 3850 / 4350**. Overall suite deaths dropped from **149 to 139**.

Full suite: **1536/1536 finishes, 0 crashes, 32/32 mechanics and renderer checks**. Demo remains 20 seconds. Build and unit tests pass.

Next: investigate the Causeway's 10 falls at `122,25`, now the largest remaining fall-only hotspot.
