//! utils/math.zig
//! IRIS MATH.
//! IRIS Render math API. Defines the core vector and scalar math primitives used across IRIS.
const std = @import("std");

pub const Vec2 = struct {
    x: f32,
    y: f32,

    pub fn init(x: f32, y: f32) Vec2 {
        return .{ .x = x, .y = y };
    }

    pub fn zero() Vec2 {
        return .{ .x = 0.0, .y = 0.0 };
    }

    pub fn add(a: Vec2, b: Vec2) Vec2 {
        return .{ .x = a.x + b.x, .y = a.y + b.y };
    }

    pub fn sub(a: Vec2, b: Vec2) Vec2 {
        return .{ .x = a.x - b.x, .y = a.y - b.y };
    }

    pub fn mul(a: Vec2, b: Vec2) Vec2 {
        return .{ .x = a.x * b.x, .y = a.y * b.y };
    }

    pub fn scale(self: Vec2, s: f32) Vec2 {
        return .{ .x = self.x * s, .y = self.y * s };
    }

    pub fn dot(a: Vec2, b: Vec2) f32 {
        return a.x * b.x + a.y * b.y;
    }

    pub fn lengthSquared(self: Vec2) f32 {
        return self.x * self.x + self.y * self.y;
    }

    pub fn length(self: Vec2) f32 {
        return @sqrt(self.lengthSquared());
    }

    pub fn normalize(self: Vec2) Vec2 {
        const len = self.length();
        if (len == 0.0) return Vec2.zero();
        return self.scale(1.0 / len);
    }
};

pub const Vec3 = struct {
    x: f32,
    y: f32,
    z: f32,

    pub fn init(x: f32, y: f32, z: f32) Vec3 {
        return .{ .x = x, .y = y, .z = z };
    }

    pub fn zero() Vec3 {
        return .{ .x = 0.0, .y = 0.0, .z = 0.0 };
    }

    pub fn one() Vec3 {
        return .{ .x = 1.0, .y = 1.0, .z = 1.0 };
    }

    pub fn add(a: Vec3, b: Vec3) Vec3 {
        return .{ .x = a.x + b.x, .y = a.y + b.y, .z = a.z + b.z };
    }

    pub fn sub(a: Vec3, b: Vec3) Vec3 {
        return .{ .x = a.x - b.x, .y = a.y - b.y, .z = a.z - b.z };
    }

    pub fn mul(a: Vec3, b: Vec3) Vec3 {
        return .{ .x = a.x * b.x, .y = a.y * b.y, .z = a.z * b.z };
    }

    pub fn scale(self: Vec3, s: f32) Vec3 {
        return .{ .x = self.x * s, .y = self.y * s, .z = self.z * s };
    }

    pub fn negate(self: Vec3) Vec3 {
        return .{ .x = -self.x, .y = -self.y, .z = -self.z };
    }

    pub fn dot(a: Vec3, b: Vec3) f32 {
        return a.x * b.x + a.y * b.y + a.z * b.z;
    }

    pub fn cross(a: Vec3, b: Vec3) Vec3 {
        return .{
            .x = a.y * b.z - a.z * b.y,
            .y = a.z * b.x - a.x * b.z,
            .z = a.x * b.y - a.y * b.x,
        };
    }

    pub fn lengthSquared(self: Vec3) f32 {
        return self.x * self.x + self.y * self.y + self.z * self.z;
    }

    pub fn length(self: Vec3) f32 {
        return @sqrt(self.lengthSquared());
    }

    pub fn normalize(self: Vec3) Vec3 {
        const len = self.length();
        if (len == 0.0) return Vec3.zero();
        return self.scale(1.0 / len);
    }

    /// Specular reflection vector (incident `v` pointing toward surface, unit normal `n`)
    pub fn reflect(v: Vec3, n: Vec3) Vec3 {
        return v.sub(n.scale(2.0 * Vec3.dot(v, n)));
    }

    /// Snell's law refraction (`uv` and `n` must be unit vectors; `etai_over_etat` = n1 / n2)
    pub fn refract(uv: Vec3, n: Vec3, etai_over_etat: f32) Vec3 {
        const cos_theta = @min(Vec3.dot(uv.negate(), n), 1.0);
        const r_out_perp = uv.add(n.scale(cos_theta)).scale(etai_over_etat);
        const r_out_parallel = n.scale(-@sqrt(@abs(1.0 - r_out_perp.lengthSquared())));
        return r_out_perp.add(r_out_parallel);
    }

    pub fn nearZero(self: Vec3) bool {
        const eps: f32 = 1e-8;
        return (@abs(self.x) < eps) and (@abs(self.y) < eps) and (@abs(self.z) < eps);
    }
};

