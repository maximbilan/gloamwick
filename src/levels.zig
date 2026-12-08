const std = @import("std");

pub const width = 176;
pub const height = 24;

pub const Tile = enum(u8) {
    empty,
    stone,
    brick,
    cracked,
    oneway,
    spike,
    mist,
    spring,
    wind_left,
    wind_right,
    wisp,
    shard,
    checkpoint,
    exit,
    spawn,
    walker,
    floater,
    sentry,
    moving_h,
    moving_v,
};

pub const Theme = struct {
    sky_top: u8,
    sky_bottom: u8,
    far: u8,
    ground: u8,
    top: u8,
    accent: u8,
};

pub const Map = struct {
    tiles: [height][width]Tile = std.mem.zeroes([height][width]Tile),
    length: usize,
    name: []const u8,
    subtitle: []const u8,
    theme: Theme,

    pub fn set(self: *Map, x: usize, y: usize, tile: Tile) void {
        if (x < width and y < height) self.tiles[y][x] = tile;
    }

    pub fn row(self: *Map, x0: usize, x1: usize, y: usize, tile: Tile) void {
        if (y >= height) return;
        var x = x0;
        while (x <= x1 and x < width) : (x += 1) self.tiles[y][x] = tile;
    }

    pub fn fill(self: *Map, x0: usize, x1: usize, y0: usize, y1: usize, tile: Tile) void {
        var y = y0;
        while (y <= y1 and y < height) : (y += 1) self.row(x0, x1, y, tile);
    }

    pub fn ground(self: *Map, x0: usize, x1: usize, top: usize) void {
        self.fill(x0, x1, top, height - 1, .stone);
    }

    pub fn platform(self: *Map, x0: usize, x1: usize, y: usize) void {
        self.row(x0, x1, y, .brick);
    }

    pub fn wisps(self: *Map, x0: usize, count: usize, y: usize, stride: usize) void {
        for (0..count) |i| self.set(x0 + i * stride, y, .wisp);
    }
};

const base_themes = [4]Theme{
    .{ .sky_top = 17, .sky_bottom = 18, .far = 24, .ground = 65, .top = 114, .accent = 155 },
    .{ .sky_top = 53, .sky_bottom = 54, .far = 60, .ground = 137, .top = 180, .accent = 222 },
    .{ .sky_top = 16, .sky_bottom = 17, .far = 54, .ground = 91, .top = 141, .accent = 51 },
    .{ .sky_top = 57, .sky_bottom = 56, .far = 61, .ground = 97, .top = 183, .accent = 219 },
};

pub fn get(level: usize) Map {
    var map = Map{
        .length = 152,
        .name = "I - THE DRIZZLE GARDENS",
        .subtitle = "Where the last rain learned to glow",
        .theme = base_themes[0],
    };
    switch (level) {
        0 => garden(&map),
        1 => causeway(&map),
        2 => underlight(&map),
        3 => spire(&map),
        else => garden(&map),
    }
    return map;
}

fn garden(m: *Map) void {
    m.length = 152;
    m.ground(0, 20, 21);
    m.row(21, 22, 21, .oneway);
    m.ground(25, 44, 21);
    m.ground(49, 69, 21);
    m.ground(75, 101, 21);
    m.ground(107, 151, 21);
    m.set(2, 20, .spawn);
    m.wisps(7, 5, 19, 2);
    m.platform(13, 17, 18);
    m.set(15, 17, .wisp);
    m.wisps(20, 6, 17, 1);
    m.set(30, 20, .walker);
    m.platform(31, 35, 18);
    m.wisps(32, 3, 16, 1);
    m.set(38, 20, .spike);
    m.set(39, 20, .spike);
    m.wisps(44, 6, 17, 1);
    m.set(54, 20, .spring);
    m.platform(52, 58, 16);
    m.wisps(53, 5, 14, 1);
    m.set(63, 20, .walker);
    m.set(70, 18, .moving_h);
    m.wisps(69, 7, 15, 1);
    m.set(79, 20, .checkpoint);
    m.set(83, 20, .walker);
    m.platform(85, 90, 18);
    m.wisps(86, 4, 16, 1);
    m.set(93, 20, .spike);
    m.set(94, 20, .spike);
    m.wisps(101, 7, 16, 1);
    m.row(102, 103, 21, .oneway);
    m.row(103, 104, 20, .oneway);
    m.set(110, 20, .sentry);
    m.set(117, 20, .checkpoint);
    m.platform(114, 120, 17);
    m.set(117, 16, .wisp);
    m.row(138, 142, 18, .oneway);
    m.fill(138, 138, 11, 17, .brick);
    m.fill(142, 142, 11, 17, .brick);
    m.wisps(140, 1, 15, 1);
    m.wisps(140, 1, 13, 1);
    m.set(139, 11, .cracked);
    m.set(141, 11, .cracked);
    m.set(140, 10, .shard);
    m.set(127, 20, .spike);
    m.set(128, 20, .spike);
    m.set(136, 20, .checkpoint);
    m.set(148, 20, .exit);
    m.wisps(139, 6, 19, 2);
}

