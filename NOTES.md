
## Round 3 - fair runbacks, adaptive bots, 100% completion

Investigated later-level deaths with `--watch` and per-skill death counts. Removed spikes placed too close to long gaps, shortened two excessive Causeway gaps, and added checkpoints where a single mistake previously caused a long runback. Bots now reset recovery cleanly at expert level, while weaker bots retain retry exploration and briefly learn near their last death tile. A controlled test showed that resetting every bot's exploration made results worse, so that change was rejected.

Added per-skill deaths to `SCORECARD.md`. Current result: **192/192 finishes (100%)**, every skill finishes every level, zero crashes. Expert traces finish all levels in about 23-35 seconds with 1-2 deaths. Mean simulation cost remains below 2 microseconds per tick. Demo re-verified at 20 seconds.

Next: add more mechanical variety for human players, especially useful one-way platforms and routes that reward wall-kicks rather than merely listing them in the controls.
