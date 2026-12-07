//! descriptors/geometry.zig
//! IRIS GEOMETRY.
//! IRIS PRIMATIVE for representing object in a scene. `Triangle` enables solid rendering and `Particle` enables Liqiuid and Gas Rendering.

const utils = @import("IRIS_UTILS");
const math = utils.math;

const Vec3 = math.Vec3;
const Ray = @import("IRIS_TRANSPORT").ray.Ray;

pub const HitObject = struct {
    tmin: f32,
    tmax: f32,
    hit: bool,
    point: Vec3 = undefined,
    normal: Vec3 = undefined,
    material_idx: u32 = 0,
};

// The unified VTable for all shapes
const VTable = struct {
    hit: *const fn (ctx: *anyopaque, ray: Ray, tmin: f32, tmax: f32) ?HitObject,
};

pub const Shape = struct {
    ptr: *anyopaque,
    vtable: *const VTable,

    pub fn hit(self: *Shape, ray: Ray, tmin: f32, tmax: f32) ?HitObject {
        return self.vtable.hit(self.ptr, ray, tmin, tmax);
    }
};

// Moller-Trumbore intersection
pub const Triangle = struct {
    v0: Vec3,
    v1: Vec3,
    v2: Vec3,
    material_idx: u32 = 0,

    pub fn hitImpl(ctx: *anyopaque, ray: Ray, tmin: f32, tmax: f32) ?HitObject {
        const self: *Triangle = @ptrCast(@alignCast(ctx));

        const edge1 = self.v1.sub(self.v0);
        const edge2 = self.v2.sub(self.v0);
        const h = ray.direction.cross(edge2);
        const a = edge1.dot(h);

        // ray is parallel to triangle
        if (a > -0.00001 and a < 0.00001) return null;

        const f = 1.0 / a;
        const s = ray.origin.sub(self.v0);
        const u = f * s.dot(h);

        if (u < 0.0 or u > 1.0) return null;

        const q = s.cross(edge1);
        const v = f * ray.direction.dot(q);

        if (v < 0.0 or u + v > 1.0) return null;

        const t = f * edge2.dot(q);
        if (t < tmin or t > tmax) return null;

        const normal = edge1.cross(edge2).normalize();

        return HitObject{
            .tmin = t,
            .tmax = t,
            .hit = true,
            .point = ray.origin.add(ray.direction.scale(t)),
            .normal = normal,
            .material_idx = self.material_idx,
        };
    }

    const vtable = VTable{ .hit = hitImpl };
    pub fn interface(self: *Triangle) Shape {
        return .{
            .ptr = @ptrCast(self),
            .vtable = &vtable,
        };
    }
};

// Barycentric algebraic intersection
pub const BarycentricTriangle = struct {
    v0: Vec3,
    v1: Vec3,
    v2: Vec3,
    material_idx: u32 = 0,

    pub fn hitImpl(ctx: *anyopaque, ray: Ray, tmin: f32, tmax: f32) ?HitObject {
        const self: *BarycentricTriangle = @ptrCast(@alignCast(ctx));

        const e1 = self.v1.sub(self.v0);
        const e2 = self.v2.sub(self.v0);
        const p = ray.direction.cross(e2);
        const det = e1.dot(p);

        if (@abs(det) < 1e-8) return null;

        const inv_det = 1.0 / det;
        const tv = ray.origin.sub(self.v0);
        const u = tv.dot(p) * inv_det;
        if (u < 0.0 or u > 1.0) return null;

        const q = tv.cross(e1);
        const v = ray.direction.dot(q) * inv_det;
        if (v < 0.0 or u + v > 1.0) return null;

        const t = e2.dot(q) * inv_det;
        if (t < tmin or t > tmax) return null;

        const normal = e1.cross(e2).normalize();

        return HitObject{
            .tmin = t,
            .tmax = t,
            .hit = true,
            .point = ray.origin.add(ray.direction.scale(t)),
            .normal = normal,
            .material_idx = self.material_idx,
        };
    }

    const vtable = VTable{ .hit = hitImpl };
    pub fn interface(self: *BarycentricTriangle) Shape {
        return .{ .ptr = @ptrCast(self), .vtable = &vtable };
    }
};