/// Converts a normalized linear/sRGB channel [0.0, 1.0] into an 8-bit integer.
/// Clamps out-of-bounds HDR values to avoid Zig runtime safety panics on @intFromFloat.
pub fn toU8(f: f32) u8 {
    if (std.math.isNan(f)) return 0;
    const clamped = clamp(f, 0.0, 1.0);
    return @intFromFloat(@round(clamped * 255.0));
}

/// Converts an 8-bit color channel [0, 255] into a normalized float [0.0, 1.0].
pub fn toFloat(byte: u8) f32 {
    return @as(f32, @floatFromInt(byte)) / 255.0;
}

/// Restricts `val` between `min_val` and `max_val` (works for floats, ints, etc.).
pub fn clamp(val: anytype, min_val: anytype, max_val: anytype) @TypeOf(val) {
    return @max(min_val, @min(max_val, val));
}

/// Linearly interpolates between `a` and `b` by factor `t` (supports scalars, Vec2, and Vec3).
pub fn lerp(a: anytype, b: anytype, t: f32) @TypeOf(a) {
    const T = @TypeOf(a);
    if (T == Vec2) {
        return .{
            .x = a.x + (b.x - a.x) * t,
            .y = a.y + (b.y - a.y) * t,
        };
    } else if (T == Vec3) {
        return .{
            .x = a.x + (b.x - a.x) * t,
            .y = a.y + (b.y - a.y) * t,
            .z = a.z + (b.z - a.z) * t,
        };
    } else {
        return a + (b - a) * t;
    }
}

/// Alias for `lerp` matching GLSL / MaterialX / OSL shader terminology.
pub fn mix(a: anytype, b: anytype, t: f32) @TypeOf(a) {
    return lerp(a, b, t);
}

// Unit Tests (`zig test utils/math.zig`)

test "Vec3 cross, dot, and normalize" {
    const x = Vec3.init(1.0, 0.0, 0.0);
    const y = Vec3.init(0.0, 1.0, 0.0);
    const z = Vec3.cross(x, y);

    try std.testing.expectApproxEqAbs(@as(f32, 0.0), Vec3.dot(x, y), 1e-6);
    try std.testing.expectApproxEqAbs(@as(f32, 1.0), z.z, 1e-6);

    const v = Vec3.init(3.0, 4.0, 0.0).normalize();
    try std.testing.expectApproxEqAbs(@as(f32, 1.0), v.length(), 1e-6);
}

test "Color conversion and interpolation" {
    try std.testing.expectEqual(@as(u8, 255), toU8(1.5)); // HDR clamp safety
    try std.testing.expectEqual(@as(u8, 0), toU8(-0.2));
    try std.testing.expectApproxEqAbs(@as(f32, 1.0), toFloat(255), 1e-6);

    const c1 = Vec3.init(0.0, 0.0, 0.0);
    const c2 = Vec3.init(1.0, 0.5, 0.25);
    const mid = mix(c1, c2, 0.5);
    try std.testing.expectApproxEqAbs(@as(f32, 0.5), mid.x, 1e-6);
    try std.testing.expectApproxEqAbs(@as(f32, 0.25), mid.y, 1e-6);
}
