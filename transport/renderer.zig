//! transport/renderer.zig
//! IRIS RENDERER.
//! The Renderer VTable. Two implementations exist:
//! - DeterministicRenderer: exact linear algebra light transport (IRIS default).
//! - StochasticRenderer: probabilistic Monte Carlo sampling (research).
const std = @import("std");
const utils = @import("IRIS_UTILS");
const math = utils.math;
const Color = utils.color.Color;

const Ray = @import("ray.zig").Ray;
const Camera = @import("ray.zig").Camera;
const Light = @import("ray.zig").Light;

// Forward declarations of the scene types (to avoid circular imports)
// The renderer only needs to know "there is a scene with shapes, camera and lights".
pub const RenderContext = struct {
    camera: *const Camera,
    lights: []const Light,
    // shapes: []Shape, // <- uncomment when scene wiring is done
};

const VTable = struct {
    render: *const fn (ctx: *anyopaque, alloc: std.mem.Allocator, frame: []u8, width: usize, height: usize, context: RenderContext) anyerror!void,
};

pub const Renderer = struct {
    ptr: *anyopaque,
    vtable: *const VTable,

    pub fn render(
        self: *Renderer,
        alloc: std.mem.Allocator,
        frame: []u8,
        width: usize,
        height: usize,
        context: RenderContext,
    ) !void {
        return self.vtable.render(self.ptr, alloc, frame, width, height, context);
    }
};

// Deterministic: exact light paths, no random sampling
pub const DeterministicRenderer = struct {
    max_bounces: u32 = 8,
    energy_cutoff: f32 = 0.001,

    fn renderImpl(
        ctx: *anyopaque,
        alloc: std.mem.Allocator,
        frame: []u8,
        width: usize,
        height: usize,
        context: RenderContext,
    ) !void {
        const self: *DeterministicRenderer = @ptrCast(@alignCast(ctx));
        _ = self;
        _ = alloc;
        _ = frame;
        _ = width;
        _ = height;
        _ = context;

        // TODO: deterministic transport loop
        // for each pixel:
        //   ray = context.camera.getRay(x, y, width, height)
        //   trace exact path, attenuate energy until it dies
        //   write pixel
    }

    const vtable = VTable{
        .render = renderImpl,
    };

    pub fn interface(self: *DeterministicRenderer) Renderer {
        return .{
            .ptr = @ptrCast(self),
            .vtable = &vtable,
        };
    }
};

// Stochastic: Monte Carlo sampling, for research and ground truth comparison
pub const StochasticRenderer = struct {
    samples_per_pixel: u32 = 512,
    max_bounces: u32 = 16,

    fn renderImpl(
        ctx: *anyopaque,
        alloc: std.mem.Allocator,
        frame: []u8,
        width: usize,
        height: usize,
        context: RenderContext,
    ) !void {
        const self: *StochasticRenderer = @ptrCast(@alignCast(ctx));
        _ = self;
        _ = alloc;
        _ = frame;
        _ = width;
        _ = height;
        _ = context;

        // TODO: Monte Carlo loop
        // for each pixel:
        //   for each sample:
        //     random ray offset, trace path with random sampling, accumulate
        //   divide by samples_per_pixel
    }

    const vtable = VTable{
        .render = renderImpl,
    };
    pub fn interface(self: *StochasticRenderer) Renderer {
        return .{
            .ptr = @ptrCast(self),
            .vtable = &vtable,
        };
    }
};