// Watertight intersection with epsilon tolerance for robust edge handling
pub const WatertightTriangle = struct {
    v0: Vec3,
    v1: Vec3,
    v2: Vec3,
    material_idx: u32 = 0,

    pub fn hitImpl(ctx: *anyopaque, ray: Ray, tmin: f32, tmax: f32) ?HitObject {
        const self: *WatertightTriangle = @ptrCast(@alignCast(ctx));

        const e1 = self.v1.sub(self.v0);
        const e2 = self.v2.sub(self.v0);
        const pvec = ray.direction.cross(e2);
        const det = e1.dot(pvec);

        const EPSILON = 1e-6;

        if (@abs(det) < EPSILON) return null;

        const inv_det = 1.0 / det;
        const tvec = ray.origin.sub(self.v0);
        const u = tvec.dot(pvec) * inv_det;

        if (u < -EPSILON or u > 1.0 + EPSILON) return null;

        const qvec = tvec.cross(e1);
        const v = ray.direction.dot(qvec) * inv_det;

        if (v < -EPSILON or u + v > 1.0 + EPSILON) return null;

        const t = e2.dot(qvec) * inv_det;
        if (t < tmin or t > tmax) return null;

        const normal = e1.cross(e2).normalize();

        return HitObject{
            .tmin = t,
            .tmax = t,
            .hit = true,
            .point = ray.origin.add(ray.direction.scale(t)),
            .normal = normal,
            .material_idx = self.material_idx,
        };
    }

    const vtable = VTable{ .hit = hitImpl };
    pub fn interface(self: *WatertightTriangle) Shape {
        return .{ .ptr = @ptrCast(self), .vtable = &vtable };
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
    pub fn randomizeParticle(self: *Particles) void {
        _ = self;
        // implementation
    }
};

/// SDF Union Types
pub const SDFType = union(enum) {
    sphere: struct { center: Vec3, radius: f32 },
    box: struct { center: Vec3, size: Vec3 },
};

/// Defines another solid rendering alternative to Triangle.
/// Also acts like a mini scene for sdf with render functions of sphere,box,rounded box, box etc and groups them in a list.
pub const SDF = struct {
    sdfs: []SDFType,
    material_idx: u32 = 0,

    pub fn hitImpl(ctx: *anyopaque, ray: Ray, tmin: f32, tmax: f32) ?HitObject {
        const self: *SDF = @ptrCast(@alignCast(ctx));

        var closest_hit: ?HitObject = null;
        var closest_t = tmax;

        for (self.sdfs) |sdf| {
            switch (sdf) {
                .sphere => |s| {
                    const oc = ray.origin.sub(s.center);
                    const a = ray.direction.dot(ray.direction);
                    const b = 2.0 * oc.dot(ray.direction);
                    const c = oc.dot(oc) - s.radius * s.radius;
                    const discriminant = b * b - 4 * a * c;

                    if (discriminant > 0) {
                        const t = (-b - @sqrt(discriminant)) / (2.0 * a);
                        if (t > tmin and t < closest_t) {
                            closest_t = t;
                            const p = ray.origin.add(ray.direction.scale(t));
                            closest_hit = HitObject{
                                .tmin = t,
                                .tmax = t,
                                .hit = true,
                                .point = p,
                                .normal = p.sub(s.center).normalize(),
                                .material_idx = self.material_idx,
                            };
                        }
                    }
                },
                .box => |b| {
                    _ = b;
                    // _ = ray;
                },
            }
        }
        return closest_hit;
    }

    const vtable = VTable{ .hit = hitImpl };
    pub fn interface(self: *SDF) Shape {
        return .{ .ptr = @ptrCast(self), .vtable = &vtable };
    }
};
