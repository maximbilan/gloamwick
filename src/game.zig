const std = @import("std");
const levels = @import("levels.zig");

pub const unit = 256;
pub const death_rows = levels.height + 4;
pub const player_w = 176;
pub const player_h = 216;
pub const max_entities = 40;
pub const Skill = enum { novice, steady, expert };
pub const DeathCause = enum(u8) { none, fall, mist, damage };

pub const Input = struct {
    left: bool = false,
    right: bool = false,
    down: bool = false,
    jump: bool = false,
    jump_pressed: bool = false,
    dash: bool = false,
};

pub const Player = struct {
    x: i32,
    y: i32,
    vx: i32 = 0,
    vy: i32 = 0,
    facing: i32 = 1,
    on_ground: bool = false,
    on_one_way: bool = false,
    drop_timer: u8 = 0,
    land_timer: u8 = 0,
    spring_time: u8 = 0,
    coyote: u8 = 0,
    jump_buffer: u8 = 0,
    jump_hold: u8 = 0,
    dash_time: u8 = 0,
    dash_ready: bool = true,
    touch_wall: i32 = 0,
    riding: ?usize = null,
    invulnerable: u16 = 0,
};

pub const EntityKind = enum { walker, floater, sentry, moving_h, moving_v };
pub const Entity = struct {
    kind: EntityKind,
    active: bool = true,
    x: i32,
    y: i32,
    ox: i32,
    oy: i32,
    dx: i32 = 0,
    dy: i32 = 0,
    direction: i32 = 1,
    phase: u16 = 0,
};

pub const Particle = struct {
    active: bool = false,
    x: i32 = 0,
    y: i32 = 0,
    vx: i32 = 0,
    vy: i32 = 0,
    life: u8 = 0,
    color: u8 = 255,
};

pub const Popup = struct {
    active: bool = false,
    x: i32 = 0,
    y: i32 = 0,
    life: u8 = 0,
    text: []const u8 = "",
    color: u8 = 231,
    wisp_count: u8 = 0,
};

pub const Projectile = struct {
    active: bool = false,
    x: i32 = 0,
    y: i32 = 0,
    vx: i32 = 0,
    life: u16 = 0,
};

pub const ShardLocation = struct { x: u16, y: u16 };

