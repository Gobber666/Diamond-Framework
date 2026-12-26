# Examples

All examples use the current framework API.

## Draw a rectangle

```crystal
def draw(renderer : CrystalSDL3GL::Renderer)
  renderer.fill_rect(
    CrystalSDL3GL::Rect.new(32.0_f32, 32.0_f32, 128.0_f32, 72.0_f32),
    CrystalSDL3GL::Color.rgb(220, 80, 90)
  )
end
```

## Move an object with keyboard input

```crystal
include CrystalSDL3GL

class PlayerDemo < Game
  def initialize
    @position = Vec2.new(100.0_f32, 100.0_f32)
    @speed = 200.0_f32
  end

  def update(delta_time : Float64, input : Input)
    step = @speed * delta_time.to_f32
    @position.x -= step if input.down?(Key::Left)
    @position.x += step if input.down?(Key::Right)
    @position.y -= step if input.down?(Key::Up)
    @position.y += step if input.down?(Key::Down)
  end

  def draw(renderer : Renderer)
    renderer.fill_rect(
      Rect.new(@position.x, @position.y, 40.0_f32, 40.0_f32),
      Color.rgb(80, 180, 255)
    )
  end
end
```

## Use a custom background

```crystal
config = CrystalSDL3GL::Config.new(
  title: "Night Scene",
  width: 800,
  height: 600,
  clear_color: CrystalSDL3GL::Color.rgb(12, 16, 32)
)

CrystalSDL3GL::Engine.new(PlayerDemo.new, config).run
```

## Draw a playfield

```crystal
def draw(renderer : CrystalSDL3GL::Renderer)
  renderer.fill_rect(Rect.new(20_f32, 20_f32, 760_f32, 4_f32), CrystalSDL3GL::Color::WHITE)
  renderer.fill_rect(Rect.new(20_f32, 576_f32, 760_f32, 4_f32), CrystalSDL3GL::Color::WHITE)
  renderer.fill_rect(Rect.new(398_f32, 20_f32, 4_f32, 560_f32), CrystalSDL3GL::Color.rgb(90, 100, 120))
end
```

The current renderer treats each rectangle as an opaque solid region. It does not support translucent overlays, sprites, or text.
