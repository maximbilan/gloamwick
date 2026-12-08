const std = @import("std");
const game = @import("game.zig");
const render = @import("render.zig");
const playtest = @import("playtest.zig");
const util = @import("util.zig");

const Keyboard = struct {
    left: u8 = 0,
    right: u8 = 0,
    down: u8 = 0,
    jump: u8 = 0,
    jump_pressed: bool = false,
    dash: bool = false,
    quit: bool = false,
    restart: bool = false,
    pause: bool = false,
    enter: bool = false,

    fn key(self: *Keyboard, char: u8) void {
        switch (char) {
            'a', 'A' => self.left = 8,
            'd', 'D' => self.right = 8,
            's', 'S' => self.down = 8,
            'w', 'W', 'z', 'Z', ' ' => {
                if (self.jump == 0) self.jump_pressed = true;
                self.jump = 8;
            },
            'x', 'X' => self.dash = true,
            'q', 'Q' => self.quit = true,
            'r', 'R' => self.restart = true,
            'p', 'P' => self.pause = true,
            '\r', '\n' => self.enter = true,
            3, 27 => self.quit = true,
            else => {},
        }
    }

    fn poll(self: *Keyboard) void {
        self.jump_pressed = false;
        self.dash = false;
        self.restart = false;
        self.pause = false;
        self.enter = false;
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
        const result = game.simulate(level, .expert, 12345 + @as(u32, @intCast(level)), 60 * 75);
        try writer.interface.print("level {d}: finished={} ticks={d} deaths={d} furthest={d} wisps={d} score={d}\n", .{ level + 1, result.finished, result.ticks, result.deaths, result.furthest_x, result.wisps, result.score });
    }
    try writer.interface.flush();
}

fn watch(io: std.Io, level: usize) !void {
    var state = game.State.init(level);
    var bot = game.Bot.init(.expert, 12345 + @as(u32, @intCast(level)));
    var buffer: [4096]u8 = undefined;
    var writer = std.Io.File.stdout().writer(io, &buffer);
    var previous_deaths: u16 = 0;
    for (0..4500) |tick| {
        state.step(bot.input(&state));
        if (state.deaths != previous_deaths or tick % 600 == 0 or state.won) {
            try writer.interface.print("t={d} x={d} y={d} vx={d} vy={d} deaths={d} ground={} won={}\n", .{ tick, @divTrunc(state.player.x, game.unit), @divTrunc(state.player.y, game.unit), state.player.vx, state.player.vy, state.deaths, state.player.on_ground, state.won });
            try writer.interface.flush();
            previous_deaths = state.deaths;
        }
        if (state.won) break;
    }
}

fn demoScene(level: usize) game.State {
    var state = game.State.init(level);
    const starts = [4]i32{ 2, 80, 98, 134 };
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
            raw.cc[@intFromEnum(std.posix.V.MIN)] = 0;
            raw.cc[@intFromEnum(std.posix.V.TIME)] = 0;
            try std.posix.tcsetattr(std.posix.STDIN_FILENO, .FLUSH, raw);
        }
    }
    defer {
        if (old_termios) |original| std.posix.tcsetattr(std.posix.STDIN_FILENO, .FLUSH, original) catch {};
        output(io, "\x1b[0m\x1b[?25h\x1b[?1049l");
    }
    output(io, "\x1b[?1049h\x1b[?25l\x1b[2J\x1b[H");

    var level_index = @min(start_level, 3);
    var state = if (demo) demoScene(level_index) else game.State.init(level_index);
    var bot = game.Bot.init(.expert, 0x715517);
    var keyboard = Keyboard{};
    var renderer = render.Renderer{};
    var paused = false;
    var won_ticks: u32 = 0;
    var total_score: u32 = 0;
    var frame: u64 = 0;
    const started = util.monotonicNs();
    const max_frames: u64 = if (demo) 1200 else std.math.maxInt(u64);

    while (frame < max_frames and !keyboard.quit) : (frame += 1) {
        var input: game.Input = undefined;
        if (demo) {
            if (frame > 0 and frame % 300 == 0) {
                total_score += state.score;
                level_index = @intCast(frame / 300);
                state = demoScene(level_index);
                bot = game.Bot.init(.expert, 0x715517 + @as(u32, @intCast(level_index)));
                won_ticks = 0;
            }
            input = bot.input(&state);
        } else {
            keyboard.poll();
            if (keyboard.pause) paused = !paused;
            if (keyboard.restart) {
                state = game.State.init(level_index);
                paused = false;
            }
            if (state.won and keyboard.enter) {
                total_score += state.score;
                if (level_index == 3) break;
                level_index += 1;
                state = game.State.init(level_index);
                won_ticks = 0;
            }
            input = if (paused or state.won) .{} else keyboard.tick();
        }
        if (!paused) state.step(input);
        if (frame % 2 == 0 or state.won or paused) output(io, renderer.render(&state, demo, paused));

        const next_deadline = started + @as(i64, @intCast(frame + 1)) * (std.time.ns_per_s / 60);
        const now = util.monotonicNs();
        if (next_deadline > now) util.sleepNs(@intCast(next_deadline - now));
    }
    if (!demo and keyboard.quit) return;
    var message: [160]u8 = undefined;
    var out = util.Buffer.init(&message);
    if (demo)
        out.print("\r\nGloamwick demo complete · score {d} · {d} skyways visited.\r\n", .{ @as(u64, total_score) + @as(u64, state.score), @as(u64, level_index) + 1 })
    else
        out.print("\r\nThe light travels on · final score {d}.\r\n", .{total_score + state.score});
    output(io, out.slice());
}

pub fn main(init: std.process.Init) !void {
    var args = std.process.Args.Iterator.init(init.minimal.args);
    _ = args.next();
    var demo = false;
    var do_trace = false;
    var do_watch = false;
    var snapshot = false;
    var level: usize = 0;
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
        } else if (std.mem.eql(u8, arg, "--level")) {
            const value = args.next() orelse "1";
            level = std.fmt.parseInt(usize, value, 10) catch 1;
            level = if (level == 0) 0 else level - 1;
        } else if (std.mem.eql(u8, arg, "--ticks")) {
            const value = args.next() orelse "0";
            snapshot_ticks = std.fmt.parseInt(u32, value, 10) catch 0;
        } else if (std.mem.eql(u8, arg, "--help")) {
            output(init.io, "GLOAMWICK - a tiny spark in a very large dark\n\n  --demo          20-second autonomous showcase\n  --level 1..4    start at a skyway\n  --trace         run expert bots headlessly\n  --snapshot      render one frame (use with --ticks N)\n  --playtest      parallel scorecard suite\n\nMove: A/D or arrows. Jump: Space/W/Z. Dash: X. Retry: R. Pause: P. Quit: Q.\n");
            return;
        }
    }
    if (do_trace) return trace(init.io);
    if (do_watch) return watch(init.io, level);
    if (snapshot) {
        var state = game.State.init(level);
        var bot = game.Bot.init(.expert, 0x715517);
        for (0..snapshot_ticks) |_| state.step(bot.input(&state));
        var renderer = render.Renderer{};
        output(init.io, renderer.render(&state, true, false));
        output(init.io, "\n");
        return;
    }
    return interactive(init.io, demo, level);
}
