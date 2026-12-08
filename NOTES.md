
## Round 23 - public interface and clean-build verification

Expanded `--help` with every public mode and full controls. Unknown options now print guidance and exit with status 2 instead of silently opening the title. Level arguments clamp to 1-4, selected-level demos advance relative to their starting region, and starting at level IV keeps the final scene running instead of restarting it. Made level indices explicitly `usize` after compiler diagnostics exposed narrow inference.

Performed a clean rebuild by deleting only generated build outputs, then verified `zig build`, `zig build test`, all expert traces, title/ending snapshots, a clamped level snapshot, and the full scorecard. All snapshot outputs are valid UTF-8. Final results: **768/768 finishes, 0 crashes, 11/11 mechanics checks**, clean 20-second demo.

Next: return to gameplay polish and make checkpoint restarts preserve recovered enemy/projectile state consistently.
