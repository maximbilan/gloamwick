
## Round 34 - complete death histograms

Rejected an Underlight low step that raised total deaths from 362 to 674 and expert trace deaths from 1 to 6; reverted it without changing the route. Addressed the reporting limitation instead: death locations had been capped at 16 samples per run and below-world falls were omitted from top-tile aggregation.

Added saturating per-tile and per-cause histograms for **every death**, with four extra below-world rows. Aggregated results are page-allocated to avoid a large main-stack footprint. Top tiles now include real pit deaths (for example, Gardens tile 106,25 with 23 cases), and heat rows cover late deaths too. Full suite: **768/768 finishes, 0 crashes, 12/12 mechanics checks**, about 0.26 seconds. Demo remains 20 seconds.

Next: use the newly accurate pit tiles to address the worst Gardens fall.
