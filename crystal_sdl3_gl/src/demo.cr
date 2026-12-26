require "./crystal_sdl3_gl"

class DemoGame < CrystalSDL3GL::Game
  include CrystalSDL3GL

  def initialize
    @position = Vec2.new(100.0_f32, 100.0_f32)
    @speed = 240.0_f32
  end

  def update(delta_time : Float64, input : Input)
    amount = @speed * delta_time.to_f32
    @position.x -= amount if input.down?(Key::A) || input.down?(Key::Left)
    @position.x += amount if input.down?(Key::D) || input.down?(Key::Right)
    @position.y -= amount if input.down?(Key::W) || input.down?(Key::Up)
    @position.y += amount if input.down?(Key::S) || input.down?(Key::Down)
  end

  def draw(renderer : Renderer)
    renderer.fill_rect(
      Rect.new(@position.x, @position.y, 80.0_f32, 80.0_f32),
      Color.rgb(70, 190, 255)
    )
    renderer.fill_rect(
      Rect.new(24.0_f32, 24.0_f32, 160.0_f32, 8.0_f32),
      Color.rgb(255, 190, 70)
    )
  end
end

config = CrystalSDL3GL::Config.new(
  title: "CrystalSDL3GL - OpenGL starter",
  width: 960,
  height: 540
)
CrystalSDL3GL::Engine.new(DemoGame.new, config).run
