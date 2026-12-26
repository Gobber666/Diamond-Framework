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
  # OpenGL 3.3 shader and vertex-array entry points used by the lighting demo.
  fun glCreateShader(shader_type : UInt32) : UInt32
  fun glShaderSource(shader : UInt32, count : Int32, source : UInt8**, length : Int32*)
  fun glCompileShader(shader : UInt32)
  fun glGetShaderiv(shader : UInt32, pname : UInt32, params : Int32*)
  fun glGetShaderInfoLog(shader : UInt32, max_length : Int32, length : Int32*, info_log : UInt8*)
  fun glDeleteShader(shader : UInt32)
  fun glCreateProgram : UInt32
  fun glAttachShader(program : UInt32, shader : UInt32)
  fun glLinkProgram(program : UInt32)
  fun glGetProgramiv(program : UInt32, pname : UInt32, params : Int32*)
  fun glGetProgramInfoLog(program : UInt32, max_length : Int32, length : Int32*, info_log : UInt8*)
  fun glDeleteProgram(program : UInt32)
  fun glUseProgram(program : UInt32)
  fun glGetUniformLocation(program : UInt32, name : UInt8*) : Int32
  fun glUniform2f(location : Int32, v0 : Float32, v1 : Float32)
  fun glUniform1f(location : Int32, v0 : Float32)
  fun glGenVertexArrays(n : Int32, arrays : UInt32*)
  fun glBindVertexArray(array : UInt32)
  fun glDeleteVertexArrays(n : Int32, arrays : UInt32*)
  fun glDrawArrays(mode : UInt32, first : Int32, count : Int32)
end

module CrystalSDL3GL
  module GL
    SCISSOR_TEST = 0x0C11_u32
    COLOR_BUFFER_BIT = 0x00004000_u32
    VERTEX_SHADER = 0x8B31_u32
    FRAGMENT_SHADER = 0x8B30_u32
    COMPILE_STATUS = 0x8B81_u32
    LINK_STATUS = 0x8B82_u32
    INFO_LOG_LENGTH = 0x8B84_u32
    TRIANGLES = 0x0004_u32
  end
end

