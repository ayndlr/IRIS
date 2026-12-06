//! descriptors/material.zig
//! IRIS MATERIAL
//! Defines and contains IRIS Material system used to render photoreal images.
//! Exposes a simple friendly api to achieve physical phenomenal trivally through IRIS MATERIAL simulation

const utils = @import("IRIS_UTILS");
const math = utils.math;

const Vec3 = math.Vec3;
const Color = utils.color.Color;

pub const Material = struct {
    /// Material Color
    albedo: Color,
    /// Material Color under light
    color: Color,
    volume: []Vec3,
};
