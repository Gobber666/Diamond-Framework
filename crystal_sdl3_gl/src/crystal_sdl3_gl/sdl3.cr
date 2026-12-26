# Minimal SDL3 C bindings. SDL_Event is deliberately padded to SDL3's
# documented 128-byte ABI size; this starter only reads its leading type.
@[Link("SDL3")]
lib LibSDL3
  alias Window = Void*
  alias GLContext = Void*

  struct Event
    type : UInt32
    padding : StaticArray(UInt8, 124)
  end

  fun SDL_Init(flags : UInt32) : Bool
  fun SDL_Quit
  fun SDL_GetError : UInt8*
  fun SDL_CreateWindow(title : UInt8*, w : Int32, h : Int32, flags : UInt64) : Window
  fun SDL_DestroyWindow(window : Window)
  fun SDL_PollEvent(event : Event*) : Bool
  fun SDL_GetKeyboardState(numkeys : Int32*) : UInt8*
  fun SDL_GetWindowSizeInPixels(window : Window, w : Int32*, h : Int32*) : Bool
  fun SDL_GL_SetAttribute(attr : Int32, value : Int32) : Bool
  fun SDL_GL_CreateContext(window : Window) : GLContext
  fun SDL_GL_DestroyContext(context : GLContext) : Bool
  fun SDL_GL_SetSwapInterval(interval : Int32) : Bool
  fun SDL_GL_SwapWindow(window : Window) : Bool
  fun SDL_GetTicks : UInt64
end

module CrystalSDL3GL
  module SDL
    INIT_VIDEO = 0x00000020_u32
    WINDOW_OPENGL = 0x00000002_u64
    WINDOW_RESIZABLE = 0x00000020_u64
    EVENT_QUIT = 0x00000100_u32

    GL_CONTEXT_MAJOR_VERSION = 17
    GL_CONTEXT_MINOR_VERSION = 18
    GL_CONTEXT_PROFILE_MASK = 21
    GL_CONTEXT_PROFILE_CORE = 1
    GL_DOUBLEBUFFER = 5

    def self.error : String
      ptr = LibSDL3.SDL_GetError
      ptr.null? ? "Unknown SDL3 error" : String.new(ptr)
    end
  end
end