pub const State = struct {
    map: levels.Map,
    level_index: usize,
    player: Player,
    entities: [max_entities]Entity = undefined,
    entity_count: usize = 0,
    particles: [48]Particle = std.mem.zeroes([48]Particle),
    projectiles: [24]Projectile = std.mem.zeroes([24]Projectile),
    popups: [12]Popup = std.mem.zeroes([12]Popup),
    tick: u64 = 0,
    score: u32 = 0,
    wisps: u16 = 0,
    total_wisps: u16 = 0,
    shards: u16 = 0,
    total_shards: u16 = 0,
    shard_locations: [8]ShardLocation = std.mem.zeroes([8]ShardLocation),
    shard_location_count: u8 = 0,
    hearts: u8 = 3,
    deaths: u16 = 0,
    dead_timer: u16 = 0,
    won: bool = false,
    has_best: bool = false,
    new_best: bool = false,
    transition: u8 = 0,
    reduce_motion: bool = false,
    best_score: u32 = 0,
    best_ticks: u64 = 0,
    checkpoint_x: i32,
    checkpoint_y: i32,
    goal_x: i32 = -1,
    previous_dash: bool = false,
    camera_x: i32 = 0,
    camera_y: i32 = 0,
    shake: u8 = 0,
    last_death_x: i32 = 0,
    last_death_y: i32 = 0,
    death_tiles: [death_rows][levels.width]u16 = std.mem.zeroes([death_rows][levels.width]u16),
    death_heat: [40]u16 = std.mem.zeroes([40]u16),
    fall_heat: [40]u16 = std.mem.zeroes([40]u16),
    mist_heat: [40]u16 = std.mem.zeroes([40]u16),
    damage_heat: [40]u16 = std.mem.zeroes([40]u16),
    fall_deaths: u16 = 0,
    mist_deaths: u16 = 0,
    damage_deaths: u16 = 0,
    rng: u32 = 0x91e10da5,

    pub fn init(level_index: usize) State {
        const map = levels.get(level_index);
        var state = State{
            .map = map,
            .level_index = level_index,
            .player = .{ .x = 2 * unit, .y = 20 * unit },
            .checkpoint_x = 2 * unit,
            .checkpoint_y = 20 * unit,
        };
        for (0..levels.height) |y| {
            for (0..map.length) |x| {
                const marker = map.tiles[y][x];
                switch (marker) {
                    .spawn => {
                        state.player.x = @as(i32, @intCast(x)) * unit;
                        state.player.y = @as(i32, @intCast(y + 1)) * unit - player_h;
                        state.checkpoint_x = state.player.x;
                        state.checkpoint_y = state.player.y;
                        state.map.tiles[y][x] = .empty;
                    },
                    .walker, .floater, .sentry, .moving_h, .moving_v => {
                        if (state.entity_count < max_entities) {
                            const kind: EntityKind = switch (marker) {
                                .walker => .walker,
                                .floater => .floater,
                                .sentry => .sentry,
                                .moving_h => .moving_h,
                                else => .moving_v,
                            };
                            const ey = if (kind == .walker or kind == .sentry)
                                @as(i32, @intCast(y + 1)) * unit - 190
                            else
                                @as(i32, @intCast(y)) * unit;
                            const index = state.entity_count;
                            state.entities[index] = .{
                                .kind = kind,
                                .x = @as(i32, @intCast(x)) * unit,
                                .y = ey,
                                .ox = @as(i32, @intCast(x)) * unit,
                                .oy = ey,
                                .phase = @intCast((x * 17 + y * 7) % 120),
                            };
                            state.entity_count += 1;
                        }
                        state.map.tiles[y][x] = .empty;
                    },
                    .wisp => state.total_wisps += 1,
                    .shard => {
                        state.total_shards += 1;
                        if (state.shard_location_count < 8) {
                            state.shard_locations[state.shard_location_count] = .{ .x = @intCast(x), .y = @intCast(y) };
                            state.shard_location_count += 1;
                        }
                    },
                    .exit => state.goal_x = @as(i32, @intCast(x)) * unit,
                    else => {},
                }
            }
        }
        return state;
    }

    pub fn rank(self: *const State) u8 {
        if (self.deaths == 0 and self.wisps == self.total_wisps and self.shards == self.total_shards) return 'S';
        if (self.deaths == 0) return 'A';
        if (self.deaths <= 2) return 'B';
        return 'C';
    }

    pub fn tile(self: *const State, x: i32, y: i32) levels.Tile {
        if (x < 0 or x >= @as(i32, @intCast(self.map.length)) or y < 0 or y >= levels.height) return .empty;
        return self.map.tiles[@intCast(y)][@intCast(x)];
    }

    pub fn tilePixel(self: *const State, x: i32, y: i32) levels.Tile {
        return self.tile(@divFloor(x, unit), @divFloor(y, unit));
    }

    fn solidTile(t: levels.Tile) bool {
        return t == .stone or t == .brick or t == .cracked;
    }

    pub fn solidPixel(self: *const State, x: i32, y: i32) bool {
        if (x < 0) return true;
        return solidTile(self.tilePixel(x, y));
    }

    fn wispPopupText(count: u8) []const u8 {
        return switch (count) {
            1 => "+100",
            2 => "+200",
            3 => "+300",
            4 => "+400",
            5 => "+500",
            6 => "+600",
            7 => "+700",
            8 => "+800",
            9 => "+900",
            10 => "+1000",
            11 => "+1100",
            12 => "+1200",
            else => "WISPS!",
        };
    }

    fn spawnPopup(self: *State, x: i32, y: i32, text: []const u8, color: u8) void {
        if (std.mem.eql(u8, text, "+100")) {
            for (&self.popups) |*popup| {
                if (!popup.active or popup.wisp_count == 0 or @abs(popup.x - x) >= 4 * unit or @abs(popup.y - y) >= 3 * unit) continue;
                popup.wisp_count += 1;
                popup.text = wispPopupText(popup.wisp_count);
                popup.x = @divTrunc(popup.x + x, 2);
                popup.life = 45;
                return;
            }
        }
        var stack: i32 = 0;
        for (self.popups) |popup| {
            if (popup.active and @abs(popup.x - x) < 4 * unit and @abs(popup.y - y) < 3 * unit) stack += unit;
        }
        for (&self.popups) |*popup| {
            if (popup.active) continue;
            popup.* = .{ .active = true, .x = x, .y = y - stack, .life = 45, .text = text, .color = color, .wisp_count = if (std.mem.eql(u8, text, "+100")) 1 else 0 };
            return;
        }
    }

    fn spawnParticles(self: *State, x: i32, y: i32, color: u8, count: usize, force: i32) void {
        for (0..count) |_| {
            var slot: ?usize = null;
            for (self.particles, 0..) |particle, i| {
                if (!particle.active) {
                    slot = i;
                    break;
                }
            }
            const i = slot orelse return;
            self.rng = self.rng *% 1664525 +% 1013904223;
            const rx: i32 = @intCast((self.rng >> 16) % 17);
            self.rng = self.rng *% 1664525 +% 1013904223;
            const ry: i32 = @intCast((self.rng >> 16) % 17);
            self.particles[i] = .{
                .active = true,
                .x = x,
                .y = y,
                .vx = @divTrunc((rx - 8) * force, 8),
                .vy = @divTrunc(-ry * force, 10),
                .life = 18 + @as(u8, @intCast(ry)),
                .color = color,
            };
        }
    }

    fn updateParticles(self: *State) void {
        for (&self.popups) |*popup| {
            if (!popup.active) continue;
            if (self.tick % 2 == 0) popup.y -= 1;
            if (popup.life == 0) popup.active = false else popup.life -= 1;
        }
        for (&self.particles) |*p| {
            if (!p.active) continue;
            p.x += p.vx;
            p.y += p.vy;
            p.vy += 1;
            if (p.life == 0) p.active = false else p.life -= 1;
        }
    }

    fn triangle(tick: u64, phase: u16) i32 {
        const t: i32 = @intCast((tick + phase) % 120);
        return if (t < 60) t else 120 - t;
    }

    fn updateEntities(self: *State) void {
        for (self.entities[0..self.entity_count]) |*e| {
            if (!e.active) continue;
            const old_x = e.x;
            const old_y = e.y;
            switch (e.kind) {
                .sentry => e.direction = if (self.player.x < e.x) -1 else 1,
                .moving_h => e.x = e.ox + @divTrunc(triangle(self.tick, e.phase) * 3 * unit, 60),
                .moving_v => e.y = e.oy - @divTrunc(triangle(self.tick, e.phase) * 3 * unit, 60),
                .floater => e.y = e.oy - @divTrunc(triangle(self.tick, e.phase) * unit, 60),
                .walker => {
                    const speed = 7 + @as(i32, @intCast(self.level_index));
                    const ahead_x = e.x + if (e.direction > 0) @as(i32, 200) else @as(i32, -10);
                    const wall = self.solidPixel(ahead_x, e.y + 80);
                    const floor_tile = self.solidPixel(ahead_x, e.y + 220);
                    if (wall or !floor_tile) e.direction *= -1 else e.x += e.direction * speed;
                },
            }
            e.dx = e.x - old_x;
            e.dy = e.y - old_y;
        }
    }

    fn updateProjectiles(self: *State) void {
        for (&self.projectiles) |*shot| {
            if (!shot.active) continue;
            shot.x += shot.vx;
            if (shot.life == 0 or self.solidPixel(shot.x, shot.y)) {
                shot.active = false;
            } else shot.life -= 1;
        }
        for (self.entities[0..self.entity_count]) |*e| {
            if (!e.active or e.kind != .sentry) continue;
            if (@abs(self.player.x - e.x) > 22 * unit) continue;
            if ((self.tick + e.phase) % 180 != 0) continue;
            for (&self.projectiles) |*shot| {
                if (shot.active) continue;
                shot.* = .{
                    .active = true,
                    .x = e.x + 95,
                    .y = e.y + 65,
                    .vx = e.direction * 11,
                    .life = 240,
                };
                break;
            }
        }
    }

    fn respawn(self: *State) void {
        self.player = .{ .x = self.checkpoint_x, .y = self.checkpoint_y, .invulnerable = 75 };
        self.projectiles = std.mem.zeroes([24]Projectile);
        self.popups = std.mem.zeroes([12]Popup);
        self.hearts = 3;
        self.dead_timer = 0;
        self.shake = 0;
        const max_camera = @as(i32, @intCast(self.map.length)) * unit - 100 * unit;
        self.camera_x = std.math.clamp(self.checkpoint_x - 31 * unit, 0, @max(0, max_camera));
        self.camera_y = 0;
    }

    fn kill(self: *State, cause: DeathCause) void {
        if (self.dead_timer != 0 or self.won) return;
        self.last_death_x = self.player.x;
        self.last_death_y = self.player.y;
        const ux: usize = @intCast(std.math.clamp(@divFloor(self.player.x, unit), 0, levels.width - 1));
        const uy: usize = @intCast(std.math.clamp(@divFloor(self.player.y, unit), 0, death_rows - 1));
        const bin = @min(39, ux * 40 / self.map.length);
        self.death_tiles[uy][ux] +|= 1;
        self.death_heat[bin] +|= 1;
        switch (cause) {
            .fall => {
                self.fall_deaths += 1;
                self.fall_heat[bin] +|= 1;
            },
            .mist => {
                self.mist_deaths += 1;
                self.mist_heat[bin] +|= 1;
            },
            .damage => {
                self.damage_deaths += 1;
                self.damage_heat[bin] +|= 1;
            },
            .none => {},
        }
        self.deaths += 1;
        self.dead_timer = 42;
        self.shake = 10;
        self.spawnParticles(self.player.x + player_w / 2, self.player.y + player_h / 2, 203, 18, 14);
        self.player.vx = 0;
        self.player.vy = 0;
    }

    fn hurt(self: *State, direction: i32) void {
        if (self.player.invulnerable != 0 or self.dead_timer != 0) return;
        if (self.hearts <= 1) {
            self.kill(.damage);
            return;
        }
        self.hearts -= 1;
        self.player.invulnerable = 75;
        self.player.dash_ready = true;
        self.player.vx = direction * 35;
        self.player.vy = -30;
        self.shake = 5;
    }

    fn moveX(self: *State) void {
        const p = &self.player;
        p.x += p.vx;
        p.touch_wall = 0;
        const y0 = p.y + 5;
        const y1 = p.y + player_h / 2;
        const y2 = p.y + player_h - 5;
        if (p.dash_time != 0 and p.vx != 0) {
            const break_x = if (p.vx > 0) p.x + player_w else p.x;
            for ([3]i32{ y0, y1, y2 }) |sample_y| {
                const tx = @divFloor(break_x, unit);
                const ty = @divFloor(sample_y, unit);
                if (tx < 0 or tx >= @as(i32, @intCast(self.map.length)) or ty < 0 or ty >= levels.height) continue;
                const ux: usize = @intCast(tx);
                const uy: usize = @intCast(ty);
                if (self.map.tiles[uy][ux] != .cracked) continue;
                self.map.tiles[uy][ux] = .empty;
                self.score += 75;
                self.spawnPopup(tx * unit + unit / 2, ty * unit, "+75", self.map.theme.accent);
                self.shake = 3;
                self.spawnParticles(tx * unit + unit / 2, ty * unit + unit / 2, self.map.theme.accent, 10, 9);
            }
        }
        if (p.vx > 0) {
            const edge = p.x + player_w;
            if (self.solidPixel(edge, y0) or self.solidPixel(edge, y1) or self.solidPixel(edge, y2)) {
                p.x = @divFloor(edge, unit) * unit - player_w;
                p.touch_wall = 1;
                p.vx = 0;
            }
        } else if (p.vx < 0) {
            const edge = p.x;
            if (self.solidPixel(edge, y0) or self.solidPixel(edge, y1) or self.solidPixel(edge, y2)) {
                p.x = (@divFloor(edge, unit) + 1) * unit;
                p.touch_wall = -1;
                p.vx = 0;
            }
        }
    }

    fn moveY(self: *State, old_bottom: i32) void {
        const p = &self.player;
        p.y += p.vy;
        p.on_ground = false;
        p.on_one_way = false;
        p.riding = null;
        if (p.vy >= 0) {
            const bottom = p.y + player_h;
            const tx = @divFloor(bottom, unit);
            var landed = false;
            var land_y = tx * unit;
            const xs = [2]i32{ p.x + 5, p.x + player_w - 5 };
            for (xs) |x| {
                const t = self.tilePixel(x, bottom);
                if (solidTile(t)) {
                    landed = true;
                } else if (t == .oneway and p.drop_timer == 0 and old_bottom <= tx * unit + 4) {
                    landed = true;
                    p.on_one_way = true;
                }
            }
            for (self.entities[0..self.entity_count], 0..) |*e, i| {
                if (!e.active or (e.kind != .moving_h and e.kind != .moving_v)) continue;
                if (p.x + player_w <= e.x or p.x >= e.x + 3 * unit) continue;
                if (old_bottom <= e.y + @max(8, e.dy + 8) and bottom >= e.y and e.y <= land_y) {
                    landed = true;
                    land_y = e.y;
                    p.riding = i;
                }
            }
            if (landed) {
                p.y = land_y - player_h;
                p.vy = 0;
                p.on_ground = true;
                p.dash_ready = true;
            }
        } else {
            const top = p.y;
            const ty = @divFloor(top, unit);
            const xs = [2]i32{ p.x + 5, p.x + player_w - 5 };
            for (xs) |x| {
                if (self.solidPixel(x, top)) {
                    p.y = (ty + 1) * unit;
                    p.vy = 0;
                    break;
                }
            }
        }
    }

    fn finish(self: *State) void {
        if (self.won) return;
        self.won = true;
        self.score += 1000 + @as(u32, self.hearts) * 150;
        if (self.deaths == 0) self.score += 500;
        if (self.wisps == self.total_wisps) self.score += 1000;
        self.shake = 4;
        self.spawnParticles(self.player.x + player_w / 2, self.player.y + player_h / 2, 230, 24, 12);
    }

    fn interactions(self: *State) void {
        const p = &self.player;
        const cx = p.x + player_w / 2;
        const cy = p.y + player_h / 2;
        const here = self.tilePixel(cx, cy);
        const feet = self.tilePixel(cx, p.y + player_h - 4);
        if (here == .wind_right or feet == .wind_right) p.vx = @min(p.vx + 3, 44);
        if (here == .wind_left or feet == .wind_left) p.vx = @max(p.vx - 3, -44);
        const spike_edge = @mod(cx, unit);
        if ((here == .spike or feet == .spike) and spike_edge >= 16 and spike_edge < unit - 16 and p.invulnerable == 0) {
            self.hurt(-p.facing);
            return;
        }
        if ((here == .mist or feet == .mist) and p.invulnerable == 0) {
            self.kill(.mist);
            return;
        }
        if ((here == .spring or feet == .spring) and p.vy >= 0) {
            p.vy = -98;
            p.spring_time = 35;
            p.on_ground = false;
            p.dash_ready = true;
            self.spawnPopup(cx, p.y, "LIFT!", 222);
            self.spawnParticles(cx, p.y + player_h, 222, 8, 8);
        }
        const xs = [2]i32{ p.x + player_w / 4, p.x + player_w * 3 / 4 };
        const ys = [2]i32{ p.y + player_h / 3, p.y + player_h * 3 / 4 };
        for (xs) |x| {
            const tx = @divFloor(x, unit);
            if (self.tile(tx, 20) == .checkpoint and self.checkpoint_x != tx * unit) {
                self.checkpoint_x = tx * unit;
                self.checkpoint_y = 21 * unit - player_h;
                self.score += 250;
                self.spawnPopup(x, 20 * unit, "REKINDLED", 84);
                self.spawnParticles(x, 20 * unit, 84, 14, 8);
            }
        }
        for (xs) |x| for (ys) |y| {
            const tx = @divFloor(x, unit);
            const ty = @divFloor(y, unit);
            switch (self.tile(tx, ty)) {
                .wisp => {
                    self.map.tiles[@intCast(ty)][@intCast(tx)] = .empty;
                    self.wisps += 1;
                    self.score += 100;
                    self.spawnPopup(x, y, "+100", 230);
                    p.dash_ready = true;
                    self.spawnParticles(x, y, 230, 9, 7);
                },
                .shard => {
                    self.map.tiles[@intCast(ty)][@intCast(tx)] = .empty;
                    self.shards += 1;
                    self.score += 750;
                    if (self.hearts < 3) {
                        self.hearts += 1;
                        self.spawnPopup(x, y, "+LIGHT", 213);
                    } else {
                        self.score += 250;
                        self.spawnPopup(x, y, "+1000", 213);
                    }
                    self.spawnParticles(x, y, 213, 16, 10);
                },
                .checkpoint => {
                    const spawn_y = ty * unit + unit - player_h;
                    if (self.checkpoint_x != tx * unit) {
                        self.checkpoint_x = tx * unit;
                        self.checkpoint_y = spawn_y;
                        self.score += 250;
                        self.spawnParticles(x, y, 84, 14, 8);
                    }
                },
                .exit => self.finish(),
                else => {},
            }
        };
        if (self.goal_x >= 0 and cx + player_w / 2 >= self.goal_x) self.finish();
        if (p.y > levels.height * unit + 400) self.kill(.fall);
    }

    fn enemyCollisions(self: *State) void {
        const p = &self.player;
        for (self.entities[0..self.entity_count]) |*e| {
            if (!e.active or (e.kind != .walker and e.kind != .floater and e.kind != .sentry)) continue;
            const ew: i32 = if (e.kind == .walker or e.kind == .sentry) 190 else 170;
            const eh: i32 = if (e.kind == .walker or e.kind == .sentry) 190 else 150;
            if (p.x + player_w <= e.x or p.x >= e.x + ew or p.y + player_h <= e.y or p.y >= e.y + eh) continue;
            if (p.dash_time != 0 or (p.vy > 8 and p.y + player_h - p.vy <= e.y + 55)) {
                const dash_hit = p.dash_time != 0;
                e.active = false;
                if (p.dash_time == 0) p.vy = -42 else p.dash_time = 0;
                p.dash_ready = true;
                self.score += 200;
                self.spawnPopup(e.x + @divTrunc(ew, 2), e.y, if (dash_hit) "DASH +200" else "STOMP +200", 175);
                self.spawnParticles(e.x + @divTrunc(ew, 2), e.y + @divTrunc(eh, 2), 175, 12, 9);
            } else {
                self.hurt(if (p.x < e.x) -1 else 1);
            }
        }
    }

    fn projectileCollisions(self: *State) void {
        const p = &self.player;
        for (&self.projectiles) |*shot| {
            if (!shot.active) continue;
            if (p.x + player_w <= shot.x - 35 or p.x >= shot.x + 35 or p.y + player_h <= shot.y - 35 or p.y >= shot.y + 35) continue;
            shot.active = false;
            if (p.dash_time != 0) {
                self.score += 50;
                self.spawnPopup(shot.x, shot.y, "+50", 213);
                self.spawnParticles(shot.x, shot.y, 213, 6, 5);
            } else self.hurt(if (shot.vx > 0) 1 else -1);
        }
    }

    pub fn step(self: *State, input: Input) void {
        self.tick += 1;
        self.updateParticles();
        if (self.won) return;
        if (self.dead_timer != 0) {
            self.dead_timer -= 1;
            if (self.dead_timer == 0) self.respawn();
            self.previous_dash = input.dash;
            return;
        }
        self.updateEntities();
        self.updateProjectiles();
        const p = &self.player;
        if (p.riding) |index| {
            if (index < self.entity_count and self.entities[index].active) {
                p.x += self.entities[index].dx;
                p.y += self.entities[index].dy;
            }
        }
        if (p.invulnerable != 0) p.invulnerable -= 1;
        if (p.drop_timer != 0) p.drop_timer -= 1;
        if (p.land_timer != 0) p.land_timer -= 1;
        if (p.spring_time != 0) p.spring_time -= 1;
        if (p.on_ground) p.coyote = 6 else if (p.coyote != 0) p.coyote -= 1;
        if (input.jump_pressed) p.jump_buffer = 6 else if (p.jump_buffer != 0) p.jump_buffer -= 1;

        const direction: i32 = if (input.left and !input.right) -1 else if (input.right and !input.left) 1 else 0;
        if (direction != 0) p.facing = direction;
        if (p.dash_time != 0) {
            p.dash_time -= 1;
            p.vx = p.facing * 70;
            p.vy = 0;
        } else {
            const acceleration: i32 = if (p.on_ground) 5 else 3;
            const max_speed: i32 = if (self.tilePixel(p.x + player_w / 2, p.y + player_h / 2) == .wind_right) 43 else 31;
            if (direction != 0) {
                p.vx = std.math.clamp(p.vx + direction * acceleration, -max_speed, max_speed);
            } else if (p.on_ground) {
                if (@abs(p.vx) <= 5) p.vx = 0 else if (p.vx > 0) p.vx -= 5 else p.vx += 5;
            } else {
                if (@abs(p.vx) > 1) {
                    if (p.vx > 0) p.vx -= 1 else p.vx += 1;
                }
            }
            if (input.dash and !self.previous_dash and p.dash_ready) {
                p.dash_ready = false;
                p.dash_time = 8;
                p.vx = p.facing * 70;
                p.vy = 0;
                self.spawnParticles(p.x + player_w / 2, p.y + player_h / 2, 117, 8, 5);
            }
        }

        if (p.jump_buffer != 0) {
            if (input.down and p.on_ground and p.on_one_way) {
                p.drop_timer = 10;
                p.y += 12;
                p.vy = 18;
                p.on_ground = false;
                p.on_one_way = false;
                p.jump_buffer = 0;
                p.riding = null;
            } else if (p.on_ground or p.coyote != 0) {
                p.vy = -55;
                p.on_ground = false;
                p.coyote = 0;
                p.jump_buffer = 0;
                p.jump_hold = 13;
                p.riding = null;
                self.spawnParticles(p.x + player_w / 2, p.y + player_h, 151, 5, 4);
            } else if (p.touch_wall != 0) {
                p.vy = -52;
                p.vx = -p.touch_wall * 38;
                p.facing = -p.touch_wall;
                p.jump_buffer = 0;
                p.jump_hold = 12;
                p.dash_ready = true;
            }
        }
        if (p.dash_time == 0) {
            const gravity: i32 = if (input.jump and p.jump_hold != 0 and p.vy < 0) 1 else 3;
            p.vy = @min(p.vy + gravity, 55);
            if (p.jump_hold != 0) p.jump_hold -= 1;
            if (!input.jump and p.spring_time == 0 and p.vy < -20) p.vy = -20;
            if (!p.on_ground and p.touch_wall != 0 and p.vy > 10) p.vy = 10;
        }
        const old_bottom = p.y + player_h;
        const was_on_ground = p.on_ground;
        self.moveX();
        self.moveY(old_bottom);
        if (!was_on_ground and p.on_ground) {
            p.land_timer = 7;
            if (old_bottom < p.y + player_h - 18) {
                self.spawnParticles(p.x + player_w / 2, p.y + player_h, self.map.theme.top, 6, 5);
                if (old_bottom < p.y + player_h - 45) self.shake = 2;
            }
        }
        if (p.on_ground and @abs(p.vx) > 17 and self.tick % 12 == 0) {
            self.spawnParticles(p.x + player_w / 2, p.y + player_h, self.map.theme.top, 1, 2);
        }
        self.interactions();
        self.enemyCollisions();
        self.projectileCollisions();
        self.previous_dash = input.dash;

        const target_x = p.x - 36 * unit + p.facing * 5 * unit;
        const max_camera = @as(i32, @intCast(self.map.length)) * unit - 100 * unit;
        self.camera_x += @divTrunc(std.math.clamp(target_x, 0, @max(0, max_camera)) - self.camera_x, 7);
        self.camera_y = 0;
        if (self.shake != 0) self.shake -= 1;
    }
};

