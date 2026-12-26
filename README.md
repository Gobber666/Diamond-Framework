# Diamond Framework

A small Crystal game-framework starter built on SDL3 and OpenGL 3.3 Core.

## Features

- SDL3 C bindings for window creation, events, keyboard state, timing and GL context.
- OpenGL context creation and swap control.
- A fixed, straightforward game-loop interface (`Game#update` / `Game#draw`).
- Keyboard input using SDL physical scancodes.
- `Color`, `Rect`, and `Vec2` value types.
- A basic solid-color rectangle renderer.

## Requirements

- Crystal 1.12 or newer
- SDL 3.2 or newer development library
- OpenGL development library / driver
- `pkg-config` (recommended for checking SDL3 installation)

## Arch Linux

```sh
sudo pacman -Syu
sudo pacman -S crystal shards sdl3 mesa pkgconf
```

Check the native libraries:

```sh
pkg-config --modversion sdl3
ldconfig -p | grep -E 'libSDL3|libGL.so'
```

Build and run:

```sh
shards install
mkdir -p bin
crystal build src/demo.cr -o bin/demo
./bin/demo
```

The Crystal compiler links the native libraries named by the `@[Link]` annotations:
`SDL3` and `GL`.

## Making a game

Subclass `CrystalSDL3GL::Game` and implement `update` and `draw`:

```crystal
require "crystal_sdl3_gl"

class MyGame < CrystalSDL3GL::Game
  include CrystalSDL3GL

  def update(delta_time : Float64, input : Input)
    # Update game state. delta_time is seconds.
    @x ||= 100.0_f32
    @x += 100.0_f32 * delta_time.to_f32 if input.down?(Key::Right)
  end

  def draw(renderer : Renderer)
    renderer.fill_rect(
      Rect.new(@x || 100.0_f32, 100.0_f32, 48.0_f32, 48.0_f32),
      Color.rgb(80, 210, 130)
    )
  end
end

Engine.new(MyGame.new).run
```

Keys currently exposed: `A`, `D`, `S`, `W`, `Escape`, `Space`, `Right`,
`Left`, `Down`, and `Up`.

## Renderer scope

`fill_rect` is implemented using OpenGL's scissor test and color-buffer clear.
It is intentionally a minimal primitive renderer, not a sprite batcher. It
supports opaque solid rectangles and frame clearing. Texture loading, sprite
rendering, text, audio, controllers, cameras, and physics are not implemented
in this starter.

## Portability note

The SDL3 window/context/event layer uses SDL's cross-platform API. The current
minimal renderer links the platform OpenGL library directly (`GL`), which is
appropriate for Linux development. For Windows and broader portability, the
next step is loading all OpenGL entry points through `SDL_GL_GetProcAddress`
rather than linking `GL` directly.

## SDL3 ABI note

The SDL event union is represented with the documented 128-byte padding and
the framework currently reads only its leading `type` field (quit event).
Keyboard state is queried through `SDL_GetKeyboardState`.

## License

MIT. See `LICENSE`.

## Shader and lighting demo

The `shader_lighting` target demonstrates a programmable OpenGL pipeline using
an OpenGL 3.3 vertex shader and fragment shader. It renders a glossy blue sphere
with two animated point lights, ambient illumination, Lambert diffuse lighting,
Blinn-Phong specular highlights, distance attenuation, and a rim-light term.
The sphere is ray-intersected in the fragment shader, so the example needs only
a VAO and a generated full-screen triangle rather than mesh vertex buffers.

Build and run it on Arch Linux:

```sh
shards install
mkdir -p bin
crystal build src/shader_lighting_demo.cr -o bin/shader_lighting
./bin/shader_lighting
```

Press `Escape` to exit. The demo requires a working OpenGL 3.3 Core driver.
Unlike the original rectangle renderer, this example calls the OpenGL shader
API directly; the bindings are in `src/crystal_sdl3_gl/opengl.cr`.
