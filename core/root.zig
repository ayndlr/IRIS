//! IRIS RENDER EXECUTABLE
//! Expose the IRIS RENDER through the cli check core/iris.zig for more info

const std = @import("std");
const iris = @import("IRIS");
const scene = iris.scene;
const utils = iris.utils;
const math = utils.math;
const transport = iris.transport;

const IRIS = iris.IRIS;
const Camera = transport.ray.Camera;
const Color = utils.color.Color;

pub fn main(init: std.process.Init) !void {
    const alloc = std.heap.page_allocator;
    var iris_pbr = try IRIS.init(init.io, alloc, "cornell_box");
    defer iris_pbr.deinit();

    const camera = Camera.init(
        .{ .x = 0, .y = 0, .z = 2.5 },
        .{ .x = 0, .y = 0, .z = 0 },
        .{ .x = 0, .y = 1, .z = 0 },
        60,
        1024,
        576,
    );

    const canvas = try iris_pbr.setCanvas(1024, 576);
    const iris_scene = iris_pbr.initScene().setScene(&camera);

    const geo = iris.desc.geometry;
    const T = geo.WatertightTriangle;

    // Box is [-1, 1]. All triangles live here, on main's stack,
    // so they outlive the Shape pointers stored in the scene.
    var tris: [10]T = .{
        // back wall (z = -1)
        .{ .v0 = .{ .x = -1, .y = -1, .z = -1 }, .v1 = .{ .x = 1, .y = -1, .z = -1 }, .v2 = .{ .x = 1, .y = 1, .z = -1 } },
        .{ .v0 = .{ .x = -1, .y = -1, .z = -1 }, .v1 = .{ .x = 1, .y = 1, .z = -1 }, .v2 = .{ .x = -1, .y = 1, .z = -1 } },

        // floor (y = -1)
        .{ .v0 = .{ .x = -1, .y = -1, .z = -1 }, .v1 = .{ .x = -1, .y = -1, .z = 1 }, .v2 = .{ .x = 1, .y = -1, .z = 1 } },
        .{ .v0 = .{ .x = -1, .y = -1, .z = -1 }, .v1 = .{ .x = 1, .y = -1, .z = 1 }, .v2 = .{ .x = 1, .y = -1, .z = -1 } },

        // ceiling (y = 1)
        .{ .v0 = .{ .x = -1, .y = 1, .z = -1 }, .v1 = .{ .x = 1, .y = 1, .z = 1 }, .v2 = .{ .x = -1, .y = 1, .z = 1 } },
        .{ .v0 = .{ .x = -1, .y = 1, .z = -1 }, .v1 = .{ .x = 1, .y = 1, .z = -1 }, .v2 = .{ .x = 1, .y = 1, .z = 1 } },

        // left wall (x = -1)
        .{ .v0 = .{ .x = -1, .y = -1, .z = -1 }, .v1 = .{ .x = -1, .y = 1, .z = -1 }, .v2 = .{ .x = -1, .y = 1, .z = 1 } },
        .{ .v0 = .{ .x = -1, .y = -1, .z = -1 }, .v1 = .{ .x = -1, .y = 1, .z = 1 }, .v2 = .{ .x = -1, .y = -1, .z = 1 } },

        // right wall (x = 1)
        .{ .v0 = .{ .x = 1, .y = -1, .z = -1 }, .v1 = .{ .x = 1, .y = 1, .z = 1 }, .v2 = .{ .x = 1, .y = 1, .z = -1 } },
        .{ .v0 = .{ .x = 1, .y = -1, .z = -1 }, .v1 = .{ .x = 1, .y = -1, .z = 1 }, .v2 = .{ .x = 1, .y = 1, .z = 1 } },
    };

    for (&tris) |*t| {
        iris_scene.addShape(t.interface());
    }

    iris_scene.render(canvas);

    _ = try canvas.saveFrame(init.io, "cornell.bmp");
}
