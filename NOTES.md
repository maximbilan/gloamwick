
## Round 29 - visible, correctly framed checkpoint respawns

Fixed the camera lingering at the death location and easing back slowly, which could leave the respawned player off-screen. Respawn now snaps immediately to the checkpoint's intended camera position. Added a mechanics check for camera placement and invulnerability.

Added a cyan shield outline and glint during the existing invulnerability blink so players can read the protection window. Full suite: **768/768 finishes, 0 crashes, 12/12 mechanics checks**. Demo remains a clean 20 seconds.

Next: improve death heatmap reporting by separating lethal falls from damage deaths, so future tuning targets the actual cause.
