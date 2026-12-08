const std = @import("std");
const game = @import("game.zig");
const levels = @import("levels.zig");
const util = @import("util.zig");

pub const columns = 100;
pub const rows = 32;
pub const world_top = 3;
pub const world_height = 24;

const Cell = struct {
    text: []const u8 = " ",
    fg: u8 = 250,
    bg: u8 = 17,
    bold: bool = false,
    char: u8 = 0,
};

pub const TitleBest = struct {
    score: u32 = 0,
    ticks: u64 = 0,
    initialized: bool = false,
};

pub const EndingStats = struct {
    score: u32,
    ticks: u64,
    wisps: u32,
    total_wisps: u32,
    shards: u32,
    total_shards: u32,
    deaths: u32,
};

pub const CheckResult = struct {
    name: []const u8,
    passed: bool,
};

pub const Renderer = struct {
    cells: [rows][columns]Cell = undefined,
    storage: [262144]u8 = undefined,

    fn clear(self: *Renderer, state: *const game.State) void {
        for (0..rows) |y| {
            const bg = if (y >= world_top and y < world_top + world_height)
                skyColor(state.map.theme, y - world_top)
            else
                @as(u8, 16);
            for (0..columns) |x| self.cells[y][x] = .{ .bg = bg };
        }
    }

    fn skyColor(theme: levels.Theme, y: usize) u8 {
        if (y < 8) return theme.sky_top;
        if (y < 16) return theme.sky_bottom;
        return if (theme.sky_bottom > 16) theme.sky_bottom - 1 else 16;
    }

    fn put(self: *Renderer, x: i32, y: i32, glyph: []const u8, fg: u8, bg: u8) void {
        if (x < 0 or x >= columns or y < 0 or y >= rows) return;
        self.cells[@intCast(y)][@intCast(x)] = .{ .text = glyph, .fg = fg, .bg = bg };
    }

    fn putBold(self: *Renderer, x: i32, y: i32, glyph: []const u8, fg: u8, bg: u8) void {
        self.put(x, y, glyph, fg, bg);
        if (x >= 0 and x < columns and y >= 0 and y < rows) self.cells[@intCast(y)][@intCast(x)].bold = true;
    }

    fn text(self: *Renderer, x: i32, y: i32, value: []const u8, fg: u8, bg: u8) void {
        for (value, 0..) |char, i| {
            const px = x + @as(i32, @intCast(i));
            if (px < 0 or px >= columns or y < 0 or y >= rows) continue;
            self.cells[@intCast(y)][@intCast(px)] = .{ .text = "", .char = char, .fg = fg, .bg = bg };
        }
    }

    fn number(self: *Renderer, x: i32, y: i32, comptime fmt: []const u8, args: anytype, fg: u8, bg: u8) void {
        var buffer: [128]u8 = undefined;
        const value = util.Buffer.init(&buffer);
        var out = value;
        out.print(fmt, args);
        self.text(x, y, out.slice(), fg, bg);
    }

    fn background(self: *Renderer, state: *const game.State, camera: i32) void {
        const tick: usize = @intCast(state.tick % 100000);
        const camera_tile: usize = @intCast(@max(0, @divTrunc(camera, game.unit)));
        for (0..world_height) |sy| {
            for (0..columns) |sx| {
                const wx = sx + camera_tile;
                const far = sx + camera_tile / 2;
                const hash = (far * 37 + sy * 61 + far * sy * 3) % 131;
                const y: i32 = @intCast(world_top + sy);
                const bg = skyColor(state.map.theme, sy);
                if (sy < 12 and hash == 7) self.put(@intCast(sx), y, if (state.tick % 40 < 20) "·" else ".", 145, bg);
                switch (state.level_index) {
                    0 => {
                        if ((wx * 11 + sy * 17 + tick * 2) % 89 == 0) self.put(@intCast(sx), y, "'", 75, bg);
                        if (far % 29 == 0 and sy >= 13 and sy <= 19) self.put(@intCast(sx), y, "│", 24, bg);
                        if (sy == 13 and far % 29 < 6) self.put(@intCast(sx), y, "─", 24, bg);
                    },
                    1 => {
                        if (far % 31 == 0 and sy > 5 and sy < 20) self.put(@intCast(sx), y, "│", 60, bg);
                        if ((sy == 7 or sy == 15) and far % 31 < 8) self.put(@intCast(sx), y, "─", 60, bg);
                        if ((far + tick / 20) % 37 == 0 and sy == 10) self.put(@intCast(sx), y, "○", 137, bg);
                        if ((far * 3 + tick / 15) % 47 == 0 and sy == 16) self.put(@intCast(sx), y, "+", 222, bg);
                    },
                    2 => {
                        const root_length = 3 + (far * 7) % 8;
                        if (far % 17 == 0 and sy > 0 and sy < root_length) self.put(@intCast(sx), y, "│", 23, bg);
                        if (far % 17 == 0 and sy == root_length) self.put(@intCast(sx), y, "·", 51, bg);
                        if (far % 23 == 0 and sy == 18) self.put(@intCast(sx), y, "♧", 48, bg);
                        if ((far + tick / 12) % 61 == 0 and sy > 8 and sy < 18) self.put(@intCast(sx), y, "·", 51, bg);
                    },
                    3 => {
                        const ribbon = (far + sy * 5 + tick / 8) % 53;
                        if (sy > 3 and sy < 12 and ribbon < 2) self.put(@intCast(sx), y, "─", if (sy % 3 == 0) 123 else 85, bg);
                        if ((far + sy * 3 + tick / 8) % 97 == 0 and sy < 15) self.put(@intCast(sx), y, "+", state.map.theme.accent, bg);
                    },
                    else => {},
                }
                const ridge = 17 + @as(i32, @intCast((far * 3) % 5));
                if (@as(i32, @intCast(sy)) == ridge and far % 3 != 0) self.put(@intCast(sx), y, "_", state.map.theme.far, bg);
                if (@as(i32, @intCast(sy)) > ridge and sy < 21 and hash % 5 == 0) self.put(@intCast(sx), y, ".", state.map.theme.far, bg);
            }
        }
    }

    fn tile(self: *Renderer, state: *const game.State, t: levels.Tile, sx: i32, sy: i32, wx: usize, wy: usize) void {
        const theme = state.map.theme;
        const bg = skyColor(theme, wy);
        switch (t) {
            .empty, .spawn, .walker, .floater, .sentry, .moving_h, .moving_v => {},
            .stone => {
                const above = if (wy == 0) levels.Tile.empty else state.map.tiles[wy - 1][wx];
                if (above != .stone and above != .brick)
                    self.put(sx, sy, "▀", theme.top, theme.ground)
                else
                    self.put(sx, sy, "█", theme.ground, theme.ground);
            },
            .brick => self.put(sx, sy, "▓", theme.top, theme.ground),
            .cracked => self.put(sx, sy, "▒", theme.accent, theme.ground),
            .oneway => self.put(sx, sy, "═", theme.top, bg),
            .spike => self.put(sx, sy, "▲", 196, bg),
            .mist => self.put(sx, sy, "≈", 67, bg),
            .spring => self.putBold(sx, sy, "↟", 226, bg),
            .wind_left => self.put(sx, sy, "«", 159, bg),
            .wind_right => self.put(sx, sy, "»", 159, bg),
            .wisp => self.putBold(sx, sy, if ((state.tick + wx * 3) % 30 < 15) "✦" else "✧", 230, bg),
            .shard => self.putBold(sx, sy, "◆", 213, bg),
            .checkpoint => {
                const active = state.checkpoint_x == @as(i32, @intCast(wx)) * game.unit;
                self.putBold(sx, sy, "⚑", if (active) 84 else 246, bg);
            },
            .exit => {
                self.putBold(sx, sy, "◈", 231, bg);
                if (wy > 0) self.put(sx, sy - 1, "│", theme.accent, skyColor(theme, wy - 1));
                if (wy > 1) self.put(sx, sy - 2, "·", theme.accent, skyColor(theme, wy - 2));
            },
        }
    }

    fn world(self: *Renderer, state: *const game.State, camera: i32) void {
        const start_x = @max(0, @divTrunc(camera, game.unit));
        for (0..world_height) |wy| {
            for (0..columns + 1) |sx| {
                const wx = start_x + sx;
                if (wx >= state.map.length) continue;
                self.tile(state, state.map.tiles[wy][wx], @as(i32, @intCast(sx)) - (if (camera < 0) @as(i32, 1) else 0), @intCast(world_top + wy), wx, wy);
            }
        }
        for (state.entities[0..state.entity_count]) |e| {
            if (!e.active) continue;
            const ex = @divTrunc(e.x, game.unit) - @divTrunc(camera, game.unit);
            const ey = world_top + @divTrunc(e.y, game.unit);
            switch (e.kind) {
                .walker => {
                    self.put(ex, ey, "Ω", 210, skyColor(state.map.theme, @intCast(@max(0, ey - world_top))));
                    self.put(ex + e.direction, ey, "·", 245, skyColor(state.map.theme, @intCast(@max(0, ey - world_top))));
                },
                .floater => self.put(ex, ey, "⌁", 168, skyColor(state.map.theme, @intCast(@max(0, ey - world_top)))),
                .sentry => {
                    const charging = (state.tick + e.phase) % 180 > 150 and @abs(state.player.x - e.x) < 22 * game.unit;
                    self.putBold(ex, ey, "Ψ", if (charging) 226 else 177, skyColor(state.map.theme, @intCast(@max(0, ey - world_top))));
                    if (charging) self.put(ex + e.direction, ey - 1, "•", 213, skyColor(state.map.theme, @intCast(@max(0, ey - world_top - 1))));
                },
                .moving_h => {
                    const track_y = world_top + @divTrunc(e.oy, game.unit) + 1;
                    for (0..6) |i| {
                        const wx = @divTrunc(e.ox, game.unit) + @as(i32, @intCast(i));
                        if (wx >= 0 and wx < @as(i32, @intCast(state.map.length)) and track_y - world_top >= 0 and track_y - world_top < levels.height and state.map.tiles[@intCast(track_y - world_top)][@intCast(wx)] == .empty) {
                            self.put(wx - @divTrunc(camera, game.unit), track_y, "┄", state.map.theme.far, skyColor(state.map.theme, @intCast(track_y - world_top)));
                        }
                    }
                    for (0..3) |i| self.put(ex + @as(i32, @intCast(i)), ey, "▄", 222, 238);
                },
                .moving_v => {
                    const track_x = @divTrunc(e.ox, game.unit) + 1 - @divTrunc(camera, game.unit);
                    for (0..4) |i| {
                        const wy = @divTrunc(e.oy, game.unit) - @as(i32, @intCast(i));
                        if (wy >= 0 and wy < levels.height) {
                            const wx = @divTrunc(e.ox, game.unit) + 1;
                            if (state.map.tiles[@intCast(wy)][@intCast(wx)] == .empty) self.put(track_x, world_top + wy, "┊", state.map.theme.far, skyColor(state.map.theme, @intCast(wy)));
                        }
                    }
                    for (0..3) |i| self.put(ex + @as(i32, @intCast(i)), ey, "▄", 222, 238);
                },
            }
        }
        for (state.projectiles) |shot| {
            if (!shot.active) continue;
            const sx = @divTrunc(shot.x, game.unit) - @divTrunc(camera, game.unit);
            const sy = world_top + @divTrunc(shot.y, game.unit);
            const shot_bg = skyColor(state.map.theme, @intCast(std.math.clamp(sy - world_top, 0, world_height - 1)));
            self.put(sx - (if (shot.vx > 0) @as(i32, 1) else -1), sy, "·", 177, shot_bg);
            self.putBold(sx, sy, "•", 213, shot_bg);
        }
        for (state.particles) |p| {
            if (!p.active) continue;
            const py = world_top + @divTrunc(p.y, game.unit);
            const particle_bg = skyColor(state.map.theme, @intCast(std.math.clamp(py - world_top, 0, world_height - 1)));
            self.put(@divTrunc(p.x, game.unit) - @divTrunc(camera, game.unit), py, if (p.life > 12) "•" else "·", p.color, particle_bg);
        }
        for (state.popups) |popup| {
            if (!popup.active) continue;
            const sx = @divTrunc(popup.x, game.unit) - @divTrunc(camera, game.unit) - @as(i32, @intCast(popup.text.len / 2));
            const sy = world_top + @divTrunc(popup.y, game.unit);
            const popup_bg = skyColor(state.map.theme, @intCast(std.math.clamp(sy - world_top, 0, world_height - 1)));
            self.text(sx, sy, popup.text, if (popup.life < 10) 244 else popup.color, popup_bg);
        }
        const p = state.player;
        if (state.dead_timer == 0 and (p.invulnerable == 0 or state.tick % 6 < 3)) {
            const px = @divTrunc(p.x + game.player_w / 2, game.unit) - @divTrunc(camera, game.unit);
            const py = world_top + @divTrunc(p.y + game.player_h / 2, game.unit);
            if (p.dash_time != 0) {
                self.put(px - p.facing * 2, py, "·", 117, 16);
                self.put(px - p.facing, py, "•", 159, 16);
            }
            self.put(px - p.facing, py, if (@abs(p.vx) > 5) "∙" else "·", 117, 16);
            const body = if (p.dash_time != 0) "◉" else if (p.land_timer != 0) "●" else if (p.on_ground) "◆" else "◇";
            if (p.invulnerable != 0) {
                const shield_bg = skyColor(state.map.theme, @intCast(std.math.clamp(py - world_top, 0, world_height - 1)));
                self.put(px - 1, py, "(", 117, shield_bg);
                self.put(px + 1, py, ")", 117, shield_bg);
                self.put(px, py - 1, "·", 230, shield_bg);
            }
            self.putBold(px, py, body, 231, 16);
            if (!p.on_ground and p.touch_wall != 0) self.put(px + p.touch_wall, py, "▏", 117, 16);
            self.put(px, py + 1, if (p.land_timer != 0) "–" else if (p.on_ground and @abs(p.vx) > 4) "¨" else " ", 159, 16);
            if (p.on_ground and @abs(p.vx) < 3 and state.tick % 90 < 15) self.put(px + 1, py - 1, "·", 230, skyColor(state.map.theme, @intCast(std.math.clamp(py - world_top - 1, 0, world_height - 1))));
        }
    }

    fn hud(self: *Renderer, state: *const game.State, demo: bool) void {
        self.text(2, 0, "G L O A M W I C K", 231, 16);
        self.text(23, 0, state.map.name, state.map.theme.accent, 16);
        if (demo) self.text(87, 0, "SPARK PILOT", 213, 16);
        self.text(2, 1, "NIX", 231, 16);
        self.text(7, 1, "light", 244, 16);
        for (0..3) |i| self.text(14 + @as(i32, @intCast(i)) * 2, 1, if (i < state.hearts) "<3" else "--", if (i < state.hearts) 203 else 238, 16);
        self.number(23, 1, "wisps {d:0>2}/{d:0>2}", .{ state.wisps, state.total_wisps }, 230, 16);
        self.number(40, 1, "shards {d}/{d}", .{ state.shards, state.total_shards }, 213, 16);
        self.number(53, 1, "score {d:0>6}", .{state.score}, 250, 16);
        self.number(72, 1, "time {d:0>2}:{d:0>2}.{d:0>2}", .{ state.tick / 3600, (state.tick / 60) % 60, (state.tick % 60) * 100 / 60 }, 250, 16);
        for (2..98) |x| {
            self.put(@intCast(x), 2, "─", state.map.theme.far, 16);
            self.put(@intCast(x), 27, "─", state.map.theme.far, 16);
        }
        self.text(2, 28, "A/D move  SPACE jump/wall-kick  S+SPACE drop  X dash  R retry  P pause  Q quit  M motion", 246, 16);
        const px = @divTrunc(state.player.x, game.unit);
        var tip: []const u8 = state.map.subtitle;
        if (state.level_index == 0) {
            if (px < 12) tip = "The dark is wide, little spark. Move with A/D and jump with SPACE.";
            if (px >= 12 and px < 28) tip = "Hold SPACE to rise higher. A late edge-jump still counts.";
            if (px >= 28 and px < 50) tip = "Thorns cost one light. Jump them; press X in the air to dash.";
            if (px >= 50 and px < 75) tip = "Amber springs throw you high. Stomping shades restores dash too.";
            if (px >= 132 and px < 146) tip = "Hold a wall to slide; SPACE kicks. Dash glass; shard heals.";
        }
        if (state.deaths != 0) tip = "X = last death | magenta diamond = shard | white diamond = you";
        self.text(2, 29, tip, 249, 16);
        self.text(2, 30, "DASH ", if (state.player.dash_ready) 117 else 238, 16);
        self.text(7, 30, if (state.player.dash_ready) "READY" else "SPENT", if (state.player.dash_ready) 231 else 242, 16);
        self.text(15, 30, " route ", 244, 16);
        const bar_width = 70;
        const progress = @min(bar_width - 1, @as(usize, @intCast(@max(0, px))) * (bar_width - 1) / state.map.length);
        for (0..bar_width) |i| self.put(23 + @as(i32, @intCast(i)), 30, if (i == progress) "◆" else "─", if (i == progress) 231 else state.map.theme.far, 16);
        for (state.shard_locations[0..state.shard_location_count]) |location| {
            if (state.map.tiles[location.y][location.x] != .shard) continue;
            const marker = @as(usize, location.x) * (bar_width - 1) / state.map.length;
            if (marker != progress) self.put(23 + @as(i32, @intCast(marker)), 30, "◆", 213, 16);
        }
        if (state.deaths != 0) {
            const death_tile: usize = @intCast(@max(0, @divTrunc(state.last_death_x, game.unit)));
            const marker = @min(state.map.length - 1, death_tile) * (bar_width - 1) / state.map.length;
            if (marker != progress) self.put(23 + @as(i32, @intCast(marker)), 30, "×", 203, 16);
        }
        self.text(2, 31, if (demo) "Autonomous courier | deterministic 60 Hz simulation" else if (state.reduce_motion) "Reduced motion | M restores screen shake" else "Carry the last light. Every checkpoint rekindles you.", state.map.theme.accent, 16);
        self.text(80, 31, "100x32 | 256 colours", 240, 16);
    }

    fn transition(self: *Renderer, state: *const game.State) void {
        if (state.transition == 0) return;
        const width: usize = @min(@as(usize, 50), @as(usize, state.transition) * 50 / 15);
        for (0..columns) |x| {
            const covered = x < width or x >= columns - width;
            for (0..rows) |y| {
                if (covered) self.put(@intCast(x), @intCast(y), " ", 16, 16);
            }
        }
        if (width > 0 and width < 50) {
            for (0..rows) |y| {
                self.put(@intCast(width), @intCast(y), "▌", state.map.theme.accent, 16);
                self.put(@intCast(columns - width - 1), @intCast(y), "▐", state.map.theme.accent, 16);
            }
        }
    }

    fn overlay(self: *Renderer, message: []const u8, detail: []const u8, color: u8) void {
        const start: i32 = 25;
        const width: i32 = 50;
        for (11..17) |y| for (start..start + width) |x| self.put(@intCast(x), @intCast(y), " ", 250, 17);
        for (start..start + width) |x| {
            self.put(@intCast(x), 11, "─", color, 17);
            self.put(@intCast(x), 16, "─", color, 17);
        }
        for (11..17) |y| {
            self.put(start, @intCast(y), "│", color, 17);
            self.put(start + width - 1, @intCast(y), "│", color, 17);
        }
        self.put(start, 11, "╭", color, 17);
        self.put(start + width - 1, 11, "╮", color, 17);
        self.put(start, 16, "╰", color, 17);
        self.put(start + width - 1, 16, "╯", color, 17);
        const mx = start + @divTrunc(width - @as(i32, @intCast(message.len)), 2);
        self.text(mx, 13, message, color, 17);
        const dx = start + @divTrunc(width - @as(i32, @intCast(detail.len)), 2);
        self.text(dx, 14, detail, 250, 17);
    }

    fn validateFrame(self: *Renderer, frame: []const u8) bool {
        if (columns != 100 or rows != 32) return false;
        if (!std.mem.startsWith(u8, frame, "\x1b[H") or !std.unicode.utf8ValidateSlice(frame)) return false;
        for (self.cells) |line| for (line) |cell| {
            if (cell.char > 127) return false;
            if (cell.char == 0 and cell.text.len == 0) return false;
            if (!std.unicode.utf8ValidateSlice(cell.text)) return false;
        };
        for (2..rows + 1) |row| {
            var buffer: [24]u8 = undefined;
            var cursor = util.Buffer.init(&buffer);
            cursor.print("\x1b[{d};1H", .{row});
            if (std.mem.indexOf(u8, frame, cursor.slice()) == null) return false;
        }
        return true;
    }

    pub fn mechanicChecks(self: *Renderer) [6]CheckResult {
        var results: [6]CheckResult = undefined;
        for (0..4) |level| {
            var state = game.State.init(level);
            const frame = self.render(&state, false, false);
            results[level] = .{ .name = state.map.name, .passed = self.validateFrame(frame) };
        }
        const title_frame = self.title(42, 0, .{});
        results[4] = .{ .name = "title frame invariants", .passed = self.validateFrame(title_frame) };
        const ending_frame = self.ending(.{ .score = 12345, .ticks = 5432, .wisps = 184, .total_wisps = 224, .shards = 5, .total_shards = 8, .deaths = 0 });
        results[5] = .{ .name = "ending frame invariants", .passed = self.validateFrame(ending_frame) };
        return results;
    }

    fn encode(self: *Renderer) []const u8 {
        var out = util.Buffer.init(&self.storage);
        out.write("\x1b[H");
        var last_fg: u8 = 0;
        var last_bg: u8 = 0;
        var last_bold = false;
        for (0..rows) |y| {
            for (0..columns) |x| {
                const cell = self.cells[y][x];
                if (cell.fg != last_fg or cell.bg != last_bg or cell.bold != last_bold) {
                    out.print("\x1b[0;{s}38;5;{d};48;5;{d}m", .{ if (cell.bold) "1;" else "", cell.fg, cell.bg });
                    last_fg = cell.fg;
                    last_bg = cell.bg;
                    last_bold = cell.bold;
                }
                if (cell.char != 0) out.write(&[1]u8{cell.char}) else out.write(cell.text);
            }
            if (y + 1 < rows) out.print("\x1b[{d};1H", .{y + 2});
        }
        out.write("\x1b[0m");
        return out.slice();
    }

    pub fn render(self: *Renderer, state: *const game.State, demo: bool, paused: bool) []const u8 {
        self.clear(state);
        const shake: i32 = if (state.shake != 0 and !state.reduce_motion) @as(i32, @intCast(state.tick % 3)) - 1 else 0;
        const camera = @divTrunc(state.camera_x + shake * 64, 1);
        self.background(state, camera);
        self.world(state, camera);
        self.hud(state, demo);
        if (!demo and state.tick < 80 and !state.won and state.dead_timer == 0) self.overlay(state.map.name, state.map.subtitle, state.map.theme.accent);
        if (paused) self.overlay("THE RAIN HOLDS ITS BREATH", "Press P to continue", 222);
        if (state.won) {
            const detail = if (demo) "The spark carries on" else if (state.new_best) "NEW BEST - ENTER to continue" else "ENTER to follow the light";
            const rank_title = switch (state.rank()) {
                'S' => "S RANK - SKYWAY REKINDLED",
                'A' => "A RANK - SKYWAY REKINDLED",
                'B' => "B RANK - SKYWAY REKINDLED",
                else => "C RANK - SKYWAY REKINDLED",
            };
            self.overlay(rank_title, detail, 230);
            self.number(34, 15, "SCORE {d:0>6} | W {d}/{d} | S {d}/{d}", .{ state.score, state.wisps, state.total_wisps, state.shards, state.total_shards }, 230, 17);
            if (state.has_best) {
                self.number(29, 12, "BEST {d:0>6} | TIME {d:0>2}:{d:0>2}.{d:0>2}", .{ state.best_score, state.best_ticks / 3600, (state.best_ticks / 60) % 60, (state.best_ticks % 60) * 100 / 60 }, 250, 17);
            } else if (!demo) {
                self.number(34, 12, "CLEAR TIME {d:0>2}:{d:0>2}.{d:0>2}", .{ state.tick / 3600, (state.tick / 60) % 60, (state.tick % 60) * 100 / 60 }, 250, 17);
            }
        }
        if (state.dead_timer > 25) self.overlay("A SPARK, NOT EXTINGUISHED", "Returning to the last flame...", 203);
        self.transition(state);
        return self.encode();
    }

    fn screenBase(self: *Renderer, tick: u64, accent: u8) void {
        for (0..rows) |y| {
            const bg: u8 = if (y < 20) 17 else 16;
            for (0..columns) |x| {
                self.cells[y][x] = .{ .bg = bg };
                if ((x * 41 + y * 17) % 113 == 0 and y < 19) self.put(@intCast(x), @intCast(y), if ((x + tick / 12) % 3 == 0) "·" else ".", accent, bg);
            }
        }
        for (0..columns) |x| {
            const ridge = 24 + (x * 7) % 4;
            for (ridge..31) |y| self.put(@intCast(x), @intCast(y), if (y == ridge) "▀" else "█", 24, 16);
        }
    }

    pub fn title(self: *Renderer, tick: u64, selected: usize, best: TitleBest) []const u8 {
        self.screenBase(tick, 155);
        const logo = [5][]const u8{
            " GGGG  L      OOO   AAA  M   M W   W III  CCC K  K",
            "G     L     O   O A   A MM MM W   W  I  C    K K",
            "G GG  L     O   O AAAAA M M M W W W  I  C    KK",
            "G  G  L     O   O A   A M   M WW WW  I  C    K K",
            " GGG  LLLLL  OOO  A   A M   M W   W III  CCC K  K",
        };
        for (logo, 0..) |line, i| self.text(20, 4 + @as(i32, @intCast(i)), line, 155 + @as(u8, @intCast(i)) * 6, 17);
        self.text(34, 10, "A TINY SPARK IN A VERY LARGE DARK", 230, 17);
        const bob: i32 = if (tick % 60 < 30) 0 else 1;
        self.putBold(49, 14 + bob, "◆", 231, 17);
        self.put(47, 14 + bob, "·", 117, 17);
        self.put(46, 14 + bob, "·", 75, 17);
        self.text(27, 17, "The skyways have forgotten the dawn.", 250, 17);
        self.text(23, 19, "Guide Nix through rain, rust, roots and aurora.", 249, 17);
        self.text(30, 20, "Wisps fuel dashes. Shards restore light.", 249, 17);
        if (best.initialized) {
            self.number(32, 21, "BEST {d:0>6} | TIME {d:0>2}:{d:0>2}.{d:0>2}", .{ best.score, best.ticks / 3600, (best.ticks / 60) % 60, (best.ticks % 60) * 100 / 60 }, 230, 17);
        } else {
            self.text(36, 21, "UNCLEARED - FIND THE BEACON", 240, 17);
        }
        const choices = [4][]const u8{ "I", "II", "III", "IV" };
        const choice_x = [4]i32{ 38, 45, 53, 62 };
        for (choices, 0..) |choice, i| self.text(choice_x[i], 22, choice, if (i == selected) 231 else 240, 17);
        const selected_map = levels.get(selected);
        self.text(50 - @as(i32, @intCast(selected_map.name.len / 2)), 23, selected_map.name, selected_map.theme.accent, 17);
        if (tick % 80 < 55) self.text(30, 24, "A/D CHOOSE | ENTER OR SPACE TO BEGIN", 231, 17);
        self.text(22, 25, "A/D move   WALL slide   SPACE jump/kick   X dash", 246, 17);
        self.text(27, 26, "S+SPACE drop   R retry   P pause   Q quit", 246, 17);
        self.text(30, 29, "4 skyways | 256 colours | 60 Hz", 155, 16);
        self.text(36, 30, "original terminal platformer", 240, 16);
        return self.encode();
    }

    pub fn ending(self: *Renderer, stats: EndingStats) []const u8 {
        self.screenBase(0, 219);
        for (9..23) |x| self.put(@intCast(x), 5, "·", 183, 17);
        self.putBold(50, 6, "◆", 231, 17);
        self.put(48, 6, "·", 219, 17);
        self.put(46, 6, "·", 183, 17);
        self.text(29, 9, "THE DAWN REMEMBERS YOUR NAME", 230, 17);
        self.text(35, 11, "ALL FOUR SKYWAYS REKINDLED", 219, 17);
        const rank: u8 = if (stats.deaths == 0 and stats.wisps == stats.total_wisps and stats.shards == stats.total_shards) 'S' else if (stats.deaths == 0) 'A' else if (stats.deaths <= 6) 'B' else 'C';
        self.number(42, 12, "JOURNEY RANK {c}", .{rank}, 230, 17);
        self.number(36, 14, "FINAL SCORE  {d:0>8}", .{stats.score}, 231, 17);
        self.number(38, 16, "JOURNEY  {d:0>2}:{d:0>2}.{d:0>2}", .{ stats.ticks / 3600, (stats.ticks / 60) % 60, (stats.ticks % 60) * 100 / 60 }, 250, 17);
        self.number(27, 18, "WISPS {d}/{d}  |  SHARDS {d}/{d}", .{ stats.wisps, stats.total_wisps, stats.shards, stats.total_shards }, 230, 17);
        self.text(24, 19, "Somewhere below, a garden catches the first", 249, 17);
        self.text(34, 20, "gold-edged drop of morning rain.", 249, 17);
        self.text(35, 23, "PRESS ANY KEY TO RETURN", 231, 17);
        self.text(38, 26, "Thank you for playing.", 219, 16);
        self.text(39, 29, "G L O A M W I C K", 240, 16);
        return self.encode();
    }
};
