const std = @import("std");
const game = @import("game.zig");
const render = @import("render.zig");
const playtest = @import("playtest.zig");
const util = @import("util.zig");

const Keyboard = struct {
    left: u8 = 0,
    right: u8 = 0,
    left_pressed: bool = false,
    right_pressed: bool = false,
    down: u8 = 0,
    jump: u8 = 0,
    jump_pressed: bool = false,
    dash: bool = false,
    quit: bool = false,
    restart: bool = false,
    pause: bool = false,
    motion: bool = false,
    enter: bool = false,
    any_key: bool = false,

    fn key(self: *Keyboard, char: u8) void {
        self.any_key = true;
        switch (char) {
            'a', 'A' => {
                if (self.left == 0) self.left_pressed = true;
                self.right = 0;
                self.left = 18;
            },
            'd', 'D' => {
                if (self.right == 0) self.right_pressed = true;
                self.left = 0;
                self.right = 18;
            },
            's', 'S' => self.down = 18,
            'w', 'W', 'z', 'Z', ' ' => {
                if (self.jump == 0) self.jump_pressed = true;
                self.jump = 20;
            },
            'x', 'X' => self.dash = true,
            'q', 'Q' => self.quit = true,
            'r', 'R' => self.restart = true,
            'p', 'P' => self.pause = true,
            'm', 'M' => self.motion = true,
            '\r', '\n' => self.enter = true,
            3, 27 => self.quit = true,
            else => {},
        }
    }

    fn poll(self: *Keyboard) void {
        self.jump_pressed = false;
        self.left_pressed = false;
        self.right_pressed = false;
        self.dash = false;
        self.restart = false;
        self.pause = false;
        self.motion = false;
        self.enter = false;
        self.any_key = false;
        while (true) {
            var fds = [_]std.posix.pollfd{.{ .fd = std.posix.STDIN_FILENO, .events = std.posix.POLL.IN, .revents = 0 }};
            const ready = std.posix.poll(&fds, 0) catch return;
            if (ready == 0) return;
            var bytes: [64]u8 = undefined;
            const count = std.posix.read(std.posix.STDIN_FILENO, &bytes) catch return;
            if (count == 0) return;
            var i: usize = 0;
            while (i < count) : (i += 1) {
                if (bytes[i] == 27 and i + 2 < count and bytes[i + 1] == '[') {
                    switch (bytes[i + 2]) {
                        'A' => self.key('w'),
                        'B' => self.key('s'),
                        'C' => self.key('d'),
                        'D' => self.key('a'),
                        else => {},
                    }
                    i += 2;
                } else self.key(bytes[i]);
            }
        }
    }

    fn tick(self: *Keyboard) game.Input {
        const input = game.Input{
            .left = self.left != 0,
            .right = self.right != 0,
            .down = self.down != 0,
            .jump = self.jump != 0,
            .jump_pressed = self.jump_pressed,
            .dash = self.dash,
        };
        if (self.left != 0) self.left -= 1;
        if (self.right != 0) self.right -= 1;
        if (self.down != 0) self.down -= 1;
        if (self.jump != 0) self.jump -= 1;
        return input;
    }
};

fn output(io: std.Io, text: []const u8) void {
    std.Io.File.stdout().writeStreamingAll(io, text) catch {};
}

fn trace(io: std.Io) !void {
    var buffer: [2048]u8 = undefined;
    var writer = std.Io.File.stdout().writer(io, &buffer);
    for (0..4) |level| {
        const result = game.simulate(level, .expert, 12345 + @as(u32, @intCast(level)), 60 * 90);
        try writer.interface.print("level {d}: finished={} ticks={d} deaths={d} furthest={d} wisps={d} score={d}\n", .{ level + 1, result.finished, result.ticks, result.deaths, result.furthest_x, result.wisps, result.score });
    }
    try writer.interface.flush();
}

fn watch(io: std.Io, level: usize, skill: game.Skill, seed: u32) !void {
    var state = game.State.init(level);
    var bot = game.Bot.init(skill, seed);
    var buffer: [4096]u8 = undefined;
    var writer = std.Io.File.stdout().writer(io, &buffer);
    var previous_deaths: u16 = 0;
    for (0..5400) |tick| {
        state.step(bot.input(&state));
        const beyond_checkpoint = @divTrunc(state.player.x, game.unit) > 120 and tick % 60 == 0;
        const final_sample = tick > 4380 and tick % 10 == 0;
        if (state.deaths != previous_deaths or tick % 600 == 0 or beyond_checkpoint or final_sample or state.won) {
            try writer.interface.print("t={d} x={d} y={d} vx={d} vy={d} hearts={d} deaths={d} ground={} won={}\n", .{ tick, @divTrunc(state.player.x, game.unit), @divTrunc(state.player.y, game.unit), state.player.vx, state.player.vy, state.hearts, state.deaths, state.player.on_ground, state.won });
            try writer.interface.flush();
            previous_deaths = state.deaths;
        }
        if (state.won) break;
    }
}

