module CrystalSDL3GL
  struct Config
    property title : String
    property width : Int32
    property height : Int32
    property resizable : Bool
    property vsync : Bool
    property clear_color : Color

    def initialize(@title : String = "CrystalSDL3GL",
                   @width : Int32 = 960,
                   @height : Int32 = 540,
                   @resizable : Bool = true,
                   @vsync : Bool = true,
                   @clear_color : Color = Color.rgb(18, 20, 28))
    end
  end

  abstract class Game
    abstract def update(delta_time : Float64, input : Input)
    abstract def draw(renderer : Renderer)
  end

  class Engine
    getter window : Window
    getter renderer : Renderer
    getter input : Input

    def initialize(@game : Game, config : Config = Config.new)
      @window = Window.new(config.title, config.width, config.height, config.resizable, config.vsync)
      @renderer = Renderer.new(@window)
      @input = Input.new
      @clear_color = config.clear_color
      @running = true
    end

    def run
      previous = LibSDL3.SDL_GetTicks
      event = LibSDL3::Event.new

      while @running
        while LibSDL3.SDL_PollEvent(pointerof(event))
          @running = false if event.type == SDL::EVENT_QUIT
        end

        @input.refresh
        @running = false if @input.down?(Key::Escape)

        now = LibSDL3.SDL_GetTicks
        delta = (now - previous).to_f64 / 1000.0
        previous = now
        delta = 0.1 if delta > 0.1

        @game.update(delta, @input)
        @renderer.begin_frame(@clear_color)
        @game.draw(@renderer)
        @renderer.present
      end
    ensure
      @window.close
    end
  end
end