pub const Bot = struct {
    skill: Skill,
    rng: u32,
    cached: Input = .{},
    jump_frames: u8 = 0,
    previous_jump: bool = false,
    best_x: i32 = 0,
    stuck: u16 = 0,
    dash_pulse: u8 = 0,
    retry_x: i32 = 0,
    recovering: bool = false,
    collects: bool = false,
    chimney_direction: i32 = 0,

    pub fn init(skill: Skill, seed: u32) Bot {
        return .{ .skill = skill, .rng = seed | 1 };
    }

    fn random(self: *Bot) u32 {
        self.rng ^= self.rng << 13;
        self.rng ^= self.rng >> 17;
        self.rng ^= self.rng << 5;
        return self.rng;
    }

    pub fn input(self: *Bot, state: *const State) Input {
        if (state.dead_timer != 0) {
            self.previous_jump = false;
            self.retry_x = state.last_death_x;
            self.recovering = true;
            if (self.skill == .expert) {
                self.best_x = state.checkpoint_x;
                self.stuck = 0;
                self.jump_frames = 0;
                self.cached = .{};
            }
            return .{};
        }
        const p = state.player;
        if (self.collects and state.level_index == 0 and state.map.tiles[10][140] == .shard and p.x > 136 * unit and p.x < 143 * unit) {
            if (p.touch_wall != 0) {
                self.chimney_direction = -p.touch_wall;
            } else if (p.on_ground or self.chimney_direction == 0) {
                self.chimney_direction = if (p.x < 140 * unit) 1 else -1;
            }
            return .{
                .left = self.chimney_direction < 0,
                .right = self.chimney_direction > 0,
                .jump = true,
                .jump_pressed = p.on_ground or p.touch_wall != 0,
                .dash = p.y < 12 * unit and p.dash_ready and state.tick % 6 == 0,
            };
        }
        if (self.recovering and p.x > self.retry_x + 3 * unit) self.recovering = false;
        const learning = self.recovering and p.x > self.retry_x - 6 * unit;
        const interval: u64 = if (learning) 1 else switch (self.skill) {
            .novice => 9,
            .steady => 4,
            .expert => 1,
        };
        var wants_jump = false;
        const foot_y = p.y + player_h + 20;
        const ahead = p.x + player_w / 2 + 90;
        const floor_ahead = state.solidPixel(ahead, foot_y) or state.tilePixel(ahead, foot_y) == .oneway;
        const wall_ahead = state.solidPixel(p.x + player_w + 25, p.y + player_h - 25);
        var danger = false;
        for (0..7) |i| {
            const probe_x = ahead + @as(i32, @intCast(i)) * 40;
            switch (state.tilePixel(probe_x, p.y + player_h - 8)) {
                .spike, .mist => danger = true,
                else => {},
            }
        }
        var enemy_ahead = false;
        for (state.entities[0..state.entity_count]) |e| {
            if (!e.active or (e.kind != .walker and e.kind != .floater and e.kind != .sentry)) continue;
            if (e.x > p.x and e.x - p.x < 2 * unit and @abs(e.y - p.y) < 2 * unit) enemy_ahead = true;
        }
        for (state.projectiles) |shot| {
            if (!shot.active) continue;
            if (shot.x > p.x and shot.x - p.x < 4 * unit and @abs(shot.y - p.y - player_h / 2) < unit) enemy_ahead = true;
        }
        if ((p.on_ground or p.coyote != 0) and (!floor_ahead or wall_ahead or danger or enemy_ahead)) wants_jump = true;
        var safe_collectible_floor = true;
        if (self.collects) {
            for (1..9) |i| {
                const probe_x = p.x + player_w / 2 + @divTrunc(@as(i32, @intCast(i)) * unit, 2);
                if (!state.solidPixel(probe_x, foot_y) and state.tilePixel(probe_x, foot_y) != .oneway) safe_collectible_floor = false;
            }
        }
        if (self.collects and p.on_ground and safe_collectible_floor and !danger and !wall_ahead) {
            for (0..5) |x_index| for (0..4) |y_index| {
                const probe_x = p.x + player_w / 2 + @divTrunc(@as(i32, @intCast(x_index)) * unit, 2);
                const probe_y = p.y + player_h / 2 - @as(i32, @intCast(y_index)) * unit;
                const t = state.tilePixel(probe_x, probe_y);
                if (t == .wisp or t == .shard) wants_jump = true;
            };
        }
        if (!p.on_ground and p.touch_wall != 0 and p.vy > 0) wants_jump = true;
        if (self.jump_frames != 0) wants_jump = true;

        if (state.tick % interval == 0) {
            var jump_now = wants_jump and self.jump_frames == 0;
            const mistake_chance: u32 = if (learning) 0 else switch (self.skill) {
                .novice => 7,
                .steady => 2,
                .expert => 0,
            };
            if (jump_now and mistake_chance != 0 and self.random() % 100 < mistake_chance) jump_now = false;
            if (jump_now) self.jump_frames = if (learning) 13 else switch (self.skill) {
                .novice => 7,
                .steady => if (state.solidPixel(p.x + player_w / 2, unit / 2)) 9 else 11,
                .expert => 13,
            };
            self.cached.right = true;
            self.cached.left = false;
            self.cached.jump = self.jump_frames != 0;
            self.cached.jump_pressed = jump_now;
            self.cached.dash = false;
            if (!p.on_ground and p.dash_ready and p.vy >= -5 and !floor_ahead) {
                var landing = false;
                for (1..7) |i| {
                    const x = ahead + @as(i32, @intCast(i)) * unit;
                    if (state.solidPixel(x, foot_y) or state.tilePixel(x, foot_y) == .oneway) {
                        landing = true;
                        break;
                    }
                }
                if (!landing or ((self.skill == .expert or learning) and p.vy > 15)) self.cached.dash = true;
            }
        } else {
            self.cached.jump_pressed = false;
            self.cached.dash = false;
        }
        if (self.jump_frames != 0) self.jump_frames -= 1;
        self.cached.jump = self.jump_frames != 0;

        if (p.x > self.best_x + 12) {
            self.best_x = p.x;
            self.stuck = 0;
        } else self.stuck += 1;
        if (self.stuck > 85) {
            self.cached.right = true;
            self.cached.jump = true;
            if (self.stuck == 86) self.cached.jump_pressed = true;
            if (self.stuck % 50 == 0) self.cached.dash = true;
            if (self.stuck > 180) self.stuck = 0;
        }
        self.previous_jump = self.cached.jump;
        return self.cached;
    }
};