const Best = struct {
    score: u32 = 0,
    ticks: u64 = std.math.maxInt(u64),
    initialized: bool = false,
};

fn loadBests(io: std.Io, bests: *[4]Best) void {
    var buffer: [512]u8 = undefined;
    const data = std.Io.Dir.cwd().readFile(io, ".gloamwick-bests", &buffer) catch return;
    var tokens = std.mem.tokenizeAny(u8, data, " \n");
    for (0..4) |level| {
        const score_text = tokens.next() orelse return;
        const ticks_text = tokens.next() orelse return;
        const score = std.fmt.parseInt(u32, score_text, 10) catch return;
        const ticks = std.fmt.parseInt(u64, ticks_text, 10) catch return;
        if (score == 0 and ticks == 0) continue;
        bests[level] = .{ .score = score, .ticks = ticks, .initialized = true };
    }
}

fn saveBests(io: std.Io, bests: [4]Best) void {
    var buffer: [256]u8 = undefined;
    var out = util.Buffer.init(&buffer);
    for (bests) |best| {
        if (best.initialized) out.print("{d} {d}\n", .{ best.score, best.ticks }) else out.write("0 0\n");
    }
    std.Io.Dir.cwd().writeFile(io, .{ .sub_path = ".gloamwick-bests", .data = out.slice() }) catch {};
}

fn updateBestView(state: *game.State, best: Best) void {
    state.has_best = best.initialized;
    state.best_score = best.score;
    state.best_ticks = best.ticks;
    state.new_best = state.won and (!best.initialized or state.score > best.score or state.tick < best.ticks);
}

fn demoScene(level: usize) game.State {
    var state = game.State.init(level);
    const starts = [4]i32{ 132, 80, 98, 134 };
    const start = starts[level];
    if (start > 2) {
        state.player.x = start * game.unit;
        state.player.y = 21 * game.unit - game.player_h;
        state.checkpoint_x = state.player.x;
        state.checkpoint_y = state.player.y;
        state.camera_x = (start - 31) * game.unit;
    }
    return state;
}

