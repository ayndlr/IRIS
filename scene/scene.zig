//! scene/scene.zig
//! IRIS scene
//! Defines and set the Iris scene system and its pipeline
const std = @import("std");

pub const canvas = @import("canvas.zig");
pub const transport = @import("IRIS_TRANSPORT");
const descriptors = @import("IRIS_DESC");
const accel = @import("IRIS_ACCEL");
const utils = @import("IRIS_UTILS");

const Ray = transport.ray.Ray;
const Light = transport.ray.Light;
const Camera = transport.ray.Camera;

const goemetry = descriptors.geometry;

const shape = goemetry.Shape;
const triangle = goemetry.WatertightTriangle;

const sdf = goemetry.SDF;
const sdfType = goemetry.SDFType;

const particle = goemetry.Particle;
const particles = goemetry.Particles;

const Log = utils.log.LOG;

pub const Scene = struct {
    allocator: std.mem.Allocator,
    models: ?[]shape,
    camera: Camera,
    lights: ?[]Light,
    log: *Log,
    model_count: usize = 0, // how many slots are filled

    /// Setup an IRIS Scene
    pub fn init(alloc: std.mem.Allocator, log: *Log) Scene {
        log.info("Setting up frame, lights and attaching camera to scene", .{});
        return .{
            .allocator = alloc,
            .models = null,
            .lights = null,
            .camera = undefined,
            .log = log,
        };
    }

    /// Cleanup Scene Components
    pub fn deinit(self: *Scene) !void {
        if (self.models) |m| self.allocator.free(m);
        if (self.lights) |l| self.allocator.free(l);
        self.log.info("Cleaning up scene", .{});
    }

    /// Setup the scene with a camera
    pub fn setScene(self: *Scene, cam: *const Camera) *Scene {
        self.camera = cam.*;
        self.log.info("Setting up World and IRIS CAMERA {any}", .{self.camera});

        self.models = self.allocator.alloc(shape, 1024 * 10) catch {
            self.log.warn("Unable to allocate memory for shape", .{});
            return self;
        };

        self.lights = self.allocator.alloc(Light, 1024 * 10) catch {
            self.log.warn("Unable to allocate memory for Light", .{});
            return self;
        };
        return self;
    }

    /// Add Scene Lights
    pub fn addLight(self: *Scene) void {
        self.log.info("Lighting up the scene", .{});
    }

    pub fn addShape(self: *Scene, s: shape) void {
        if (self.models) |models| {
            if (self.model_count < models.len) {
                models[self.model_count] = s;
                self.model_count += 1;
            }
        }
    }

    pub fn buildBVH() void {}

    /// Attach a renderer (Deterministic or Stochastic) to this scene
    pub fn setRenderer() void {}

    pub fn render(self: *Scene, sceneCanvas: *canvas.Canvas) void {
        const width = sceneCanvas.width;
        const height = sceneCanvas.height;

        for (0..height) |y| {
            for (0..width) |x| {
                const ray = self.camera.getRay(x, y, width, height);

                var closest_t: f32 = std.math.inf(f32);
                var best: ?goemetry.HitObject = null;

                if (self.models) |models| {
                    for (models[0..self.model_count]) |*model| {
                        if (model.hit(ray)) |h| {
                            if (h.t > 0.001 and h.t < closest_t) {
                                closest_t = h.t;
                                best = h;
                            }
                        }
                    }
                }

                if (best) |hit| {
                    const r_f = @max(0.0, @min(255.0, (hit.normal.x + 1.0) * 0.5 * 255.0));
                    const g_f = @max(0.0, @min(255.0, (hit.normal.y + 1.0) * 0.5 * 255.0));
                    const b_f = @max(0.0, @min(255.0, (hit.normal.z + 1.0) * 0.5 * 255.0));
                    sceneCanvas.setPixel(x, y, .{
                        .r = @intFromFloat(r_f),
                        .g = @intFromFloat(g_f),
                        .b = @intFromFloat(b_f),
                        .a = 255,
                    });
                } else {
                    sceneCanvas.setPixel(x, y, .{ .r = 0, .g = 0, .b = 0, .a = 255 });
                }
            }
        }
    }

    /// Deterministic Renderer
    pub fn detRenderer() void {
        // for () |shape| {}
    }
};
