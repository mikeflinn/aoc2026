const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const day_opt = b.option(u8, "day", "Day to run/test (default: run latest day, test all days)");

    // Shared helpers, importable from any day as @import("util").
    const util = b.createModule(.{
        .root_source_file = b.path("src/util.zig"),
        .target = target,
        .optimize = optimize,
    });

    // Every day whose src/dayNN.zig exists. Zig caches the result of this
    // configure step, so re-run it whenever files are added to or removed from src/.
    b.dependOnDirectoryContents(b.path("src"));
    var days: [25]u8 = undefined;
    var n_days: usize = 0;
    for (1..26) |d| {
        const day: u8 = @intCast(d);
        b.root.root_dir.handle.access(b.graph.io, srcPath(b, day), .{}) catch continue;
        days[n_days] = day;
        n_days += 1;
    }

    const test_step = b.step("test", "Run tests for -Dday=N, or every day if omitted");
    test_step.dependOn(&b.addRunArtifact(b.addTest(.{ .root_module = util })).step);

    const test_days: []const u8 = if (day_opt) |d| &.{d} else days[0..n_days];
    for (test_days) |day| {
        const tests = b.addTest(.{
            .name = dayName(b, day),
            .root_module = dayModule(b, day, util, target, optimize),
        });
        test_step.dependOn(&b.addRunArtifact(tests).step);
    }

    const run_step = b.step("run", "Run -Dday=N, or the latest day if omitted");
    const run_day = day_opt orelse if (n_days > 0) days[n_days - 1] else return;
    const name = dayName(b, run_day);

    const main_mod = b.createModule(.{
        .root_source_file = b.path("src/main.zig"),
        .target = target,
        .optimize = optimize,
    });
    main_mod.addImport("day", dayModule(b, run_day, util, target, optimize));
    // The puzzle input is embedded at compile time: @embedFile("input").
    main_mod.addAnonymousImport("input", .{
        .root_source_file = b.path(b.fmt("inputs/{s}.txt", .{name})),
    });

    const exe = b.addExecutable(.{ .name = name, .root_module = main_mod });
    b.installArtifact(exe);

    const run_cmd = b.addRunArtifact(exe);
    run_cmd.step.dependOn(b.getInstallStep());
    run_cmd.addPassthruArgs();
    run_step.dependOn(&run_cmd.step);
}

fn dayName(b: *std.Build, day: u8) []const u8 {
    return b.fmt("day{d:0>2}", .{day});
}

fn srcPath(b: *std.Build, day: u8) []const u8 {
    return b.fmt("src/{s}.zig", .{dayName(b, day)});
}

/// The day's solution module, importable from main.zig as @import("day").
fn dayModule(
    b: *std.Build,
    day: u8,
    util: *std.Build.Module,
    target: std.Build.ResolvedTarget,
    optimize: std.builtin.OptimizeMode,
) *std.Build.Module {
    const mod = b.createModule(.{
        .root_source_file = b.path(srcPath(b, day)),
        .target = target,
        .optimize = optimize,
    });
    mod.addImport("util", util);
    return mod;
}
