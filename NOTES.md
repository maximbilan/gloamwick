
## Round 6 - title, ending, and complete game flow

Added an animated title screen with original logo, story, and controls; normal play opens there, while `--demo` and direct `--level` starts bypass it. Added a full ending screen after level 4 with final score and journey time. Fixed the keyboard path's final score being counted twice and added banked time across levels. Added `--title-snapshot` and `--ending-snapshot` for exact frame inspection; both outputs are valid UTF-8 at 100x32.

Scorecard remains **192/192 finishes, 0 crashes, 6/6 mechanics checks**. Demo remains a clean 20-second autonomous showcase.

Next: make the four regions visually distinct with parallax ruins, copper machinery, hanging roots, and animated aurora ribbons.
