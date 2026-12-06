//! descriptors/descriptors.zig
//! IRIS SCENE DESCRIPTORS
// Defines Scene/World object to render.
//! Scene are typically parsed from their respective desciptor format i.e usdc, usda, usdz, gltf, obj, ply, stl, fbx etc.
//! IRIS parses and convert them into IRIS SCENE DESCIPTOR IRD and is consumed by the IRIS SCENE check **scene/scene.zig**

const utils = @import("IRIS_UTILS");

pub const Material = @import("material.zig").Material;
pub const geometry = @import("geometry.zig");

/// IRIS DESC. OBJECT Defines an object with it'a material.
const IRD_Obj = struct { material: Material };

/// ISD IRIS SCENE DESCRIPTOR define object in a scene with thier material in a structured manner.
const IRD = struct {};
