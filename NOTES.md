
## Round 84 - fair spike-edge grazes

Traced the Underlight's `104,19–20` deaths to jumps grazing a spike by only three pixels one tick before clearing it. Moving or removing the spike relocated deaths without improving the level, so restored the original layout and added a 16-pixel horizontal inset to spike collision. Direct hits and invulnerability behavior remain unchanged; a new deterministic check covers edge-graze tolerance.

Underlight deaths dropped from **56 to 50**, damage deaths from **36 to 32**, and the `104` cluster from **18 to 13**. Longest Underlight run improved from **1906 to 1742 ticks**. Overall suite deaths dropped from **156 to 149**, with Causeway deaths also improving from **44 to 39**. A 24-pixel inset was rejected because it increased Spire deaths without further improving the target cluster.

Full suite: **1536/1536 finishes, 0 crashes, 32/32 mechanics and renderer checks**. Demo remains 20 seconds. Build and unit tests pass.

Next: investigate the remaining Underlight `104` cluster and final-spike pacing without regressing the other levels.
