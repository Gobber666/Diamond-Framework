# OpenGL 1.1 entry points used by this starter renderer.
# The framework requests a 3.3 Core context, but only uses core-compatible
# viewport/scissor/clear operations. Later GL features should be loaded via
# SDL_GL_GetProcAddress for cross-platform portability.
@[Link("GL")]
lib LibGL
  fun glViewport(x : Int32, y : Int32, width : Int32, height : Int32)
  fun glEnable(cap : UInt32)
  fun glDisable(cap : UInt32)
  fun glScissor(x : Int32, y : Int32, width : Int32, height : Int32)
  fun glClearColor(red : Float32, green : Float32, blue : Float32, alpha : Float32)
  fun glClear(mask : UInt32)
end

module CrystalSDL3GL
  module GL
    SCISSOR_TEST = 0x0C11_u32
    COLOR_BUFFER_BIT = 0x00004000_u32
  end
end