pub const RunResult = struct {
    finished: bool = false,
    crashed: bool = false,
    ticks: u32 = 0,
    deaths: u16 = 0,
    fall_deaths: u16 = 0,
    mist_deaths: u16 = 0,
    damage_deaths: u16 = 0,
    wisps: u16 = 0,
    shards: u16 = 0,
    score: u32 = 0,
    furthest_x: u16 = 0,
    death_tiles: [death_rows][levels.width]u16 = std.mem.zeroes([death_rows][levels.width]u16),
    death_heat: [40]u16 = std.mem.zeroes([40]u16),
    fall_heat: [40]u16 = std.mem.zeroes([40]u16),
    mist_heat: [40]u16 = std.mem.zeroes([40]u16),
    damage_heat: [40]u16 = std.mem.zeroes([40]u16),
};

pub fn simulate(level_index: usize, skill: Skill, seed: u32, max_ticks: u32) RunResult {
    var state = State.init(level_index);
    var bot = Bot.init(skill, seed);
    var result = RunResult{};
    while (result.ticks < max_ticks and !state.won) {
        const input = bot.input(&state);
        state.step(input);
        result.ticks += 1;
        result.furthest_x = @max(result.furthest_x, @as(u16, @intCast(@min(65535, @max(0, @divTrunc(state.player.x, unit))))));
        if (state.deaths > 30000 or state.player.x < -unit * 4) {
            result.crashed = true;
            break;
        }
    }
    result.finished = state.won;
    result.deaths = state.deaths;
    result.fall_deaths = state.fall_deaths;
    result.mist_deaths = state.mist_deaths;
    result.damage_deaths = state.damage_deaths;
    result.wisps = state.wisps;
    result.shards = state.shards;
    result.score = state.score;
    result.death_tiles = state.death_tiles;
    result.death_heat = state.death_heat;
    result.fall_heat = state.fall_heat;
    result.mist_heat = state.mist_heat;
    result.damage_heat = state.damage_heat;
    return result;
}

