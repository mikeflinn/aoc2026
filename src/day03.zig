const std = @import("std");
const util = @import("util");

const Grid = struct {
    const Self = @This();

    data: std.ArrayList(std.ArrayList(bool)),
    allocator: std.mem.Allocator,

    fn init(allocator: std.mem.Allocator) Self {
        return Self{
            .data = .empty,
            .allocator = allocator,
        };
    }

    fn deinit(self: *Self) void {
        for (self.data.items) |*row| {
            row.deinit(self.allocator);
        }
        self.data.deinit(self.allocator);
    }

    fn appendRow(self: *Self, row: std.ArrayList(bool)) !void {
        try self.data.append(self.allocator, row);
    }

    fn height(self: *const Self) usize {
        return self.data.items.len;
    }

    fn width(self: *const Self) usize {
        if (self.data.items.len < 1) return 0;
        return self.data.items[0].items.len;
    }

    fn countGridAlignedSquaresAt(self: *const Self, row: usize, col: usize) u64 {
        var count: u64 = 0;

        for (col + 1..self.width()) |rhs| {
            if (!self.data.items[row].items[rhs]) continue;
            const delta = rhs - col;
            if (row + delta >= self.height()) continue;
            if (self.data.items[row + delta].items[col] and self.data.items[row + delta].items[rhs]) count += 1;
        }

        return count;
    }

    fn countGridAlignedSquares(self: *const Self) u64 {
        var count: u64 = 0;

        for (self.data.items, 0..) |row, row_idx| {
            for (row.items, 0..) |elem, col_idx| {
                if (elem) count += self.countGridAlignedSquaresAt(row_idx, col_idx);
            }
        }

        return count;
    }

    fn countSquaresAt(self: *const Self, row: usize, col: usize) u64 {
        var count: u64 = 0;
        for (row..self.height()) |top_right_row| {
            for (col + 1..self.width()) |top_right_col| {
                if (!self.data.items[top_right_row].items[top_right_col]) continue;
                const row_manhattan = top_right_row - row;
                const col_manhattan = top_right_col - col;

                const lower_left_row = row + col_manhattan;
                const lower_right_row = top_right_row + col_manhattan;
                if (lower_right_row >= self.height()) continue;

                if (row_manhattan > col) continue;
                const lower_left_col = col - row_manhattan;
                const lower_right_col = top_right_col - row_manhattan;

                if (!self.data.items[lower_left_row].items[lower_left_col]) continue;
                if (!self.data.items[lower_right_row].items[lower_right_col]) continue;

                count += 1;
            }
        }

        return count;
    }

    fn countSquares(self: *const Self) u64 {
        var count: u64 = 0;

        for (self.data.items, 0..) |row, row_idx| {
            for (row.items, 0..) |elem, col_idx| {
                if (elem) count += self.countSquaresAt(row_idx, col_idx);
            }
        }

        return count;
    }
};

fn constructGrid(allocator: std.mem.Allocator, input: []const u8) !Grid {
    const trimmed = std.mem.trim(u8, input, &std.ascii.whitespace);
    var grid: Grid = .init(allocator);
    errdefer grid.deinit();

    var lines_iter = util.lines(trimmed);
    while (lines_iter.next()) |line| {
        var row: std.ArrayList(bool) = .empty;
        errdefer row.deinit(allocator);

        for (line) |ch| try row.append(allocator, ch == '#');

        try grid.appendRow(row);
    }

    return grid;
}

pub fn part1(allocator: std.mem.Allocator, input: []const u8) !u64 {
    var grid = try constructGrid(allocator, input);
    defer grid.deinit();

    return grid.countGridAlignedSquares();
}

pub fn part2(allocator: std.mem.Allocator, input: []const u8) !u64 {
    var grid = try constructGrid(allocator, input);
    defer grid.deinit();

    return grid.countSquares();
}

const example =
    \\#.#.#
    \\.....
    \\#.#.#
    \\.....
    \\#.#.#
;

test "part1" {
    try std.testing.expectEqual(@as(u64, 5), try part1(std.testing.allocator, example));
}

test "part2" {
    try std.testing.expectEqual(@as(u64, 6), try part2(std.testing.allocator, example));
}
