
## Round 25 - intentional demo transitions

Added deterministic two-sided palette wipes between demo regions. Each boundary closes over the final 15 frames of a scene and opens over the first 15 of the next, making the four-scene structure clear without affecting physics. The final Spire scene never closes, preserving its gameplay/beacon ending. Fixed a narrow integer inference in wipe width before counting verification; the rebuilt demo then passed.

Full suite: **768/768 finishes, 0 crashes, 11/11 mechanics checks**. Demo exits normally at 20 seconds.

Next: inspect gameplay with fresh rendered frames for visual overcrowding after the popup and scenery additions.
