# CrystalSDL3GL

**CrystalSDL3GL** is a small 2D game-framework starter written in Crystal, using SDL3 for windowing, input, events, timing, and OpenGL context creation.

The current version focuses on a compact application lifecycle and a minimal solid-color rectangle renderer. It is a foundation for further engine development, not yet a complete sprite or multimedia engine.

## Features

- SDL3 C bindings for initialization, windows, events, keyboard state, timing, and OpenGL contexts.
- Requests an OpenGL 3.3 Core context.
- Simple `Game#update` and `Game#draw` lifecycle.
- Keyboard polling through SDL scancodes.
- `Color`, `Rect`, and `Vec2` value types.
- Frame clearing and solid-color rectangle drawing.
- VSync option and resizable windows.

## Documentation

- [Getting started](docs/getting-started.md)
- [API reference](docs/api-reference.md)
- [Rendering guide](docs/rendering.md)
- [Architecture and internals](docs/architecture.md)
- [Troubleshooting](docs/troubleshooting.md)
- [Examples](docs/examples.md)

## Requirements

- Crystal 1.12 or newer
- SDL 3 development libraries (SDL 3.2 or newer recommended)
- OpenGL development libraries and a working graphics driver
- Shards, Crystal's dependency manager

## Install on Arch Linux

```sh
sudo pacman -Syu
sudo pacman -S crystal shards sdl3 mesa pkgconf
```

Verify SDL3 is installed:

```sh
pkg-config --modversion sdl3
ldconfig -p | grep -E 'libSDL3|libGL.so'
```

## Build and run

From the project root:

```sh
shards install
mkdir -p bin
crystal build src/demo.cr -o bin/demo
./bin/demo
```

The demo displays colored rectangles. Move the blue square with WASD or the arrow keys; press Escape to quit.

## Quick example

```crystal
require "./crystal_sdl3_gl"

include CrystalSDL3GL

class MyGame < Game
  def initialize
    @x = 100.0_f32
  end

  def update(delta_time : Float64, input : Input)
    @x += 180.0_f32 * delta_time.to_f32 if input.down?(Key::Right)
    @x -= 180.0_f32 * delta_time.to_f32 if input.down?(Key::Left)
  end

  def draw(renderer : Renderer)
    renderer.fill_rect(
      Rect.new(@x, 100.0_f32, 48.0_f32, 48.0_f32),
      Color.rgb(80, 210, 130)
    )
  end
end

Engine.new(MyGame.new).run
```

See [Getting started](docs/getting-started.md) for a complete walkthrough.

## Current limitations

This is an early framework foundation. `Renderer#fill_rect` uses the OpenGL scissor test and color-buffer clearing as a simple rectangle primitive. It is not a shader-based quad renderer and is not suitable for large numbers of sprites.

Not implemented yet: textures, sprite batching, shaders, text, audio, gamepad input, cameras, tilemaps, animation, collision, and physics. The current direct `GL` library link targets Linux; portable OpenGL function loading is a future improvement.

The project has not been compile-verified in this delivery environment. Treat the code as a starter implementation and validate it against your installed Crystal and SDL3 versions.

## License

MIT. See [LICENSE](LICENSE).