fn causeway(m: *Map) void {
    m.length = 164;
    m.name = "II - THE COPPERWIND CAUSEWAY";
    m.subtitle = "Ride the machinery above a sea of cloud";
    m.theme = base_themes[1];
    m.ground(0, 16, 21);
    m.ground(22, 35, 21);
    m.ground(42, 51, 21);
    m.ground(55, 73, 21);
    m.ground(80, 88, 21);
    m.ground(93, 111, 21);
    m.ground(119, 130, 21);
    m.ground(136, 163, 21);
    m.set(2, 20, .spawn);
    m.wisps(6, 4, 19, 2);
    m.row(12, 15, 19, .wind_right);
    m.wisps(16, 7, 16, 1);
    m.set(23, 20, .checkpoint);
    m.set(26, 20, .walker);
    m.platform(28, 32, 17);
    m.set(30, 16, .wisp);
    m.set(36, 18, .moving_v);
    m.row(36, 38, 21, .oneway);
    m.row(37, 38, 20, .oneway);
    m.row(39, 40, 19, .oneway);
    m.wisps(35, 8, 14, 1);
    m.set(45, 20, .spring);
    m.platform(44, 50, 16);
    m.wisps(45, 5, 14, 1);
    m.row(48, 51, 19, .wind_right);
    m.wisps(51, 9, 17, 1);
    m.set(58, 20, .checkpoint);
    m.set(64, 20, .sentry);
    m.set(74, 18, .moving_h);
    m.row(74, 76, 21, .oneway);
    m.set(79, 20, .checkpoint);
    m.platform(82, 87, 18);
    m.set(84, 17, .shard);
    m.set(86, 20, .walker);
    m.row(88, 95, 18, .wind_right);
    m.row(89, 91, 21, .oneway);
    m.row(92, 93, 19, .oneway);
    m.wisps(88, 9, 15, 1);
    m.set(99, 20, .checkpoint);
    m.set(101, 20, .spike);
    m.set(102, 20, .spike);
    m.set(107, 20, .floater);
    m.platform(105, 111, 17);
    m.set(108, 16, .wisp);
    m.set(112, 18, .moving_h);
    m.row(112, 114, 21, .oneway);
    m.row(115, 116, 20, .oneway);
    m.row(115, 116, 21, .oneway);
    m.wisps(111, 9, 14, 1);
    m.set(122, 20, .checkpoint);
    m.set(123, 20, .walker);
    m.set(127, 20, .spring);
    m.row(124, 130, 16, .oneway);
    m.set(127, 15, .shard);
    m.row(131, 135, 18, .wind_left);
    m.row(131, 133, 21, .oneway);
    m.row(133, 134, 20, .oneway);
    m.wisps(131, 8, 16, 1);
    m.set(142, 20, .checkpoint);
    m.set(154, 20, .walker);
    m.set(160, 20, .exit);
}

