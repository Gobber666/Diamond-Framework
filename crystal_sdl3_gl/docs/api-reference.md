# API reference

All public framework types are inside the `CrystalSDL3GL` module. You can qualify each type or add `include CrystalSDL3GL`.

## `Config`

Configuration passed to `Engine`:

```crystal
Config.new(
  title: "CrystalSDL3GL",
  width: 960,
  height: 540,
  resizable: true,
  vsync: true,
  clear_color: Color.rgb(18, 20, 28)
)
```

| Property | Type | Default | Meaning |
|---|---|---|---|
| `title` | `String` | `"CrystalSDL3GL"` | Window title |
| `width` | `Int32` | `960` | Initial window width |
| `height` | `Int32` | `540` | Initial window height |
| `resizable` | `Bool` | `true` | Allow resizing |
| `vsync` | `Bool` | `true` | Request synchronized buffer swaps |
| `clear_color` | `Color` | dark blue-gray | Frame background |

## `Game`

Abstract base class for a game:

```crystal
abstract class Game
  abstract def update(delta_time : Float64, input : Input)
  abstract def draw(renderer : Renderer)
end
```

`update` is called once per engine loop iteration before drawing. `delta_time` is elapsed time in seconds. `input` contains the current keyboard state. `draw` is called after the frame is cleared and should issue drawing commands.

## `Engine`

Creates the window, renderer, and input manager, then runs the main loop:

```crystal
Engine.new(MyGame.new, Config.new).run
```

The loop polls SDL events, refreshes keyboard state, computes delta time, calls `Game#update`, clears the frame, calls `Game#draw`, and swaps buffers. The engine closes SDL resources when the loop exits.

## `Window`

Low-level SDL3 window and OpenGL context wrapper.

| Method | Description |
|---|---|
| `Window.new(title, width, height, resizable = true, vsync = true)` | Initializes SDL video, creates an OpenGL window and context |
| `drawable_size` | Returns `{width, height}` in drawable pixels |
| `swap` | Swaps OpenGL window buffers |
| `close` | Destroys the GL context and window, then calls `SDL_Quit` |

Most games should let `Engine` manage the window.

## `Renderer`

| Method | Description |
|---|---|
| `Renderer.new(window)` | Creates renderer state for an existing window |
| `begin_frame(clear_color = Color::BLACK)` | Updates drawable dimensions and clears the color buffer |
| `fill_rect(rect, color)` | Draws a solid rectangle clipped to drawable bounds |
| `present` | Swaps the window buffers |

`fill_rect` accepts top-left-origin pixel coordinates. This starter uses `glScissor` and `glClear`; it does not draw triangles or use shaders.

## `Input` and `Key`

Use `input.down?(Key::Space)` to check whether a key is held. The current API does not expose pressed-this-frame or released-this-frame events.

Supported enum values: `A`, `D`, `S`, `W`, `Escape`, `Space`, `Right`, `Left`, `Down`, and `Up`. These map to SDL physical scancodes, not text characters.

## Geometry types

### `Color`

Stores normalized RGBA channels as `Float32` values from 0.0 to 1.0.

```crystal
Color.new(1.0_f32, 0.0_f32, 0.0_f32)
Color.rgb(255, 80, 40)
Color.rgb(255, 80, 40, 128)
Color::BLACK
Color::WHITE
```

`Color.rgb` accepts 8-bit integer channel values and converts them to normalized floats.

### `Rect`

Axis-aligned rectangle with mutable `x`, `y`, `width`, and `height` `Float32` properties:

```crystal
Rect.new(10.0_f32, 20.0_f32, 100.0_f32, 50.0_f32)
```

### `Vec2`

Two-dimensional vector with mutable `x` and `y` `Float32` properties:

```crystal
position = Vec2.new(20.0_f32, 40.0_f32)
position.x += 2.0_f32
```

The current renderer does not yet accept `Vec2` directly.
