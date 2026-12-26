require "./crystal_sdl3_gl"

# A compact OpenGL 3.3 demo: a ray-marched sphere lit by animated point lights.
# The full-screen triangle is generated from gl_VertexID, so no VBO is needed.
class ShaderLightingDemo
  VERTEX_SHADER = <<-GLSL
    #version 330 core
    out vec2 uv;
    void main() {
      vec2 p = vec2((gl_VertexID << 1) & 2, gl_VertexID & 2);
      uv = p;
      gl_Position = vec4(p * 2.0 - 1.0, 0.0, 1.0);
    }
    GLSL

  FRAGMENT_SHADER = <<-GLSL
    #version 330 core
    in vec2 uv;
    out vec4 fragColor;
    uniform vec2 u_resolution;
    uniform float u_time;

    vec3 background(vec2 p) {
      float glow = exp(-5.0 * length(p - vec2(0.0, -0.15)));
      return mix(vec3(0.012, 0.018, 0.035), vec3(0.035, 0.065, 0.11), glow * 0.7);
    }

    void main() {
      vec2 p = (gl_FragCoord.xy - 0.5 * u_resolution) / u_resolution.y;
      vec3 ro = vec3(0.0, 0.0, 3.0);
      vec3 rd = normalize(vec3(p, -1.8));
      vec3 color = background(p);

      // Ray/sphere intersection: sphere center at the origin, radius 1.
      float b = dot(ro, rd);
      float c = dot(ro, ro) - 1.0;
      float h = b * b - c;
      if (h >= 0.0) {
        float t = -b - sqrt(h);
        vec3 hit = ro + rd * t;
        vec3 n = normalize(hit);
        vec3 viewDir = normalize(ro - hit);

        vec3 lightA = vec3(2.0 * cos(u_time * 0.8), 1.5, 2.0 * sin(u_time * 0.8));
        vec3 lightB = vec3(-2.0, 0.7 * sin(u_time * 1.1), 1.4);

        // Ambient + attenuated Lambert diffuse + Blinn-Phong specular.
        vec3 ambient = vec3(0.035, 0.045, 0.07);
        vec3 base = vec3(0.12, 0.48, 0.82);
        vec3 lighting = ambient;
        for (int i = 0; i < 2; ++i) {
          vec3 lightPos = (i == 0) ? lightA : lightB;
          vec3 lightColor = (i == 0) ? vec3(1.0, 0.58, 0.28) : vec3(0.22, 0.48, 1.0);
          vec3 toLight = lightPos - hit;
          float dist = length(toLight);
          vec3 l = toLight / dist;
          float attenuation = 1.0 / (1.0 + 0.16 * dist + 0.08 * dist * dist);
          float diffuse = max(dot(n, l), 0.0);
          vec3 halfDir = normalize(l + viewDir);
          float specular = pow(max(dot(n, halfDir), 0.0), 64.0);
          lighting += lightColor * attenuation * (diffuse * 1.25 + specular * 1.1);
        }

        // Subtle rim light makes the silhouette easier to read.
        float rim = pow(1.0 - max(dot(n, viewDir), 0.0), 3.0);
        color = base * lighting + vec3(0.12, 0.42, 0.8) * rim * 0.65;
        color = color / (color + vec3(1.0));
        color = pow(color, vec3(1.0 / 2.2));
      }

      // Small screen-space vignette.
      float vignette = 1.0 - 0.22 * dot(p, p);
      fragColor = vec4(color * vignette, 1.0);
    }
    GLSL

  @program : UInt32
  @vao : UInt32
  @resolution_location : Int32
  @time_location : Int32
  @elapsed : Float32

  def initialize
    @program = create_program
    @vao = 0_u32
    LibGL.glGenVertexArrays(1, pointerof(@vao))
    LibGL.glBindVertexArray(@vao)
    @resolution_location = LibGL.glGetUniformLocation(@program, "u_resolution".to_unsafe)
    @time_location = LibGL.glGetUniformLocation(@program, "u_time".to_unsafe)
    @elapsed = 0.0_f32
  end

  def update(delta_time : Float64)
    @elapsed += delta_time.to_f32
  end

  def draw(width : Int32, height : Int32)
    LibGL.glDisable(CrystalSDL3GL::GL::SCISSOR_TEST)
    LibGL.glUseProgram(@program)
    LibGL.glUniform2f(@resolution_location, width.to_f32, height.to_f32)
    LibGL.glUniform1f(@time_location, @elapsed)
    LibGL.glBindVertexArray(@vao)
    LibGL.glDrawArrays(CrystalSDL3GL::GL::TRIANGLES, 0, 3)
  end

  def close
    LibGL.glDeleteVertexArrays(1, pointerof(@vao))
    LibGL.glDeleteProgram(@program)
  end

  private def create_program : UInt32
    vertex = compile_shader(CrystalSDL3GL::GL::VERTEX_SHADER, VERTEX_SHADER)
    fragment = compile_shader(CrystalSDL3GL::GL::FRAGMENT_SHADER, FRAGMENT_SHADER)
    program = LibGL.glCreateProgram
    LibGL.glAttachShader(program, vertex)
    LibGL.glAttachShader(program, fragment)
    LibGL.glLinkProgram(program)

    status = 0
    LibGL.glGetProgramiv(program, CrystalSDL3GL::GL::LINK_STATUS, pointerof(status))
    unless status == 1
      length = 0
      LibGL.glGetProgramiv(program, CrystalSDL3GL::GL::INFO_LOG_LENGTH, pointerof(length))
      log = Bytes.new({length, 1}.max)
      LibGL.glGetProgramInfoLog(program, log.size, nil, log.to_unsafe)
      raise "OpenGL program link failed:\n#{String.new(log.to_unsafe)}"
    end

    LibGL.glDeleteShader(vertex)
    LibGL.glDeleteShader(fragment)
    program
  end

  private def compile_shader(kind : UInt32, source : String) : UInt32
    shader = LibGL.glCreateShader(kind)
    source_pointer = source.to_unsafe
    source_array = pointerof(source_pointer)
    LibGL.glShaderSource(shader, 1, source_array, nil)
    LibGL.glCompileShader(shader)

    status = 0
    LibGL.glGetShaderiv(shader, CrystalSDL3GL::GL::COMPILE_STATUS, pointerof(status))
    unless status == 1
      length = 0
      LibGL.glGetShaderiv(shader, CrystalSDL3GL::GL::INFO_LOG_LENGTH, pointerof(length))
      log = Bytes.new({length, 1}.max)
      LibGL.glGetShaderInfoLog(shader, log.size, nil, log.to_unsafe)
      raise "OpenGL shader compilation failed:\n#{String.new(log.to_unsafe)}"
    end
    shader
  end
