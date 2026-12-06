//! IRIS RENDER EXECUTABLE
//! Expose the IRIS RENDER through the cli check core/iris.zig for more info

const std = @import("std");
const iris = @import("IRIS");
const scene = iris.scene;
const utils = iris.utils;
const math = utils.math;

const IRIS = iris.IRIS;
const Camera = scene.ray.Camera;
const Color = utils.color.Color;

const Shape = struct {
    ptr: *anyopaque,
    vtable: *const VTable,

    pub const VTable = struct {
        area: *const fn (self: *anyopaque) []const u8,
    };

    pub fn area(self: *const Shape) []const u8 {
        return self.vtable.area(self.ptr);
    }
};

const Circle = struct {
    pub fn area(ctx: *anyopaque) []const u8 {
        const self: *Circle = @ptrCast(@alignCast(ctx));
        _ = self;
        return "Circle area";
    }

    pub fn interface(self: *Circle) Shape {
        return .{
            .ptr = self,
            .vtable = &VTable,
        };
    }

    const VTable = Shape.VTable{
        .area = area,
    };
};

pub fn main(init: std.process.Init) !void {
    var circle = Circle{};

    const shape = circle.interface();

    std.debug.print("{s}\n", .{shape.area()});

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

    _ = try canvas.saveFrame("test.bmp");
}
