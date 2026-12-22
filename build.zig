const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    // IRIS MODULE/SUBSYSTEM

    // 1. UTILS (No dependencies)
    const iris_utils_mod = b.createModule(.{
        .root_source_file = b.path("utils/utils.zig"),
        .target = target,
        .optimize = optimize,
    });

    // 2. TRANSPORT (Depends on UTILS)
    const iris_transport_mod = b.createModule(.{
        .root_source_file = b.path("transport/transport.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "IRIS_UTILS", .module = iris_utils_mod },
        },
    });

    // 3. DESC (Depends on UTILS + TRANSPORT)
    const iris_desc_mod = b.createModule(.{
        .root_source_file = b.path("descriptors/descriptors.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "IRIS_UTILS", .module = iris_utils_mod },
            .{ .name = "IRIS_TRANSPORT", .module = iris_transport_mod },
        },
    });

    // 4. ACCEL (Depends on UTILS + DESC)
    const iris_accel_mod = b.createModule(.{
        .root_source_file = b.path("accelerator/accelerator.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "IRIS_UTILS", .module = iris_utils_mod },
            .{ .name = "IRIS_DESC", .module = iris_desc_mod },
        },
    });

    // 5. SCENE (Depends on UTILS + TRANSPORT + DESC + ACCEL)
    const iris_scene_mod = b.createModule(.{
        .root_source_file = b.path("scene/scene.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "IRIS_UTILS", .module = iris_utils_mod },
            .{ .name = "IRIS_TRANSPORT", .module = iris_transport_mod },
            .{ .name = "IRIS_DESC", .module = iris_desc_mod },
            .{ .name = "IRIS_ACCEL", .module = iris_accel_mod },
        },
    });

    // 6. IRIS (Top-Level)
    const iris_mod = b.createModule(.{
        .root_source_file = b.path("core/iris.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "IRIS_UTILS", .module = iris_utils_mod },
            .{ .name = "IRIS_TRANSPORT", .module = iris_transport_mod },
            .{ .name = "IRIS_DESC", .module = iris_desc_mod },
            .{ .name = "IRIS_ACCEL", .module = iris_accel_mod },
            .{ .name = "IRIS_SCENE", .module = iris_scene_mod },
        },
    });

    // COMPILER OPTIONS
    const addExec = b.option(bool, "addExe", "Build a IRIS executable") orelse true;

    const runExe = b.option(bool, "runExe", "Run the IRIS executable") orelse false;

    const addDLib = b.option(bool, "addDLib", "Build an IRIS shared dynamic lib") orelse false;

    const addMod = b.option(bool, "addMod", "Build an IRIS module and attach a static lib") orelse false;

    const addTest = b.option(bool, "addTest", "Add and executes testing for IRIS SUSTEM") orelse false;

    if (addExec) {
        // Iris Executable
        const iris_exe = b.addExecutable(.{
            .name = "IRIS",
            .use_llvm = true,
            .root_module = b.createModule(.{
                .root_source_file = b.path("core/root.zig"),
                .imports = &.{
                    .{ .name = "IRIS", .module = iris_mod },
                },
                .target = target,
                .optimize = optimize,
            }),
        });
        const inst_exe = b.addInstallArtifact(iris_exe, .{});

        b.getInstallStep().dependOn(&inst_exe.step);

        if (runExe) {
            const run_cmd = b.addRunArtifact(iris_exe);
            b.getInstallStep().dependOn(&run_cmd.step);
        }
    }

    if (addMod) {
        const iris_lib = b.addLibrary(.{ .name = "IRIS", .linkage = .static, .root_module = iris_mod });
        b.installArtifact(iris_lib);
    }

    if (addDLib) {
        const iris_dlib = b.addLibrary(.{ .name = "IRIS", .root_module = iris_mod, .linkage = .dynamic });

        b.installArtifact(iris_dlib);
    }

    if (addTest) {
        const iris_test = b.addTest(.{
            .name = "iris_test",
            .root_module = b.createModule(.{
                .root_source_file = b.path("core/iris.zig"),
            }),
        });

        b.installArtifact(iris_test);
    }
}
