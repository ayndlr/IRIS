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
const Renderer = transport.renderer.Renderer;
const RenderContext = transport.renderer.RenderContext;
const Log = utils.log.LOG;

pub const Scene = struct {
    allocator: std.mem.Allocator,
    // world: undefined,
    camera: Camera,
    lights: []Light,
    renderer: Renderer,
    log: Log,

    /// Initilize an IRIS Scene
    pub fn init(alloc: std.mem.Allocator, log: Log) Scene {
        return .{
            .allocator = alloc,
            .lights = undefined,
            .camera = undefined,
            .renderer = undefined,
            .log = log,
        };
    }

    /// Sets up the scene with a camera
    pub fn setScene(self: *Scene, cam: *const Camera) *Scene {
        self.camera = cam.*;
        self.log.info("Setting up World and IRIS CAMERA {any}", .{self.camera});
        return self;
    }

    /// Attach a renderer (Deterministic or Stochastic) to this scene
    pub fn setRenderer(self: *Scene, renderer: Renderer) void {
        self.renderer = renderer;
        self.log.info("Renderer attached to scene", .{});
    }
};
