module CrystalSDL3GL
  class Renderer
    getter width : Int32
    getter height : Int32

    def initialize(@window : Window)
      @width, @height = @window.drawable_size
      LibGL.glViewport(0, 0, @width, @height)
      LibGL.glEnable(GL::SCISSOR_TEST)
    end

    def begin_frame(clear_color : Color = Color::BLACK)
      @width, @height = @window.drawable_size
      LibGL.glViewport(0, 0, @width, @height)
      LibGL.glDisable(GL::SCISSOR_TEST)
      set_clear_color(clear_color)
      LibGL.glClear(GL::COLOR_BUFFER_BIT)
      LibGL.glEnable(GL::SCISSOR_TEST)
    end

    # Draws a solid rectangle in top-left-origin pixel coordinates.
    # This is a simple starter primitive; it is not a textured sprite renderer.
    def fill_rect(rect : Rect, color : Color)
      x = rect.x.to_i
      y = @height - (rect.y + rect.height).to_i
      w = rect.width.to_i
      h = rect.height.to_i
      return if w <= 0 || h <= 0

      x0 = {x, 0}.max
      y0 = {y, 0}.max
      x1 = {x + w, @width}.min
      y1 = {y + h, @height}.min
      return if x1 <= x0 || y1 <= y0

      LibGL.glScissor(x0, y0, x1 - x0, y1 - y0)
      set_clear_color(color)
      LibGL.glClear(GL::COLOR_BUFFER_BIT)
    end

    def present
      @window.swap
    end

    private def set_clear_color(color : Color)
      LibGL.glClearColor(color.r, color.g, color.b, color.a)
    end
  end
end
