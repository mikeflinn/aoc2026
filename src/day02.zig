const std = @import("std");
const util = @import("util");

const Tracker = struct {
    const Self = @This();
    const waypoints: [6]u8 = .{
        'r',
        'o',
        'y',
        'g',
        'b',
        'v',
    };

    ptr: usize = 0,
    dist: u64 = 0,

    fn step(self: *Self) void {
        self.dist += 1;
        if (self.ptr < waypoints.len - 1) self.ptr += 1 else self.ptr = 0;
    }

    fn advanceTo(self: *Self, target: u8) void {
        self.step();
        while (waypoints[self.ptr] != target) {
            self.step();
        }
    }
};

fn colorIndex(c: u8) !usize {
    return std.mem.indexOfScalar(u8, &Tracker.waypoints, c) orelse error.InvalidInput;
}

pub fn part1(allocator: std.mem.Allocator, input: []const u8) !u64 {
    _ = allocator;
    const trimmed = std.mem.trim(u8, input, &std.ascii.whitespace);
    var tracker: Tracker = .{};

    for (trimmed) |instruction| {
        _ = try colorIndex(instruction);
        tracker.advanceTo(instruction);
    }

    return tracker.dist;
}

pub fn part2(allocator: std.mem.Allocator, input: []const u8) !u64 {
    _ = allocator;
    const trimmed = std.mem.trim(u8, input, &std.ascii.whitespace);
    var tracker: Tracker = .{};

    var counts: [Tracker.waypoints.len]u64 = @splat(0);
    for (trimmed) |c| counts[try colorIndex(c)] += 1;

    const greedy_order = "rvbgyo";
    for (greedy_order) |target| {
        for (0..counts[try colorIndex(target)]) |_| tracker.advanceTo(target);
    }

    return tracker.dist;
}

const example =
    \\obbvb
;

const example_2 = "rybryb";

test "part1" {
    try std.testing.expectEqual(@as(u64, 16), try part1(std.testing.allocator, example));
}

test "part2" {
    try std.testing.expectEqual(@as(u64, 32), try part2(std.testing.allocator, example_2));
}
