const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    const module = b.createModule(.{
        .root_source_file = b.path("src/main.zig"),
        .target = target,
        .optimize = optimize,
    });
    const exe = b.addExecutable(.{ .name = "game", .root_module = module });
    b.installArtifact(exe);

    const run = b.addRunArtifact(exe);
    run.step.dependOn(b.getInstallStep());
    const run_step = b.step("run", "Play Gloamwick");
    run_step.dependOn(&run.step);

    const playtest = b.addRunArtifact(exe);
    playtest.addArg("--playtest");
    const playtest_step = b.step("playtest", "Run deterministic bots on 64 cores and write SCORECARD.md");
    playtest_step.dependOn(&playtest.step);

    const tests = b.addTest(.{ .root_module = module });
    const test_run = b.addRunArtifact(tests);
    const test_step = b.step("test", "Run game tests");
    test_step.dependOn(&test_run.step);
}
