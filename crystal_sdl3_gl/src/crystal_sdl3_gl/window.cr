module CrystalSDL3GL
  class Window
    getter handle : LibSDL3::Window
    getter context : LibSDL3::GLContext
    getter width : Int32
    getter height : Int32

    def initialize(title : String, @width : Int32, @height : Int32, resizable : Bool = true, vsync : Bool = true)
      raise "SDL_Init failed: #{SDL.error}" unless LibSDL3.SDL_Init(SDL::INIT_VIDEO)

      LibSDL3.SDL_GL_SetAttribute(SDL::GL_CONTEXT_MAJOR_VERSION, 3)
      LibSDL3.SDL_GL_SetAttribute(SDL::GL_CONTEXT_MINOR_VERSION, 3)
      LibSDL3.SDL_GL_SetAttribute(SDL::GL_CONTEXT_PROFILE_MASK, SDL::GL_CONTEXT_PROFILE_CORE)
      LibSDL3.SDL_GL_SetAttribute(SDL::GL_DOUBLEBUFFER, 1)

      flags = SDL::WINDOW_OPENGL
      flags |= SDL::WINDOW_RESIZABLE if resizable
      @handle = LibSDL3.SDL_CreateWindow(title.to_unsafe, @width, @height, flags)
      if @handle.null?
        LibSDL3.SDL_Quit
        raise "SDL_CreateWindow failed: #{SDL.error}"
      end

      @context = LibSDL3.SDL_GL_CreateContext(@handle)
      if @context.null?
        LibSDL3.SDL_DestroyWindow(@handle)
        LibSDL3.SDL_Quit
        raise "SDL_GL_CreateContext failed: #{SDL.error}"
      end

      LibSDL3.SDL_GL_SetSwapInterval(vsync ? 1 : 0)
    end

    def drawable_size : Tuple(Int32, Int32)
      w = 0
      h = 0
      LibSDL3.SDL_GetWindowSizeInPixels(@handle, pointerof(w), pointerof(h))
      {w, h}
    end

    def swap
      LibSDL3.SDL_GL_SwapWindow(@handle)
    end

    def close
      LibSDL3.SDL_GL_DestroyContext(@context)
      LibSDL3.SDL_DestroyWindow(@handle)
      LibSDL3.SDL_Quit
    end
  end
end
