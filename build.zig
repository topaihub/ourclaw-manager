const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const framework_mod = b.addModule("framework", .{
        .root_source_file = .{ .cwd_relative = "../framework/src/root.zig" },
        .target = target,
        .optimize = optimize,
    });

    const lib_mod = b.addModule("ourclaw_manager", .{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
        .optimize = optimize,
    });
    lib_mod.addImport("framework", framework_mod);

    const exe = b.addExecutable(.{
        .name = "ourclaw-manager",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });
    exe.root_module.addImport("ourclaw_manager", lib_mod);

    b.installArtifact(exe);

    const run_cmd = b.addRunArtifact(exe);
    run_cmd.step.dependOn(b.getInstallStep());
    if (b.args) |args| {
        run_cmd.addArgs(args);
    }

    const run_step = b.step("run", "Run the ourclaw-manager executable");
    run_step.dependOn(&run_cmd.step);

    const root_tests = b.addTest(.{
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/root.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });
    root_tests.root_module.addImport("framework", framework_mod);

    const run_root_tests = b.addRunArtifact(root_tests);

    const test_step = b.step("test", "Run ourclaw-manager unit tests");
    test_step.dependOn(&run_root_tests.step);
}