fn chimneyShardPassed() bool {
    var state = State.init(0);
    state.entity_count = 0;
    state.player = .{ .x = 140 * unit + 20, .y = 18 * unit - player_h, .on_ground = true, .on_one_way = true };
    var direction: i32 = -1;
    for (0..240) |_| {
        if (state.shards != 0) return true;
        var input = Input{ .jump = true, .left = direction < 0, .right = direction > 0 };
        if (state.player.on_ground or state.player.touch_wall != 0) {
            if (state.player.touch_wall != 0) direction = -state.player.touch_wall else direction = if (state.player.x < 140 * unit) 1 else -1;
            input.left = direction < 0;
            input.right = direction > 0;
            input.jump_pressed = true;
        }
        if (state.player.y < 12 * unit and state.player.dash_ready and state.tick % 6 == 0) input.dash = true;
        state.step(input);
    }
    return state.shards != 0;
}

fn jumpShardPassed(level: usize, start_x: i32, move_right: bool) bool {
    var state = State.init(level);
    state.entity_count = 0;
    state.player.x = start_x * unit;
    state.player.y = 21 * unit - player_h;
    var target_x = start_x;
    var closest: u32 = std.math.maxInt(u32);
    for (state.shard_locations[0..state.shard_location_count]) |location| {
        const distance = @abs(@as(i32, location.x) - start_x);
        if (distance < closest) {
            closest = distance;
            target_x = location.x;
        }
    }
    for (0..120) |_| {
        const input = Input{
            .right = move_right and state.player.x < target_x * unit,
            .left = move_right and state.player.x > (target_x + 1) * unit,
            .jump = true,
            .jump_pressed = state.player.on_ground,
        };
        state.step(input);
        if (state.shards != 0) return true;
    }
    return false;
}