fn interactive(io: std.Io, demo: bool, start_level: usize) !void {
    var old_termios: ?std.posix.termios = null;
    if (!demo) {
        old_termios = std.posix.tcgetattr(std.posix.STDIN_FILENO) catch null;
        if (old_termios) |original| {
            var raw = original;
            raw.lflag.ICANON = false;
            raw.lflag.ECHO = false;
            raw.lflag.ISIG = false;
            raw.iflag.ICRNL = false;
            raw.iflag.IXON = false;
            raw.cc[@backingInt(std.posix.V.MIN)] = 0;
            raw.cc[@backingInt(std.posix.V.TIME)] = 0;
            try std.posix.tcsetattr(std.posix.STDIN_FILENO, .FLUSH, raw);
        }
    }
    defer {
        if (old_termios) |original| std.posix.tcsetattr(std.posix.STDIN_FILENO, .FLUSH, original) catch {};
        output(io, "\x1b[0m\x1b[?25h\x1b[?1049l");
    }
    output(io, "\x1b[?1049h\x1b[?25l\x1b[2J\x1b[H");

    var level_index: usize = @min(start_level, 3);
    var state = if (demo) demoScene(level_index) else game.State.init(level_index);
    var bot = game.Bot.init(.expert, 0x715517);
    bot.collects = demo;
    var keyboard = Keyboard{};
    var renderer = render.Renderer{};
    var paused = false;
    var reduced_motion = false;
    var completed = false;
    var total_score: u32 = 0;
    var banked_ticks: u64 = 0;
    var banked_wisps: u32 = 0;
    var banked_total_wisps: u32 = 0;
    var banked_shards: u32 = 0;
    var banked_total_shards: u32 = 0;
    var banked_deaths: u32 = 0;
    var bests = [_]Best{ .{}, .{}, .{}, .{} };
    if (!demo) loadBests(io, &bests);
    var frame: u64 = 0;

    if (!demo and start_level == 0) {
        const title_started = util.monotonicNs();
        var title_frame: u64 = 0;
        while (!keyboard.enter and !keyboard.jump_pressed and !keyboard.quit) : (title_frame += 1) {
            keyboard.poll();
            if (keyboard.left_pressed) level_index = if (level_index == 0) 3 else level_index - 1;
            if (keyboard.right_pressed) level_index = if (level_index == 3) 0 else level_index + 1;
            output(io, renderer.title(title_frame, level_index, .{ .score = bests[level_index].score, .ticks = bests[level_index].ticks, .initialized = bests[level_index].initialized }));
            const deadline = title_started + @as(i64, @intCast(title_frame + 1)) * (std.time.ns_per_s / 60);
            const now = util.monotonicNs();
            if (deadline > now) util.sleepNs(@intCast(deadline - now));
        }
        const title_quit = keyboard.quit;
        keyboard = Keyboard{};
        state = game.State.init(level_index);
        if (title_quit) return;
    }
    const started = util.monotonicNs();
    const max_frames: u64 = if (demo) 1200 else std.math.maxInt(u64);

    while (frame < max_frames and !keyboard.quit) : (frame += 1) {
        var input: game.Input = undefined;
        if (demo) {
            if (frame > 0 and frame % 300 == 0 and start_level + frame / 300 < 4) {
                total_score += state.score;
                level_index = start_level + @as(usize, @intCast(frame / 300));
                state = demoScene(level_index);
                bot = game.Bot.init(.expert, 0x715517 + @as(u32, @intCast(level_index)));
                bot.collects = true;
            }
            input = bot.input(&state);
        } else {
            keyboard.poll();
            if (keyboard.motion) reduced_motion = !reduced_motion;
            if (keyboard.pause) paused = !paused;
            if (keyboard.restart) {
                state = game.State.init(level_index);
                paused = false;
            }
            if (state.won and keyboard.enter) {
                if (!bests[level_index].initialized or state.score > bests[level_index].score) bests[level_index].score = state.score;
                if (state.tick < bests[level_index].ticks) bests[level_index].ticks = state.tick;
                bests[level_index].initialized = true;
                saveBests(io, bests);
                total_score += state.score;
                banked_ticks += state.tick;
                banked_wisps += state.wisps;
                banked_total_wisps += state.total_wisps;
                banked_shards += state.shards;
                banked_total_shards += state.total_shards;
                banked_deaths += state.deaths;
                if (level_index == 3) {
                    completed = true;
                    break;
                }
                level_index += 1;
                state = game.State.init(level_index);
            }
            input = if (paused or state.won) .{} else keyboard.tick();
        }
        if (!paused) state.step(input);
        if (!demo) updateBestView(&state, bests[level_index]);
        state.transition = 0;
        state.reduce_motion = reduced_motion;
        if (demo) {
            const scene_tick = frame % 300;
            if (frame > 0 and scene_tick < 15) {
                state.transition = @intCast(15 - scene_tick);
            } else if (scene_tick >= 285 and start_level + frame / 300 < 3) {
                state.transition = @intCast(scene_tick - 284);
            }
        }
        if (frame % 2 == 0 or state.won or paused) output(io, renderer.render(&state, demo, paused));

        const next_deadline = started + @as(i64, @intCast(frame + 1)) * (std.time.ns_per_s / 60);
        const now = util.monotonicNs();
        if (next_deadline > now) util.sleepNs(@intCast(next_deadline - now));
    }
    if (completed) {
        keyboard = Keyboard{};
        while (!keyboard.any_key and !keyboard.quit) {
            keyboard.poll();
            output(io, renderer.ending(.{ .score = total_score, .ticks = banked_ticks, .wisps = banked_wisps, .total_wisps = banked_total_wisps, .shards = banked_shards, .total_shards = banked_total_shards, .deaths = banked_deaths }));
            util.sleepNs(std.time.ns_per_s / 30);
        }
    }
    if (!demo and keyboard.quit) return;
    var message: [160]u8 = undefined;
    var out = util.Buffer.init(&message);
    if (demo)
        out.print("\r\nGloamwick demo complete · score {d} · {d} skyways visited.\r\n", .{ @as(u64, total_score) + @as(u64, state.score), @as(u64, 4 - start_level) })
    else
        out.print("\r\nThe light travels on · final score {d}.\r\n", .{if (completed) total_score else total_score + state.score});
    output(io, out.slice());
}