end

# Minimal SDL3 loop so the example exercises the shader pipeline directly,
# without changing the framework's existing solid-rectangle Renderer API.
module CrystalSDL3GL
  class ShaderDemoApp
    def run
      window : Window? = nil
      demo : ShaderLightingDemo? = nil
      begin
        window = Window.new("CrystalSDL3GL - Shaders & Lighting", 960, 600, true, true)
        demo = ShaderLightingDemo.new
        active_window = window.not_nil!
        active_demo = demo.not_nil!
        previous = LibSDL3.SDL_GetTicks
        event = LibSDL3::Event.new
        running = true
  
        while running
          while LibSDL3.SDL_PollEvent(pointerof(event))
            running = false if event.type == SDL::EVENT_QUIT
          end
          input = Input.new
          input.refresh
          running = false if input.down?(Key::Escape)
  
          now = LibSDL3.SDL_GetTicks
          delta = (now - previous).to_f64 / 1000.0
          previous = now
          delta = 0.1 if delta > 0.1
          active_demo.update(delta)
  
          width, height = active_window.drawable_size
          LibGL.glViewport(0, 0, width, height)
          LibGL.glClearColor(0.008_f32, 0.012_f32, 0.025_f32, 1.0_f32)
          LibGL.glClear(CrystalSDL3GL::GL::COLOR_BUFFER_BIT)
          active_demo.draw(width, height)
          active_window.swap
        end
      ensure
        demo.try(&.close)
        window.try(&.close)
      end
    end
  end
end

CrystalSDL3GL::ShaderDemoApp.new.run
