//! descriptors/geometry.zig
//! IRIS GEOMETRY.
//! IRIS PRIMATIVE for representing object in a scene. `Triangle` enables solid rendering and `Particle` enables Liqiuid and Gas Rendering.

const utils = @import("IRIS_UTILS");
const math = utils.math;

const Vec3 = math.Vec3;

const VTable = struct {
    hit: *const fn (ctx: *anyopaque) f32,
};

pub const Shape = struct {
    ptr: *anyopaque,
    vtable: *const VTable,

    pub fn hit(self: *Shape) f32 {
        return self.vtable.hit(self.ptr);
    }
};

pub const Triangle = struct {
    v0: Vec3,
    v1: Vec3,
    v2: Vec3,

    pub fn hit(ctx: *anyopaque) f32 {
        const self: *Triangle = @ptrCast(@alignCast(ctx));
        _ = self;
        return 0;
    }

    const vtable = VTable{
        .hit = hit,
    };

    pub fn interface(self: *Triangle) Shape {
        return .{ .ptr = self.ptr, .vtable = &vtable };
    }
};

pub const Particle = struct {
    p: Vec3,
};

/// Particles. Diffrent from a single particle. Makes many particle have a bigger volume to act like Gas/Liquid
pub const Particles = struct {
    /// List of Particle
    ps: []Particle,
    /// Bounding box of all the Particles. Expensive. But allows optmization and a square/flat falloff compared to volumns
    bb: [4]Vec3,

    /// Takes and array all particles relative to the global bounding box and distribute them evenly or randomized. Useful for cloud, fog scene
    pub fn randomizeParticle() []Particle {}
};

/// Defines another solid rendering alternative to Triangle.
/// Also acts like a mini scene for sdf with render functions of sphere,box,rounded box, box etc and groups them in a list.
pub const SDF = struct {
    sdfs: []type,

    /// Renders all sdfs in the sdf list
    pub fn hit() bool {}
};
