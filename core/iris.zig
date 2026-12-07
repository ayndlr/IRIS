//! core/iris.zig
//! IRIS RENDER is a deterministic, physically-based light simulator written in Zig.
//! Unlike probabilistic Monte Carlo renderers (e.g., Cycles, Arnold) that rely on
//! random sampling and statistical averaging, IRIS uses pure linear algebra to trace
//! the exact paths of light. Rays reflect and refract at exact deterministic angles,
//! and energy attenuates naturally until it dies. This produces bit-for-bit reproducible,
//! noise-free images that capture the raw, localized contrast of real-world physics
//! without the "too perfect" look or fireflies of traditional path tracers.
//!
//! **Key Architectural Features:**
//! - **Deterministic Light Transport:** No random noise, no probabilistic bias.
//! - **Analytical Volumetrics:** Fog, smoke, and Subsurface Scattering (SSS) are solved
//!   using linear algebra on point-density fields. No random raymarching required.
//! - **Natural Caustics & Lenses:** Emergent from exact geometric refraction and internal
//!   reflection calculations.
//! - **Stylez (Stylized PBR):** A powerful, unified material system capable of both strict
//!   photorealism and stylized rendering (e.g., anime/NPR) while maintaining physical
//!   energy conservation. See `scene/material.zig` for more info.
//!
//! IRIS exposes a unified, friendly API to set up the scene, pipeline, and render PBR scenes.

const std = @import("std");
pub const scene = @import("IRIS_SCENE");
pub const utils = @import("IRIS_UTILS");
pub const accel = @import("IRIS_ACCEL");
pub const desc = @import("IRIS_DESC");
pub const transport = @import("IRIS_TRANSPORT");

const Canvas = scene.canvas.Canvas;
const Scene = scene.Scene;
const Camera = scene.ray.Camera;
const Log = utils.log.LOG;

const DeterministicRenderer = transport.renderer.DeterministicRenderer;
const StochasticRenderer = transport.renderer.StochasticRenderer;

pub const RenderMode = enum {
    deterministic,
    stochastic,
};

/// IRIS PBR.
/// Helps set up IRIS SCENE `(Canvas,Camera,Scene)`, IRIS Pipeline and render a pbr scene
pub const IRIS = struct {
    io: std.Io,
    alloc: std.mem.Allocator,
    canvas: Canvas,
    scene: Scene,
    log: Log,

    // Renderer instances (both live here, user picks at runtime)
    det_renderer: DeterministicRenderer,
    sto_renderer: StochasticRenderer,

    /// Init the IRIS Render
    pub fn init(io: std.Io, alloc: std.mem.Allocator, scene_name: []const u8) !IRIS {
        var logger = try utils.log.LOG.init(io, alloc, scene_name, 3); // 3 = Verbose
        logger.norm("IRIS initialized for scene: {s}", .{scene_name});

        return .{
            .io = io,
            .alloc = alloc,
            .canvas = undefined,
            .scene = undefined,
            .log = logger,
            .det_renderer = .{},
            .sto_renderer = .{},
        };
    }

    // Deinitilize IRIS.
    pub fn deinit(self: *IRIS) void {
        self.log.norm("Shutting down IRIS", .{});
        self.canvas.deinit();
        self.log.deinit();
    }

    /// Helps set up an IRIS Canvas.
    /// Note IRIS RENDER should be initilized first
    pub fn setCanvas(self: *IRIS, width: usize, height: usize) !*Canvas {
        self.log.info("Allocating canvas {d}x{d}", .{ width, height });
        self.canvas = try Canvas.init(self.alloc, width, height, self.log);
        self.log.info("Canvas allocated successfully", .{});
        return &self.canvas;
    }

    /// Return a pointer to canvas.
    /// Note setup canvas before using these method
    pub fn getCanvas(self: *IRIS) *Canvas {
        return &self.canvas;
    }
    /// Get the Canvas Resolution `(width,height)` and return a struct
    pub fn getCanvasResolution(self: IRIS) [2]usize {
        const can = self.getCanvas();
        const dim: [2]usize = .{ can.width, can.height };
        return dim;
    }

    /// Initialize IRIS Scene
    pub fn initScene(self: *IRIS) *Scene {
        self.log.info("IRIS SCENE Initilized", .{});
        self.scene = Scene.init(self.alloc, self.log);
        return &self.scene;
    }

    pub fn setScene(self: *IRIS, cam: *const Camera) *Scene {
        return self.scene.setScene(cam);
    }

    /// Return the scene
    pub fn getScene(self: *IRIS) *Scene {
        return self.scene;
    }

    /// Pick the renderer mode for this scene
    pub fn setRenderMode(self: *IRIS, mode: RenderMode) void {
        const renderer = switch (mode) {
            .deterministic => self.det_renderer.interface(),
            .stochastic => self.sto_renderer.interface(),
        };
        self.scene.setRenderer(renderer);
        self.log.info("Render mode set to {s}", .{@tagName(mode)});
    }
};
