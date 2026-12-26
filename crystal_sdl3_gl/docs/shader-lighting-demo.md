# Shader and lighting demo

This example is a self-contained demonstration of the OpenGL 3.3 programmable
pipeline alongside the CrystalSDL3GL SDL3 window/context layer.

## Build

```sh
shards install
mkdir -p bin
crystal build src/shader_lighting_demo.cr -o bin/shader_lighting
./bin/shader_lighting
```

## What it demonstrates

- GLSL 330 vertex and fragment shaders.
- Shader compilation and program linking, with info logs on failure.
- A vertex array object and a full-screen triangle generated with `gl_VertexID`.
- Resolution and elapsed-time uniforms.
- Fragment-shader ray/sphere intersection and normal calculation.
- Ambient, Lambert diffuse, Blinn-Phong specular, distance attenuation, and rim
  lighting from two animated point lights.
- Cleanup of the OpenGL program and vertex array before destroying the context.

The sphere is procedural: the fragment shader calculates the visible surface,
so no mesh, vertex buffer, texture, or external asset is required. Press Escape
to close the window.

## Code map

- `src/shader_lighting_demo.cr` — SDL loop, shader source, compilation, uniforms,
  and rendering.
- `src/crystal_sdl3_gl/opengl.cr` — OpenGL C declarations and constants.

The starter renderer's `fill_rect` method remains unchanged. This example uses
OpenGL directly because the framework does not yet expose a general material,
mesh, or shader abstraction.
