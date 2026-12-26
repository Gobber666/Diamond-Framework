module CrystalSDL3GL
  # SDL scancode values are layout-independent physical key positions.
  enum Key
    A = 4
    D = 7
    S = 22
    W = 26
    Escape = 41
    Space = 44
    Right = 79
    Left = 80
    Down = 81
    Up = 82
  end

  class Input
    def initialize
      @keys = Pointer(UInt8).null
    end

    def refresh
      @keys = LibSDL3.SDL_GetKeyboardState(nil)
    end

    def down?(key : Key) : Bool
      return false if @keys.null?
      @keys[key.value] != 0
    end
  end
end
