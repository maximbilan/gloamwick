
## Round 55 - dash on nonlethal hit recovery

Nonlethal damage now restores air dash, giving players an immediate escape during knockback. Extended the spike-damage check to require dash restoration. Tested preventing bots from using this recovery dash, including a separate hit timer, but those restrictions worsened traces and were removed.

The change shifts some bot trajectories: total deaths move from 752 to 765 (+1.7%), while Spire damage deaths fall from 125 to 111 and all expert traces are zero-death. Accepted this small tradeoff for a clearer human recovery mechanic rather than hiding it in the metrics. Full suite: **1536/1536 finishes, 0 crashes, 21/21 mechanics checks**. Demo remains 20 seconds.

Next: check that title, gameplay, beacon, and ending flows remain coherent after save-data and recovery changes.
