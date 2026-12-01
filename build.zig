const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const day = b.option(u8, "day", "Day to build/run/test (1-25)") orelse 1;
    const day_name = b.fmt("day{d:0>2}", .{day});

    // Shared helpers, importable from any day as @import("util").
    const util = b.createModule(.{
        .root_source_file = b.path("src/util.zig"),
        .target = target,
        .optimize = optimize,
    });

    // The selected day's solution, importable as @import("day").
    const day_mod = b.createModule(.{
        .root_source_file = b.path(b.fmt("src/{s}.zig", .{day_name})),
        .target = target,
        .optimize = optimize,
    });
    day_mod.addImport("util", util);

    const main_mod = b.createModule(.{
        .root_source_file = b.path("src/main.zig"),
        .target = target,
        .optimize = optimize,
    });
    main_mod.addImport("day", day_mod);
    // The puzzle input is embedded at compile time: @embedFile("input").
    main_mod.addAnonymousImport("input", .{
        .root_source_file = b.path(b.fmt("inputs/{s}.txt", .{day_name})),
    });

    const exe = b.addExecutable(.{ .name = day_name, .root_module = main_mod });
    b.installArtifact(exe);

    const run_cmd = b.addRunArtifact(exe);
    run_cmd.step.dependOn(b.getInstallStep());
    run_cmd.addPassthruArgs();
    const run_step = b.step("run", "Run the selected day (-Dday=N)");
    run_step.dependOn(&run_cmd.step);

    const tests = b.addTest(.{ .root_module = day_mod });
    const util_tests = b.addTest(.{ .root_module = util });
    const test_step = b.step("test", "Run tests for the selected day (-Dday=N)");
    test_step.dependOn(&b.addRunArtifact(tests).step);
    test_step.dependOn(&b.addRunArtifact(util_tests).step);
}
