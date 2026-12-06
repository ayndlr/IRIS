# IRIS Render

A deterministic, physically-based light simulator written in Zig.
Project Status: Pre-Alpha / Architecture Phase

---

## What is IRIS?

IRIS is a next-generation software renderer that goes beyond traditional probabilistic path tracing. Built from the ground up in Zig, IRIS features a unified material system designed to combine deterministic light transport with support for stylized (Anime/NPR) and photoreal rendering.

Unlike Monte Carlo renderers (e.g., Cycles, Arnold) that rely on random sampling and statistical averaging, IRIS defaults to pure linear algebra to trace exact light paths. Rays reflect and refract at exact deterministic angles, and energy attenuates physically until it dies. This produces bit-for-bit reproducible, noise-free images that capture the raw contrast of real-world physics without fireflies or "too perfect" averages.

---

## The IRIS Goal

To build a renderer that is deterministic by default, physically accurate, and artist-friendly, while remaining flexible enough to support both traditional polygon workflows and advanced volumetric simulations.

What's Already Achieved

- [x] Core Architecture: Full "IRIS" pipeline object with allocator threading.
- [x] Logging System: Custom, leveled, file-based logging ("IRIS-log.txt") with five severity types (Normative, Informative, Warning, Error, Critical).
- [x] Canvas System: RGBA8 framebuffer with BMP export.
- [x] Math Library: "Vec2" and "Vec3" with dot, cross, normalize, reflect, refract, and color conversions.
- [x] Camera System: Full FOV, aspect ratio, and deterministic ray generation.
- [x] Ray System: Scalar energy rays, differentiated from colored light rays.
- [x] Scene Stub: Scene struct with camera and light list.
- [x] VTable Architecture: Runtime polymorphism for SDF, Triangle, and Particle primitives.
- [x] Descriptor Stubs: Initial IRD (IRIS Scene Descriptor) schema.

What's Next (Milestone 1 — Core Renderer)

- [ ] Triangle & SDF Intersection: Implement "hit()" with the Projective Ray Tracing (PRT) algorithm.
- [ ] Render Loop: Ray generation, hit detection, and energy attenuation in Zig.
- [ ] Material System: Unified struct with roughness, metallic, dielectric, and volume absorption.
- [ ] Light System: Point lights, directional lights, and shadow rays.
- [ ] GLTF Parser: Convert external models to the IRD format.
- [ ] First Image Output: Render a sphere with a shadow to BMP.

Later Milestones (Ordered by Priority)

- [ ] Stochastic / Probabilistic Mode: Toggleable Monte Carlo sampling for research and ground-truth comparison.
- [ ] Stylez (Stylized PBR): Anime/NPR material ramps.
- [ ] Texture Baker: Bake PBR, SSS, and roughness maps.
- [ ] GUI Editor: Scene setup and real-time viewport.
- [ ] Advanced Formats: USDZ, USDA, glTF extensions.

«Note: The roadmap is a guide, not a strict contract. Milestones may be tackled out of order based on community needs, technical dependencies, or architectural opportunities.»

---

#### Getting Started

«Note: IRIS is currently in the architecture phase. Binaries and usable builds will be released in the first milestone.»

##### Clone the repository
git clone https://github.com/ayndlr/IRIS.git
cd IRIS

#####  Build the Zig executable
```bash
zig build -DaddExe
```

---

### Documentation

For a deep dive into the architecture, math, and design philosophy of IRIS, please refer to the following documents:

- Architecture Overview
- The Physics of Deterministic Light
- Material System & Volumetrics
- ISD (IRIS Scene Descriptor) Format
- Roadmap & Milestones

---

#### Contribution

IRIS is closed to external code contributions.

To maintain the integrity, performance, and architectural vision of the engine, all core source code is written exclusively by the author. We are not accepting Pull Requests at this time.

However, the community can still help in meaningful ways:

- Bug Reports: If you find a math error, a crash, or unexpected behavior, please open an Issue. Every bug report helps make IRIS stronger.
- Feedback & Discussions: Have a question about the math? A suggestion for the architecture? Open a Discussion. We read everything.
- Support: If you believe in IRIS and want to see it grow, your support means the world. Every contribution helps us:
  - Upgrade our development tools and hardware.
  - Add graphics support and render backends.
  - Accelerate the roadmap and ship usable builds faster.
  - Keep the engine independent and community-driven.

Support options (Patreon, GitHub Sponsors) will be available soon. Every contribution, no matter how small, fuels the engine.

---

License

This project is licensed under the Apache License 2.0. See the LICENSE file for details.