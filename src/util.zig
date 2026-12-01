//! Helpers shared across days. Import with `const util = @import("util");`.
const std = @import("std");

/// Iterate over non-empty lines, tolerating `\r\n` line endings.
pub fn lines(input: []const u8) std.mem.TokenIterator(u8, .any) {
    return std.mem.tokenizeAny(u8, input, "\r\n");
}

/// Parse every integer (including negatives) found in `s`, ignoring other text.
pub fn ints(comptime T: type, allocator: std.mem.Allocator, s: []const u8) ![]T {
    var list: std.ArrayList(T) = .empty;
    errdefer list.deinit(allocator);
    var i: usize = 0;
    while (i < s.len) {
        const neg = s[i] == '-' and i + 1 < s.len and std.ascii.isDigit(s[i + 1]);
        if (std.ascii.isDigit(s[i]) or neg) {
            var j = i + 1;
            while (j < s.len and std.ascii.isDigit(s[j])) j += 1;
            try list.append(allocator, try std.fmt.parseInt(T, s[i..j], 10));
            i = j;
        } else i += 1;
    }
    return list.toOwnedSlice(allocator);
}

test "ints" {
    const got = try ints(i64, std.testing.allocator, "x=12, y=-3 -> 7");
    defer std.testing.allocator.free(got);
    try std.testing.expectEqualSlices(i64, &.{ 12, -3, 7 }, got);
}
