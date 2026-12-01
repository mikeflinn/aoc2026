const std = @import("std");
const util = @import("util");

pub fn part1(allocator: std.mem.Allocator, input: []const u8) !u64 {
    _ = allocator;
    var total: u64 = 0;
    var it = util.lines(input);
    while (it.next()) |line| {
        _ = line;
        total += 0;
    }
    return total;
}

pub fn part2(allocator: std.mem.Allocator, input: []const u8) !u64 {
    _ = allocator;
    _ = input;
    return 0;
}

const example =
    \\paste the example input here
;

test "part1" {
    try std.testing.expectEqual(@as(u64, 0), try part1(std.testing.allocator, example));
}

test "part2" {
    try std.testing.expectEqual(@as(u64, 0), try part2(std.testing.allocator, example));
}
