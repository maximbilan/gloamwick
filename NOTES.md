
## Round 14 - movement edge-case coverage

Added exact horizontal moving-platform carry and one-way upward-passage checks. The latter verifies both passing from below and subsequently landing from above; its initial test trajectory was too short, which was corrected before judging the physics. Platform carry passed immediately.

Current scorecard: **768/768 finishes, 0 crashes, 10/10 mechanics checks**. Demo remains a clean 20 seconds.

Next: improve scorecard run-quality metrics with completion-time percentiles and collectible statistics, not just pass/fail.