fn underlight(m: *Map) void {
    m.length = 168;
    m.name = "III - THE UNDERLIGHT";
    m.subtitle = "The roots remember every fallen star";
    m.theme = base_themes[2];
    m.ground(0, 24, 21);
    m.row(25, 26, 21, .oneway);
    m.ground(28, 47, 21);
    m.ground(50, 67, 21);
    m.ground(72, 92, 21);
    m.ground(96, 117, 21);
    m.ground(123, 139, 21);
    m.ground(145, 167, 21);
    m.fill(0, 167, 0, 0, .brick);
    m.set(2, 20, .spawn);
    m.platform(9, 14, 18);
    m.wisps(10, 4, 16, 1);
    m.set(18, 20, .walker);
    m.set(21, 20, .spike);
    m.set(22, 20, .spike);
    m.wisps(24, 6, 17, 1);
    m.platform(31, 35, 18);
    m.set(33, 20, .floater);
    m.set(39, 20, .spike);
    m.set(40, 20, .spike);
    m.set(44, 20, .spring);
    m.row(42, 47, 15, .oneway);
    m.set(44, 14, .shard);
    m.row(34, 38, 13, .oneway);
    m.set(34, 12, .cracked);
    m.set(38, 12, .cracked);
    m.wisps(35, 3, 11, 1);
    m.wisps(47, 7, 16, 1);
    m.set(55, 20, .checkpoint);
    m.set(59, 20, .walker);
    m.platform(59, 65, 18);
    m.set(62, 17, .wisp);
    m.set(68, 18, .moving_v);
    m.wisps(67, 6, 15, 1);
    m.set(77, 20, .walker);
    m.set(81, 20, .spike);
    m.set(82, 20, .spike);
    m.set(88, 20, .floater);
    m.platform(85, 91, 16);
    m.wisps(86, 5, 14, 1);
    m.set(93, 18, .moving_h);
    m.row(93, 94, 21, .oneway);
    m.wisps(92, 7, 16, 1);
    m.set(101, 20, .checkpoint);
    m.row(109, 115, 18, .oneway);
    m.set(112, 17, .shard);
    m.wisps(117, 7, 15, 1);
    m.row(118, 120, 21, .oneway);
    m.set(127, 20, .spring);
    m.platform(124, 132, 16);
    m.set(131, 20, .floater);
    m.set(136, 20, .checkpoint);
    m.wisps(139, 7, 16, 1);
    m.set(158, 20, .checkpoint);
    m.set(164, 20, .exit);
}

fn spire(m: *Map) void {
    m.length = 160;
    m.name = "IV - THE AURORA SPIRE";
    m.subtitle = "Carry the dawn beyond the weather";
    m.theme = base_themes[3];
    m.ground(0, 18, 21);
    m.ground(23, 38, 21);
    m.ground(45, 61, 21);
    m.ground(68, 82, 21);
    m.ground(87, 106, 21);
    m.ground(113, 127, 21);
    m.ground(134, 159, 21);
    m.set(2, 20, .spawn);
    m.wisps(6, 5, 19, 2);
    m.set(14, 20, .spring);
    m.platform(12, 18, 16);
    m.wisps(18, 7, 14, 1);
    m.row(21, 22, 20, .oneway);
    m.set(25, 20, .checkpoint);
    m.set(29, 20, .walker);
    m.set(33, 20, .spike);
    m.set(34, 20, .spike);
    m.platform(29, 36, 18);
    m.set(32, 16, .shard);
    m.set(39, 18, .moving_h);
    m.row(41, 44, 21, .oneway);
    m.wisps(38, 8, 16, 1);
    m.set(49, 20, .checkpoint);
    m.set(53, 20, .floater);
    m.platform(51, 58, 16);
    m.wisps(52, 6, 14, 1);
    m.set(62, 18, .moving_v);
    m.row(62, 64, 21, .oneway);
    m.wisps(61, 8, 13, 1);
    m.set(73, 20, .walker);
    m.set(75, 20, .checkpoint);
    m.set(77, 20, .spring);
    m.row(74, 81, 15, .oneway);
    m.set(77, 14, .shard);
    m.row(79, 88, 18, .wind_right);
    m.row(85, 87, 18, .oneway);
    m.wisps(82, 8, 16, 1);
    m.set(94, 20, .spike);
    m.set(95, 20, .spike);
    m.set(99, 20, .sentry);
    m.platform(98, 105, 17);
    m.set(101, 16, .wisp);
    m.set(107, 18, .moving_h);
    m.row(107, 109, 21, .oneway);
    m.wisps(106, 8, 14, 1);
    m.set(117, 20, .checkpoint);
    m.set(128, 18, .moving_v);
    m.row(128, 130, 21, .oneway);
    m.platform(128, 134, 15);
    m.wisps(128, 7, 13, 1);
    m.set(135, 20, .checkpoint);
    m.set(149, 20, .spring);
    m.row(147, 155, 16, .oneway);
    m.set(151, 15, .shard);
    m.set(156, 20, .exit);
}