pub fn main(init: std.process.Init) !void {
    var args = std.process.Args.Iterator.init(init.minimal.args);
    _ = args.next();
    var demo = false;
    var do_trace = false;
    var do_watch = false;
    var snapshot = false;
    var title_snapshot = false;
    var ending_snapshot = false;
    var level: usize = 0;
    var watch_skill: game.Skill = .expert;
    var watch_seed: u32 = 12345;
    var snapshot_ticks: u32 = 0;
    while (args.next()) |arg| {
        if (std.mem.eql(u8, arg, "--demo")) {
            demo = true;
        } else if (std.mem.eql(u8, arg, "--playtest")) {
            return playtest.run(init.io);
        } else if (std.mem.eql(u8, arg, "--trace")) {
            do_trace = true;
        } else if (std.mem.eql(u8, arg, "--watch")) {
            do_watch = true;
        } else if (std.mem.eql(u8, arg, "--snapshot")) {
            snapshot = true;
        } else if (std.mem.eql(u8, arg, "--title-snapshot")) {
            title_snapshot = true;
        } else if (std.mem.eql(u8, arg, "--ending-snapshot")) {
            ending_snapshot = true;
        } else if (std.mem.eql(u8, arg, "--skill")) {
            const value = args.next() orelse "expert";
            if (std.mem.eql(u8, value, "novice")) watch_skill = .novice;
            if (std.mem.eql(u8, value, "steady")) watch_skill = .steady;
        } else if (std.mem.eql(u8, arg, "--seed")) {
            const value = args.next() orelse "3039";
            watch_seed = std.fmt.parseInt(u32, value, 16) catch 12345;
        } else if (std.mem.eql(u8, arg, "--level")) {
            const value = args.next() orelse "1";
            const parsed = std.fmt.parseInt(usize, value, 10) catch 1;
            level = if (parsed == 0) 0 else @min(parsed, 4) - 1;
        } else if (std.mem.eql(u8, arg, "--ticks")) {
            const value = args.next() orelse "0";
            snapshot_ticks = std.fmt.parseInt(u32, value, 10) catch 0;
        } else if (std.mem.eql(u8, arg, "--help")) {
            output(init.io,
                \\GLOAMWICK - a tiny spark in a very large dark
                \\
                \\  --demo                 20-second autonomous showcase
                \\  --level 1..4           start at a skyway (works with demo/snapshots)
                \\  --trace                run expert bots headlessly
                \\  --watch                trace one bot (use --skill and --seed)
                \\  --skill novice|steady|expert
                \\  --seed HEX             hexadecimal bot seed
                \\  --snapshot --ticks N   render one bot-driven frame
                \\  --title-snapshot       render the title screen once
                \\  --ending-snapshot      render the ending screen once
                \\  --playtest             64-worker, 1536-run scorecard suite
                \\
                \\Move: A/D or arrows. Jump/wall-kick: Space/W/Z. Drop: S+Space.
                \\Wall-slide: hold into a wall.
                \\Dash/break glass: X. Retry: R. Pause: P. Motion: M. Quit: Q.
                \\Title: A/D chooses a level; Enter or Space begins.
                \\
            );
            return;
        } else {
            var message: [256]u8 = undefined;
            var out = util.Buffer.init(&message);
            out.print("Unknown option: {s}\nTry ./zig-out/bin/game --help\n", .{arg});
            output(init.io, out.slice());
            std.process.exit(2);
        }
    }
    if (title_snapshot) {
        var renderer = render.Renderer{};
        output(init.io, renderer.title(42, 0, .{ .score = 12345, .ticks = 5432, .initialized = true }));
        return;
    }
    if (ending_snapshot) {
        var renderer = render.Renderer{};
        output(init.io, renderer.ending(.{ .score = 12345, .ticks = 5432, .wisps = 184, .total_wisps = 224, .shards = 5, .total_shards = 8, .deaths = 0 }));
        return;
    }
    if (do_trace) return trace(init.io);
    if (do_watch) return watch(init.io, level, watch_skill, watch_seed);
    if (snapshot) {
        var state = game.State.init(level);
        var bot = game.Bot.init(watch_skill, if (watch_seed == 12345) 0x715517 else watch_seed);
        bot.collects = true;
        for (0..snapshot_ticks) |_| state.step(bot.input(&state));
        var renderer = render.Renderer{};
        output(init.io, renderer.render(&state, true, false));
        output(init.io, "\n");
        return;
    }
    return interactive(init.io, demo, level);
}
