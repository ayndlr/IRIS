//! scene/scene.zig
//! IRIS scene
//! Defines and set the Iris scene system and its pipeline
const std = @import("std");

pub const canvas = @import("canvas.zig");
pub const ray = @import("ray.zig");

const descriptors = @import("IRIS_DESC");
const accel = @import("IRIS_ACCEL");
const utils = @import("IRIS_UTILS");

const Ray = ray.Ray;
const Light = ray.Light;
const Camera = ray.Camera;
const Log = utils.log.LOG;

pub const Scene = struct {
    allocator: std.mem.Allocator,
    // world: undefined,
    camera: Camera,
    lights: []Light,
    log: Log,

    /// Initilize an IRIS Scene
    pub fn init(alloc: std.mem.Allocator, log: Log) Scene {
        return .{
            .allocator = alloc,
            .lights = undefined,
            .camera = undefined,
            // .world = undefined,
            .log = log,
        };
    }

    /// Sets up the scene with a camera
    pub fn setScene(self: *Scene, cam: *const Camera) *Scene {
        self.camera = cam.*;
        self.log.info("Setting up World and IRIS CAMERA {any}", .{self.camera});
        return self;
    }
};
