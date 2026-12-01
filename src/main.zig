const std = @import("std");
const day = @import("day");

const input = @embedFile("input");

pub fn main() !void {
    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena.deinit();
    const allocator = arena.allocator();

    report("Part 1", try day.part1(allocator, input));
    report("Part 2", try day.part2(allocator, input));
}

fn report(label: []const u8, answer: anytype) void {
    const T = @TypeOf(answer);
    if (T == []const u8 or T == []u8) {
        std.debug.print("{s}: {s}\n", .{ label, answer });
    } else {
        std.debug.print("{s}: {any}\n", .{ label, answer });
    }
}
