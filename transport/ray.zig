//! scene/ray.zig
//! IRIS RAY
//! IRIS RAY system defines Ray in iris carrying an energy.
//! Ray in IRIS differs from standard //! ray in other renders and tends to be propergated phyiscal(*Deterministic* like real ray and not probailistic like how you see laser trajectory) through solid, liquid and particle(**Gas** also supported which are volumetric particles)
//! see `Camera` and `Light` for more detailed info.

const std = @import("std");

const utils = @import("IRIS_UTILS");
const math = utils.math;

const Vec3 = math.Vec3;
const Color = utils.color.Color;

/// Ray. carries energy and is attenuated as they propagate and bounce off
pub const Ray = struct {
    origin: Vec3,
    direction: Vec3,
    energy: f32,

    pub fn init(origin: Vec3, direction: Vec3) Ray {
        return .{
            .origin = origin,
            .direction = direction.normalize(),
            .energy = 1.0, // Starts at 100% energy
        };
    }
};

/// Light. a special ray and also in **IRIS** carries color and energy. And support occurence of natural phenomenal
pub const Light = struct {
    ray: Ray,
    /// Light ray color. Full Whiltr enables spectral rendering.
    color: Color,
};

/// Camera. A Viewer ray. A special type of ray. Also carries energy. Think of it as an inverse ray that enters a lense the energy and color of the ray is interpreted differently like inverse rendering. as if being shooted in. Thus working witg the light ray we can produce spectral color from jusr these simple approach
pub const Camera = struct {
    origin: Vec3,
    forward: Vec3, // Where the camera is looking
    up: Vec3, // The camera's up vector

    // Derived basis vectors for ray generation
    right: Vec3,
    true_up: Vec3,

    fov_degrees: f32, // Field of view
    aspect_ratio: f32,

    /// Initialize the camera. It calculates the basis vectors automatically.
    pub fn init(origin: Vec3, look_at: Vec3, world_up: Vec3, fov_degrees: f32, width: usize, height: usize) Camera {
        // 1. Calculate Forward (where we are looking)
        const forward = (look_at.sub(origin)).normalize();

        // 2. Calculate Right (Cross product of forward and world_up)
        const right = forward.cross(world_up).normalize();

        // 3. Calculate True Up (Cross product of right and forward)
        const true_up = right.cross(forward);

        return .{
            .origin = origin,
            .forward = forward,
            .up = world_up,
            .right = right,
            .true_up = true_up,
            .fov_degrees = fov_degrees,
            .aspect_ratio = @as(f32, @floatFromInt(width)) / @as(f32, @floatFromInt(height)),
        };
    }

    /// Generate a ray for a specific pixel on the canvas
    pub fn getRay(self: *const Camera, px: usize, py: usize, width: usize, height: usize) Ray {
        // 1. Convert pixel to Normalized Device Coordinates (NDC) from -1 to 1
        // Note: We flip Y because Canvas Y goes down, but 3D World Y goes up.
        const x = (@as(f32, @floatFromInt(px)) / @as(f32, @floatFromInt(width))) * 2.0 - 1.0;
        const y = 1.0 - (@as(f32, @floatFromInt(py)) / @as(f32, @floatFromInt(height))) * 2.0;

        // 2. Calculate the FOV scale based on the vertical angle
        const fov_radians = self.fov_degrees * (std.math.pi / 180.0);
        const half_height = std.math.tan(fov_radians / 2.0);
        const half_width = half_height * self.aspect_ratio;

        // 3. Calculate the point on the virtual viewport plane
        const pixel_point = self.origin.add(self.forward).add(self.right.scale(x * half_width)).add(self.true_up.scale(y * half_height));

        // 4. The direction is from the camera origin to the pixel point
        const direction = pixel_point.sub(self.origin).normalize();

        return Ray.init(self.origin, direction);
    }
};
