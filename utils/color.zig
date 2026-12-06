//! utils/color.zig .
//! IRIS PBR COLOR.
//! These defined IRIS color system from simple flat color to real spectral rendering and color system

const math = @import("math.zig");

pub const Color = struct {
    r: u8,
    g: u8,
    b: u8,
    a: u8,

    /// Normalize rgba to rgb
    pub fn toRGB(self: *Color) *Color {
        self.* = Color{
            .r = self.r * (self.a / 255),
            .g = self.g * (self.a / 255),
            .b = self.b * (self.a / 255),
            .a = 255,
        };
        return self;
    }
};
