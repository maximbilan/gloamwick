
## Round 19 - remove the Causeway's unfair chained spike

Targeted the weakest scorecard region: the Causeway had 1,079 deaths and its largest hotspot was the sentry-plus-double-spike sequence at tiles 67-69. Tested both single-spike variants; keeping the later spike broke expert gap timing and was rejected, while keeping the earlier one did not reduce deaths. The measured problem was the sentry jump landing on a redundant spike, so removed both spikes while preserving the sentry and moving-platform gap.

Result: Causeway deaths **1,079 -> 752 (-30.3%)**, mean clear time **34.65 -> 31.20 s**, expert trace deaths **4 -> 2**. Full suite remains **768/768 finishes, 0 crashes, 10/10 mechanics checks**; demo exits cleanly at 20 seconds.

Next: address the remaining late-Causeway hotspot around tiles 147-148 without disturbing the final checkpoint approach.
