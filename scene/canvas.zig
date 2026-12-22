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
    log: *Log,
    pub const stride = 4; //RGBA8.

    /// Initialize Canvas
    pub fn init(alloc: std.mem.Allocator, width: usize, height: usize, log: *Log) !Canvas {
        log.norm("Setting up canvas tools", .{});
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

    /// Cleanup Canvas Components
    pub fn deinit(self: *Canvas) void {
        self.log.norm("Cleaning up canvas", .{});
        self.allocator.free(self.framebuffer);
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
    pub fn saveFrame(self: *Canvas, io: std.Io, name: []const u8) !void {
        try bmp.saveRgbaBuffer(io, name, self.width, self.height, self.framebuffer);

        const cwd = std.Io.Dir.cwd();
        var path_buf: [std.fs.max_path_bytes]u8 = undefined;
        const len = try cwd.realPathFile(io, ".", &path_buf);

        self.log.info("Saving rendered frame to {s}/{s}", .{ path_buf[0..len], name });
    }
};

test "canvas" {}