fn springShardPassed(level: usize, start_x: i32, move_right: bool) bool {
    var state = State.init(level);
    state.entity_count = 0;
    state.player.x = start_x * unit;
    state.player.y = 21 * unit - player_h;
    for (0..90) |_| state.step(.{ .right = move_right });
    return state.shards >= 1;
}

pub const MechanicResult = struct {
    name: []const u8,
    passed: bool,
};

fn seededReplayPassed() bool {
    const a = simulate(1, .steady, 0x51ed1234, 2400);
    const b = simulate(1, .steady, 0x51ed1234, 2400);
    if (a.finished != b.finished or a.crashed != b.crashed or a.ticks != b.ticks or a.deaths != b.deaths) return false;
    if (a.score != b.score or a.wisps != b.wisps or a.shards != b.shards or a.furthest_x != b.furthest_x) return false;
    for (0..40) |i| if (a.death_heat[i] != b.death_heat[i]) return false;
    for (0..death_rows) |y| for (0..levels.width) |x| {
        if (a.death_tiles[y][x] != b.death_tiles[y][x]) return false;
    };
    return true;
}

fn reducedMotionPassed() bool {
    var normal = State.init(0);
    var reduced = State.init(0);
    reduced.reduce_motion = true;
    var bot = Bot.init(.expert, 0x715517);
    for (0..600) |_| {
        const input = bot.input(&normal);
        normal.step(input);
        reduced.step(input);
        if (normal.player.x != reduced.player.x or normal.player.y != reduced.player.y or normal.player.vx != reduced.player.vx or normal.player.vy != reduced.player.vy) return false;
        if (normal.score != reduced.score or normal.deaths != reduced.deaths or normal.wisps != reduced.wisps or normal.shards != reduced.shards) return false;
        if (normal.entity_count != reduced.entity_count) return false;
        for (normal.entities[0..normal.entity_count], reduced.entities[0..reduced.entity_count]) |a, b| {
            if (a.active != b.active or a.x != b.x or a.y != b.y) return false;
        }
        for (0..levels.height) |y| for (0..levels.width) |x| {
            if (normal.map.tiles[y][x] != reduced.map.tiles[y][x]) return false;
        };
    }
    return true;
}

