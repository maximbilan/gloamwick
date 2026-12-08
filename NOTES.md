
## Round 28 - reduced-motion accessibility toggle

Added M to toggle screen-shake preference during play. Reduced motion suppresses only the renderer's camera offset; physics, particles, bot input, scoring, and simulation timing are unchanged. Added the key to title/gameplay help and a persistent HUD status when enabled.

Verified through a pseudo-terminal that M produces the reduced-motion status and Q exits cleanly. Full suite remains **768/768 finishes, 0 crashes, 11/11 mechanics checks**; demo remains 20 seconds.

Next: improve checkpoint feedback by briefly marking the respawn position and its invulnerability window.
