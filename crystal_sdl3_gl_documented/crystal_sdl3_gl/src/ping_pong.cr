require "./crystal_sdl3_gl"
include CrystalSDL3GL

class PingPong < Game
  # Explicit state types keep Crystal's compiler from having to infer
  # instance-variable types from expressions in initialize.
  @left_y : Float32
  @right_y : Float32

  @ball_x : Float32
  @ball_y : Float32
  @ball_vx : Float32
  @ball_vy : Float32

  @left_score : Int32
  @right_score : Int32
  @winner : Int32

  @serve_dir : Float32
  WIDTH = 960.0_f32
  HEIGHT = 540.0_f32
  PW = 16.0_f32
  PH = 104.0_f32
  BS = 16.0_f32
  PADDLE_SPEED = 390.0_f32
  BALL_SPEED = 340.0_f32
  TARGET_SCORE = 5

  DIGITS = [
    [true, true, true, true, true, true, false],
    [false, true, true, false, false, false, false],
    [true, true, false, true, true, false, true],
    [true, true, true, true, false, false, true],
    [false, true, true, false, false, true, true],
    [true, false, true, true, false, true, true],
  ]

  def initialize
    @left_y = (HEIGHT - PH) / 2.0_f32
    @right_y = @left_y
    @ball_x = (WIDTH - BS) / 2.0_f32
    @ball_y = (HEIGHT - BS) / 2.0_f32
    @ball_vx = BALL_SPEED
    @ball_vy = 119.0_f32
    @left_score = 0
    @right_score = 0
    @winner = 0
    @serve_dir = 1.0_f32
  end

  def update(delta_time : Float64, input : Input)
    return unless @winner == 0
    dt = delta_time.to_f32
    step = PADDLE_SPEED * dt
    @left_y -= step if input.down?(Key::W)
    @left_y += step if input.down?(Key::S)
    @right_y -= step if input.down?(Key::Up)
    @right_y += step if input.down?(Key::Down)
    @left_y = @left_y.clamp(0.0_f32, HEIGHT - PH)
    @right_y = @right_y.clamp(0.0_f32, HEIGHT - PH)

    @ball_x += @ball_vx * dt
    @ball_y += @ball_vy * dt
    if @ball_y <= 0.0_f32
      @ball_y = 0.0_f32
      @ball_vy = @ball_vy.abs
    elsif @ball_y + BS >= HEIGHT
      @ball_y = HEIGHT - BS
      @ball_vy = -@ball_vy.abs
    end

    left_x = 34.0_f32
    right_x = WIDTH - 34.0_f32 - PW
    if @ball_vx < 0.0_f32 && hit_paddle?(left_x, @left_y)
      @ball_x = left_x + PW
      bounce(@left_y)
    elsif @ball_vx > 0.0_f32 && hit_paddle?(right_x, @right_y)
      @ball_x = right_x - BS
      bounce(@right_y)
    end

    if @ball_x + BS < 0.0_f32
      @right_score += 1
      @serve_dir = -1.0_f32
      reset_ball
    elsif @ball_x > WIDTH
      @left_score += 1
      @serve_dir = 1.0_f32
      reset_ball
    end
    @winner = 1 if @left_score >= TARGET_SCORE
    @winner = 2 if @right_score >= TARGET_SCORE
  end

  def draw(renderer : Renderer)
    y = 12.0_f32
    while y < HEIGHT
      renderer.fill_rect(Rect.new(478.0_f32, y, 4.0_f32, 18.0_f32), Color.rgb(65, 75, 95))
      y += 34.0_f32
    end

    renderer.fill_rect(Rect.new(34.0_f32, @left_y, PW, PH), Color.rgb(80, 190, 255))
    renderer.fill_rect(Rect.new(WIDTH - 34.0_f32 - PW, @right_y, PW, PH), Color.rgb(255, 170, 80))
    renderer.fill_rect(Rect.new(@ball_x, @ball_y, BS, BS), Color::WHITE) if @winner == 0

    draw_digit(renderer, @left_score, 420.0_f32, Color.rgb(80, 190, 255))
    draw_digit(renderer, @right_score, 520.0_f32, Color.rgb(255, 170, 80))

    if @winner != 0
      c = @winner == 1 ? Color.rgb(80, 190, 255) : Color.rgb(255, 170, 80)
      renderer.fill_rect(Rect.new(330.0_f32, 245.0_f32, 300.0_f32, 14.0_f32), c)
      renderer.fill_rect(Rect.new(390.0_f32, 275.0_f32, 180.0_f32, 8.0_f32), Color::WHITE)
      renderer.fill_rect(Rect.new(410.0_f32, 300.0_f32, 140.0_f32, 6.0_f32), c)
    end
  end

  private def hit_paddle?(px : Float32, py : Float32) : Bool
    @ball_x < px + PW && @ball_x + BS > px &&
      @ball_y < py + PH && @ball_y + BS > py
  end

  private def bounce(py : Float32)
    center = py + PH / 2.0_f32
    ball_center = @ball_y + BS / 2.0_f32
    offset = ((ball_center - center) / (PH / 2.0_f32)).clamp(-1.0_f32, 1.0_f32)
    direction = @ball_vx < 0.0_f32 ? 1.0_f32 : -1.0_f32
    @ball_vx = direction * (@ball_vx.abs * 1.04_f32).clamp(BALL_SPEED, 620.0_f32)
    @ball_vy = offset * 430.0_f32
  end

  private def reset_ball
    @ball_x = (WIDTH - BS) / 2.0_f32
    @ball_y = (HEIGHT - BS) / 2.0_f32
    @ball_vx = BALL_SPEED * @serve_dir
    @ball_vy = Random.rand(2) == 0 ? -119.0_f32 : 119.0_f32
  end

  private def draw_digit(renderer : Renderer, value : Int32, x : Float32, color : Color)
    seg = DIGITS[value.clamp(0, 5)]
    w = 28.0_f32
    t = 8.0_f32
    h = 44.0_f32
    renderer.fill_rect(Rect.new(x, 38.0_f32, w, t), color) if seg[0]
    renderer.fill_rect(Rect.new(x + w, 38.0_f32, t, h), color) if seg[1]
    renderer.fill_rect(Rect.new(x + w, 90.0_f32, t, h), color) if seg[2]
    renderer.fill_rect(Rect.new(x, 134.0_f32, w, t), color) if seg[3]
    renderer.fill_rect(Rect.new(x - t, 90.0_f32, t, h), color) if seg[4]
    renderer.fill_rect(Rect.new(x - t, 38.0_f32, t, h), color) if seg[5]
    renderer.fill_rect(Rect.new(x, 86.0_f32, w, t), color) if seg[6]
  end
end

config = Config.new(
  title: "CrystalSDL3GL - Pong",
  width: 960,
  height: 540,
  resizable: false,
  vsync: true,
  clear_color: Color.rgb(14, 17, 26)
)
Engine.new(PingPong.new, config).run
