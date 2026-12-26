# Architecture

## Overview

```text
Game code
   │
   ▼
Engine ─────── Input
   │
   ├────────── Window ───── SDL3 C API
   │                └────── OpenGL context
   │
   └────────── Renderer ── OpenGL C API
```

## Source layout

| File | Responsibility |
|---|---|
| `src/crystal_sdl3_gl.cr` | Public entry point; requires framework modules |
| `sdl3.cr` | SDL3 C declarations and constants |
| `opengl.cr` | OpenGL C declarations and constants |
| `geometry.cr` | `Color`, `Rect`, and `Vec2` |
| `window.cr` | SDL initialization, window and GL context lifecycle |
| `input.cr` | Keyboard state and `Key` enum |
| `renderer.cr` | Frame clearing and solid rectangles |
| `engine.cr` | Configuration, game interface, and main loop |
| `demo.cr` | Interactive demonstration |

## Main loop

1. Poll pending SDL events.
2. Stop if a quit event is received.
3. Refresh the SDL keyboard-state pointer.
4. Stop if Escape is held.
5. Calculate elapsed time from SDL ticks.
6. Call `Game#update`.
7. Clear the frame.
8. Call `Game#draw`.
9. Swap the window buffers.

The engine caps delta time at 0.1 seconds. It does not implement a fixed update timestep or separate update and render rates.

## SDL3 boundary

Native SDL3 functions are declared in `LibSDL3` with Crystal FFI. Higher-level `Window`, `Input`, and `Engine` classes keep most game code away from raw pointers and C calls.

The SDL event struct is represented as a 128-byte structure; this implementation currently reads only its leading event type field to detect quit events. Keyboard input is polled through `SDL_GetKeyboardState`.

## OpenGL boundary

The starter requests an OpenGL 3.3 Core context through SDL3. The current OpenGL binding declares the functions needed for viewport, scissor, and color-buffer clearing.

The binding uses `@[Link("GL")]`, suitable for the current Linux target. Cross-platform support should use SDL's GL procedure lookup and typed function pointers rather than assuming a system library named `GL`.

## Resource ownership

`Engine` owns the `Window`, `Renderer`, and `Input` instances it creates. `Engine#run` closes the window and GL context in an `ensure` block when the loop exits. Avoid independently closing the engine-owned window while the engine is running.

## Extension guidelines

Keep native calls behind focused wrappers: graphics resources in a graphics/resource layer, keyboard queries in `Input`, context operations in `Window`, lifecycle orchestration in `Engine`, and game-specific state in subclasses of `Game`.
