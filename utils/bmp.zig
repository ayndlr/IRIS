//! utils/bmp.zig
//! BMP Module for visual debugging for the HyperPlane 2D Drawing Lib
const std = @import("std");

pub const BmpCanvas = struct {
    name: []const u8,
    width: usize,
    height: usize,
    buffer: []u8, // Stored as RGBA (4 bytes per pixel)

    pub const stride: usize = 4;

    pub fn init(allocator: std.mem.Allocator, name: []const u8, width: usize, height: usize) !BmpCanvas {
        const size = width * height * stride;
        const buffer = try allocator.alloc(u8, size);
        @memset(buffer, 0);

        return .{
            .name = name,
            .width = width,
            .height = height,
            .buffer = buffer,
        };
    }

    pub fn deinit(self: BmpCanvas, allocator: std.mem.Allocator) void {
        allocator.free(self.buffer);
    }

    pub fn getBuffer(self: BmpCanvas) []u8 {
        return self.buffer;
    }
};

/// Saves an RGBA buffer as a standard 24-bit BMP file (alpha is discarded).
pub fn saveBmp(io: std.Io, canvas: BmpCanvas) !void {
    const dir = std.Io.Dir.cwd();
    const file = try dir.createFile(io, canvas.name, .{});
    defer file.close(io);

    // On disk: 24-bit RGB, rows padded to 4-byte multiples.
    const out_row_bytes = canvas.width * 3;
    const padding = (4 - (out_row_bytes % 4)) % 4;
    const padded_row_size = out_row_bytes + padding;
    const pixel_data_size: u32 = @intCast(padded_row_size * canvas.height);
    const file_size: u32 = 54 + pixel_data_size;

    // In memory: 32-bit RGBA.
    const buf_row_bytes = canvas.width * BmpCanvas.stride;

    // 1. Build the 54-byte BMP header
    var header: [54]u8 = @splat(0);
    header[0] = 'B';
    header[1] = 'M';
    std.mem.writeInt(u32, header[2..6], file_size, .little);
    std.mem.writeInt(u32, header[10..14], 54, .little); // Pixel data offset

    // DIB Header (BITMAPINFOHEADER - 40 bytes)
    std.mem.writeInt(u32, header[14..18], 40, .little);
    std.mem.writeInt(i32, header[18..22], @intCast(canvas.width), .little);
    // Negative height tells viewers the image is top-to-bottom (row 0 = top)
    std.mem.writeInt(i32, header[22..26], -@as(i32, @intCast(canvas.height)), .little);
    std.mem.writeInt(u16, header[26..28], 1, .little); // Color planes
    std.mem.writeInt(u16, header[28..30], 24, .little); // 24 bits per pixel (RGB)
    std.mem.writeInt(u32, header[34..38], pixel_data_size, .little);

    try file.writeStreamingAll(io, &header);

    // 2. Write pixel rows (RGBA -> BGR, drop alpha, add row padding)
    const pad_bytes: [3]u8 = @splat(0);
    for (0..canvas.height) |y| {
        const row_start = y * buf_row_bytes;
        for (0..canvas.width) |x| {
            const idx = row_start + (x * BmpCanvas.stride);
            const bgr = [_]u8{
                canvas.buffer[idx + 2], // B
                canvas.buffer[idx + 1], // G
                canvas.buffer[idx + 0], // R
            };
            try file.writeStreamingAll(io, &bgr);
        }
        if (padding > 0) {
            try file.writeStreamingAll(io, pad_bytes[0..padding]);
        }
    }
}

test "save bmp image" {
    const allocator = std.testing.allocator;
    const width = 400;
    const height = 300;

    const canvas = try BmpCanvas.init(allocator, "test_output.bmp", width, height);
    defer canvas.deinit(allocator);

    const buffer = canvas.getBuffer();

    // Draw a simple color gradient
    for (0..height) |y| {
        for (0..width) |x| {
            const idx = (y * width + x) * BmpCanvas.stride;
            buffer[idx + 0] = @intCast((x * 255) / width); // R
            buffer[idx + 1] = @intCast((y * 255) / height); // G
            buffer[idx + 2] = 128; // B
            buffer[idx + 3] = 255; // A
        }
    }

    try saveBmp(std.testing.io, canvas);
}
