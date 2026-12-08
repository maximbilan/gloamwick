
## Round 18 - title-screen level select

Reworked the title into a functional four-level menu. A/D or arrows wrap between regions, the selected skyway name is displayed, and Enter or Space starts it. Held inputs reset when gameplay begins, and direct `--level` starts still bypass the title.

Verified with a pseudo-terminal: D, Space, Q produced actual Copperwind gameplay frames and exit code 0. Scorecard remains **768/768 finishes, 0 crashes, 10/10 mechanics checks**; demo remains 20 seconds.

Next: clean up command-line help and perform a clean rebuild of every public mode.
