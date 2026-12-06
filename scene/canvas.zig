//! scene/canvas.zig
//! IRIS Canvas
//! Defines the Surface IRIS render/paints too. IRIS currently save the Canvas to an bmp,ppm image file and will support more image format later on.

const std = @import("std");

const utils = @import("IRIS_UTILS");

const Color = utils.color.Color;
const bmp = utils.bmp;
const Log = utils.log.LOG;

/// IRIS Canvas.
/// A Surface the scene is rendered too.
pub const Canvas = struct {
    framebuffer: []u8,
    width: usize,
    height: usize,
    allocator: std.mem.Allocator,
    log: Log,
    pub const stride = 4; //RGBA8.

    pub fn init(alloc: std.mem.Allocator, width: usize, height: usize, log: Log) !Canvas {
        const fb = try alloc.alloc(u8, width * height * stride);
        @memset(fb, 0);
        return .{
            .framebuffer = fb,
            .width = width,
            .height = height,
            .allocator = alloc,
            .log = log,
        };
    }

    pub fn deinit(self: *Canvas) void {
        self.log.norm("Cleaning up IRIS SCENE", .{});
        .self.allocator.free(self.framebuffer);
    }

    /// Gives you pointer to the framebuffer
    pub fn getFrameBuffer(self: *Canvas) []u8 {
        return self.framebuffer;
    }

    /// Set a framebuffer pixel
    pub fn setPixel(self: *Canvas, x: usize, y: usize, color: Color) void {
        if (x >= self.width or y >= self.height) return;
        const i = (self.width * y + x) * stride;
        self.framebuffer[i] = color.r;
        self.framebuffer[i + 1] = color.g;
        self.framebuffer[i + 2] = color.b;
        self.framebuffer[i + 3] = color.a;
    }

    /// Save the current Canvas frame to an image
    pub fn saveFrame(self: *Canvas, name: []const u8) !void {
        const bmpCan = try bmp.BmpCanvas.init(self.allocator, name, self.width, self.height);

        defer bmpCan.deinit(self.allocator);

        @memcpy(bmpCan.getBuffer(), self.getFrameBuffer());

        var threaded_io = std.Io.Threaded.init(self.allocator, .{});
        defer threaded_io.deinit();

        try bmp.saveBmp(threaded_io.io(), bmpCan);

        self.log.info("Saving rendered frame to {s}", .{name});
    }
};

test "canvas" {}
