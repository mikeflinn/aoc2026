const std = @import("std");
const util = @import("util");

const Pair = struct { key: u32, count: u32 };
const Counter = std.AutoHashMap(u32, u32);
const N = 3;

pub fn part1(allocator: std.mem.Allocator, input: []const u8) !u32 {
    var counter = try count_ids(allocator, input);
    defer counter.deinit();

    const most_common = top_n_by(N, &counter, byCountDesc);

    var result: u32 = 1;
    for (0..3) |idx| {
        result *= most_common[idx].key;
    }

    return result;
}

pub fn part2(allocator: std.mem.Allocator, input: []const u8) !u32 {
    var counter = try count_ids(allocator, input);
    defer counter.deinit();

    const least_common = top_n_by(N, &counter, byCountAsc);

    var result: u32 = 1;
    for (0..3) |idx| {
        result *= least_common[idx].key;
    }

    return result;
}

fn top_n_by(
    comptime n: u32,
    counter: *const Counter,
    comptime comparator: fn (void, lhs: Pair, rhs: Pair) bool,
) [n]Pair {
    var top: [n]Pair = undefined;
    var len: usize = 0;
    var iter = counter.iterator();

    while (iter.next()) |entry| {
        const p: Pair = .{ .key = entry.key_ptr.*, .count = entry.value_ptr.* };
        if (len < n) {
            top[len] = p;
            len += 1;
        } else if (comparator({}, p, top[n - 1])) {
            top[n - 1] = p;
        } else continue;
        std.sort.insertion(Pair, top[0..len], {}, comparator);
    }

    return top;
}

fn count_ids(allocator: std.mem.Allocator, input: []const u8) !Counter {
    const ids = try util.ints(u32, allocator, input);
    defer allocator.free(ids);

    var counter: std.AutoHashMap(u32, u32) = .init(allocator);
    errdefer counter.deinit();

    for (ids) |id| {
        const entry = try counter.getOrPut(id);
        if (!entry.found_existing) entry.value_ptr.* = 0;
        entry.value_ptr.* += 1;
    }

    return counter;
}

fn byCountDesc(_: void, a: Pair, b: Pair) bool {
    if (a.count != b.count) return a.count > b.count;
    return a.key < b.key;
}

fn byCountAsc(_: void, a: Pair, b: Pair) bool {
    if (a.count != b.count) return a.count < b.count;
    return a.key > b.key;
}
const example =
    \\57
    \\57
    \\55
    \\57
    \\76
    \\78
    \\57
    \\45
    \\43
    \\78
    \\43
    \\76
    \\43
    \\78
    \\57
    \\45
    \\57
    \\76
    \\43
    \\43
    \\76
;

test "part1" {
    try std.testing.expectEqual(@as(u32, 186276), try part1(std.testing.allocator, example));
}

test "part2" {
    try std.testing.expectEqual(@as(u32, 193050), try part2(std.testing.allocator, example));
}
