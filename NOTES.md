
## Round 52 - persistent personal bests and title quit fix

Added four local score/time records saved on confirmed beacon clears and loaded only for human play. The title now shows the selected level's best score/time or an uncleared hint. Missing, placeholder, and malformed records fall back safely, and `.gloamwick-bests` is git-ignored.

A real title test also exposed Q being cleared by the menu-to-game keyboard reset. Preserved the title quit state so Q now exits immediately. Verified a saved record appears in a real title session. Removed test data and confirmed demo and playtests create no save file. Full suite: **1536/1536 finishes, 0 crashes, 20/20 mechanics checks**. Demo remains 20 seconds.

Next: verify normal level retries still preserve their new persistent records correctly and continue final polish.
