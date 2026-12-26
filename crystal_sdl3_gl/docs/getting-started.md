# Getting started

This guide takes you from a clean Arch Linux installation to a running CrystalSDL3GL game.

## 1. Install dependencies

```sh
sudo pacman -Syu
sudo pacman -S crystal shards sdl3 mesa pkgconf
```

Check that SDL3 is visible:

```sh
pkg-config --modversion sdl3
```

The current binding links SDL3 and OpenGL by library name (`SDL3` and `GL`). The system linker must be able to find both libraries.

## 2. Unpack the project

```sh
unzip crystal_sdl3_gl_documented.zip
cd crystal_sdl3_gl_work/crystal_sdl3_gl
```

If you extracted the archive elsewhere, change to the directory containing `shard.yml`.

Install Shards dependencies:

```sh
shards install
```

The starter currently has no third-party Crystal shard dependencies, but this step is useful as the project grows.

## 3. Build and launch the demo

```sh
mkdir -p bin
crystal build src/demo.cr -o bin/demo
./bin/demo
```

For a debug build:

```sh
crystal build --debug src/demo.cr -o bin/demo
```

## 4. Create a game class

A game subclasses `CrystalSDL3GL::Game` and implements `update` and `draw`:

```crystal
require "./crystal_sdl3_gl"

include CrystalSDL3GL

class MovingSquare < Game
  def initialize
    @x = 100.0_f32
    @y = 100.0_f32
    @speed = 220.0_f32
  end

  def update(delta_time : Float64, input : Input)
    distance = @speed * delta_time.to_f32

    @x -= distance if input.down?(Key::A) || input.down?(Key::Left)
    @x += distance if input.down?(Key::D) || input.down?(Key::Right)
    @y -= distance if input.down?(Key::W) || input.down?(Key::Up)
    @y += distance if input.down?(Key::S) || input.down?(Key::Down)
  end

  def draw(renderer : Renderer)
    renderer.fill_rect(
      Rect.new(@x, @y, 64.0_f32, 64.0_f32),
      Color.rgb(80, 180, 255)
    )
  end
end

Engine.new(MovingSquare.new).run
```

Save as `src/my_game.cr` and build with `crystal build src/my_game.cr -o bin/my_game`.

## 5. Configure the window

```crystal
config = CrystalSDL3GL::Config.new(
  title: "My Crystal Game",
  width: 1280,
  height: 720,
  resizable: true,
  vsync: true,
  clear_color: CrystalSDL3GL::Color.rgb(20, 24, 34)
)

CrystalSDL3GL::Engine.new(MyGame.new, config).run
```

`width` and `height` are requested window dimensions. Rendering uses drawable pixel dimensions reported by SDL, which may differ on high-DPI displays.

## 6. Controls and coordinates

The current input layer exposes `A`, `D`, `S`, `W`, `Escape`, `Space`, `Right`, `Left`, `Down`, and `Up` through the `Key` enum.

The renderer uses a top-left origin: `(0, 0)` is the top-left corner, X increases right, and Y increases down. Rectangle dimensions are in drawable pixels.

## Frame timing

`delta_time` is measured in seconds as a `Float64`. Multiply movement speed by delta time to make motion independent of frame rate:

```crystal
@x += @speed * delta_time.to_f32
```

The engine caps unusually large frame deltas at 0.1 seconds. This is not a fixed-timestep physics loop.