fn levelDataPassed() bool {
    for (0..4) |level| {
        const state = State.init(level);
        if (state.map.length < 100 or state.map.length > levels.width) return false;
        if (state.goal_x < 0 or state.entity_count > max_entities) return false;
        if (state.total_wisps == 0 or state.total_shards != state.shard_location_count) return false;
        var exits: usize = 0;
        var checkpoints: usize = 0;
        for (0..state.map.length) |x| for (0..levels.height) |y| {
            switch (state.map.tiles[y][x]) {
                .exit => exits += 1,
                .checkpoint => checkpoints += 1,
                else => {},
            }
        };
        if (exits != 1 or checkpoints == 0) return false;
    }
    return true;
}

pub fn mechanicChecks() [26]MechanicResult {
    var drop = State.init(0);
    drop.entity_count = 0;
    drop.map.tiles = std.mem.zeroes([levels.height][levels.width]levels.Tile);
    drop.map.tiles[10][4] = .oneway;
    drop.player = .{ .x = 4 * unit + 20, .y = 10 * unit - player_h, .on_ground = true, .on_one_way = true };
    drop.step(.{ .down = true, .jump = true, .jump_pressed = true });
    const drop_started = drop.player.drop_timer != 0 and !drop.player.on_ground and drop.player.vy > 0;
    for (0..12) |_| drop.step(.{ .down = true });
    const drop_passed = drop_started and drop.player.y + player_h > 11 * unit;

    var coyote = State.init(0);
    coyote.entity_count = 0;
    coyote.map.tiles = std.mem.zeroes([levels.height][levels.width]levels.Tile);
    coyote.player = .{ .x = 4 * unit, .y = 10 * unit, .on_ground = false, .coyote = 5 };
    coyote.step(.{ .jump = true, .jump_pressed = true });
    const coyote_passed = coyote.player.vy < 0 and coyote.player.jump_hold != 0;

    var wall = State.init(0);
    wall.entity_count = 0;
    wall.map.tiles = std.mem.zeroes([levels.height][levels.width]levels.Tile);
    for (0..levels.height) |y| wall.map.tiles[y][5] = .stone;
    wall.player = .{ .x = 5 * unit - player_w, .y = 10 * unit, .vx = 10 };
    wall.step(.{ .right = true });
    wall.step(.{ .left = true, .jump = true, .jump_pressed = true });
    const wall_passed = wall.player.vx < 0 and wall.player.vy < 0;

    var slide = State.init(0);
    slide.entity_count = 0;
    slide.player = .{ .x = 4 * unit, .y = 10 * unit, .vy = 30, .touch_wall = 1 };
    slide.step(.{});
    const slide_passed = !slide.player.on_ground and slide.player.vy <= 10;

    var dash = State.init(0);
    dash.entity_count = 0;
    dash.player.y = 10 * unit;
    dash.player.on_ground = false;
    dash.step(.{ .dash = true });
    const dash_passed = dash.player.dash_time != 0 and !dash.player.dash_ready and @abs(dash.player.vx) > 31;

    var checkpoint = State.init(0);
    checkpoint.entity_count = 0;
    checkpoint.player.x = 79 * unit;
    checkpoint.player.y = 8 * unit;
    checkpoint.step(.{});
    const checkpoint_passed = checkpoint.checkpoint_x == 79 * unit;

    var sentry = State.init(0);
    sentry.entity_count = 1;
    sentry.entities[0] = .{
        .kind = .sentry,
        .x = sentry.player.x + 5 * unit,
        .y = sentry.player.y,
        .ox = sentry.player.x + 5 * unit,
        .oy = sentry.player.y,
        .phase = 179,
    };
    sentry.step(.{});
    var shot_spawned = false;
    for (sentry.projectiles) |shot| if (shot.active) {
        shot_spawned = true;
    };

    var goal = State.init(0);
    goal.entity_count = 0;
    goal.goal_x = goal.player.x;
    const score_before_goal = goal.score;
    goal.step(.{});
    const score_at_goal = goal.score;
    goal.step(.{});
    const goal_passed = goal.won and score_at_goal > score_before_goal and goal.score == score_at_goal;

    var glass = State.init(0);
    glass.entity_count = 0;
    glass.map.tiles = std.mem.zeroes([levels.height][levels.width]levels.Tile);
    glass.map.tiles[10][5] = .cracked;
    glass.player = .{ .x = 5 * unit - player_w - 10, .y = 10 * unit };
    glass.step(.{ .dash = true });
    const glass_passed = glass.map.tiles[10][5] == .empty and glass.score >= 75;

    var carry = State.init(0);
    carry.map.tiles = std.mem.zeroes([levels.height][levels.width]levels.Tile);
    carry.entity_count = 1;
    carry.entities[0] = .{ .kind = .moving_h, .x = 4 * unit, .y = 10 * unit, .ox = 4 * unit, .oy = 10 * unit };
    carry.player = .{ .x = 4 * unit + 20, .y = 10 * unit - player_h, .on_ground = true, .riding = 0 };
    const carry_start_x = carry.player.x;
    carry.step(.{});
    const carry_passed = carry.player.x == carry_start_x + carry.entities[0].dx and carry.player.riding == 0 and carry.player.on_ground;

    var upward = State.init(0);
    upward.entity_count = 0;
    upward.map.tiles = std.mem.zeroes([levels.height][levels.width]levels.Tile);
    upward.map.tiles[10][5] = .oneway;
    upward.player = .{ .x = 5 * unit + 20, .y = 11 * unit, .vy = -55 };
    for (0..12) |_| upward.step(.{ .jump = true });
    const passed_through = upward.player.y < 10 * unit;
    for (0..100) |_| upward.step(.{});
    const upward_passed = passed_through and upward.player.on_ground and upward.player.y == 10 * unit - player_h;

    var spike = State.init(0);
    spike.entity_count = 0;
    spike.map.tiles = std.mem.zeroes([levels.height][levels.width]levels.Tile);
    spike.map.tiles[11][4] = .spike;
    spike.player = .{ .x = 4 * unit + 20, .y = 11 * unit, .dash_ready = false };
    spike.step(.{});
    const spike_passed = spike.hearts == 2 and spike.deaths == 0 and spike.player.invulnerable != 0 and spike.player.dash_ready;

    var graze = State.init(0);
    graze.entity_count = 0;
    graze.map.tiles = std.mem.zeroes([levels.height][levels.width]levels.Tile);
    graze.map.tiles[11][4] = .spike;
    graze.player = .{ .x = 4 * unit + 8 - player_w / 2, .y = 11 * unit };
    graze.step(.{});
    const graze_passed = graze.hearts == 3 and graze.deaths == 0;

    var respawn = State.init(0);
    respawn.camera_x = 100 * unit;
    respawn.dead_timer = 1;
    respawn.step(.{});
    const respawn_passed = respawn.player.invulnerable != 0 and respawn.camera_x < 10 * unit;

    var heal = State.init(0);
    heal.entity_count = 0;
    heal.map.tiles = std.mem.zeroes([levels.height][levels.width]levels.Tile);
    heal.map.tiles[10][4] = .shard;
    heal.player = .{ .x = 4 * unit + 20, .y = 10 * unit };
    heal.hearts = 1;
    heal.step(.{});
    const heal_passed = heal.hearts == 2 and heal.shards == 1;

    return .{
        .{ .name = "one-way drop-through", .passed = drop_passed },
        .{ .name = "coyote-time jump", .passed = coyote_passed },
        .{ .name = "wall-kick", .passed = wall_passed },
        .{ .name = "wall-slide fall cap", .passed = slide_passed },
        .{ .name = "air-dash state", .passed = dash_passed },
        .{ .name = "checkpoint column crossing", .passed = checkpoint_passed },
        .{ .name = "sentry projectile cycle", .passed = shot_spawned },
        .{ .name = "one-shot goal bonus", .passed = goal_passed },
        .{ .name = "dash-break brittle glass", .passed = glass_passed },
        .{ .name = "moving-platform carry", .passed = carry_passed },
        .{ .name = "one-way upward passage", .passed = upward_passed },
        .{ .name = "spike damage and invulnerability", .passed = spike_passed },
        .{ .name = "spike edge graze tolerance", .passed = graze_passed },
        .{ .name = "checkpoint camera respawn", .passed = respawn_passed },
        .{ .name = "Underlight spring shard route", .passed = springShardPassed(2, 44, false) },
        .{ .name = "Spire high spring shard route", .passed = springShardPassed(3, 77, false) },
        .{ .name = "Spire final spring shard route", .passed = springShardPassed(3, 149, true) },
        .{ .name = "Gardens wall-kick chimney shard", .passed = chimneyShardPassed() },
        .{ .name = "Causeway platform shard", .passed = jumpShardPassed(1, 80, true) },
        .{ .name = "Causeway spring shard", .passed = springShardPassed(1, 127, false) },
        .{ .name = "Underlight thin-platform shard", .passed = jumpShardPassed(2, 112, false) },
        .{ .name = "Spire running-platform shard", .passed = jumpShardPassed(3, 27, true) },
        .{ .name = "shard light restoration", .passed = heal_passed },
        .{ .name = "all level data integrity", .passed = levelDataPassed() },
        .{ .name = "reduced-motion simulation parity", .passed = reducedMotionPassed() },
        .{ .name = "same-seed deterministic replay", .passed = seededReplayPassed() },
    };
}
