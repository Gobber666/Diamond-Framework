module CrystalSDL3GL
  struct Color
    getter r : Float32
    getter g : Float32
    getter b : Float32
    getter a : Float32

    def initialize(@r : Float32, @g : Float32, @b : Float32, @a : Float32 = 1.0_f32)
    end

    def self.rgb(r : UInt8, g : UInt8, b : UInt8, a : UInt8 = 255_u8) : Color
      Color.new(r.to_f32 / 255.0_f32, g.to_f32 / 255.0_f32, b.to_f32 / 255.0_f32, a.to_f32 / 255.0_f32)
    end

    BLACK = Color.new(0.0_f32, 0.0_f32, 0.0_f32)
    WHITE = Color.new(1.0_f32, 1.0_f32, 1.0_f32)
  end

  struct Rect
    property x : Float32
    property y : Float32
    property width : Float32
    property height : Float32

    def initialize(@x : Float32, @y : Float32, @width : Float32, @height : Float32)
    end
  end

  struct Vec2
    property x : Float32
    property y : Float32

    def initialize(@x : Float32 = 0.0_f32, @y : Float32 = 0.0_f32)
    end
  end
end
