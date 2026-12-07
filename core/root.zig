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
    var iris_pbr = try IRIS.init(init.io, alloc, "alpha scene");
    defer iris_pbr.deinit();

    const camera = Camera.init(.{
        .x = 0,
        .y = 0,
        .z = 0,
    }, .{
        .x = 0,
        .y = 1,
        .z = -1, // Looking forward and down
    }, .{
        .x = 0,
        .y = 1,
        .z = 0, // World up
    }, 30, 1024, 576);

    const canvas = try iris_pbr.setCanvas(1024, 576);

    // FIX: Split into two lines
    const iris_scene = iris_pbr.initScene()
        .setScene(&camera);

    _ = iris_scene;

    // Draw a massive red square
    for (0..200) |y| {
        for (0..200) |x| {
            canvas.setPixel(x, y, .{ .r = 255, .g = 0, .b = 0, .a = 255 });
        }
    }

    _ = try canvas.saveFrame(init.io, "test.bmp");
}
