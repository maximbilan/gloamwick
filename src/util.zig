const std = @import("std");

pub const Buffer = struct {
    bytes: []u8,
    len: usize = 0,

    pub fn init(bytes: []u8) Buffer {
        return .{ .bytes = bytes };
    }

    pub fn slice(self: *const Buffer) []const u8 {
        return self.bytes[0..self.len];
    }

    pub fn write(self: *Buffer, text: []const u8) void {
        if (self.len + text.len > self.bytes.len) return;
        @memcpy(self.bytes[self.len..][0..text.len], text);
        self.len += text.len;
    }

    pub fn print(self: *Buffer, comptime fmt: []const u8, args: anytype) void {
        const text = std.fmt.bufPrint(self.bytes[self.len..], fmt, args) catch return;
        self.len += text.len;
    }
};

pub fn monotonicNs() i64 {
    var ts: std.posix.system.timespec = undefined;
    _ = std.posix.system.clock_gettime(std.posix.CLOCK.MONOTONIC, &ts);
    return @as(i64, ts.sec) * std.time.ns_per_s + ts.nsec;
}

pub fn sleepNs(ns: u64) void {
    var req = std.posix.system.timespec{
        .sec = @intCast(ns / std.time.ns_per_s),
        .nsec = @intCast(ns % std.time.ns_per_s),
    };
    _ = std.posix.system.nanosleep(&req, null);
}
