# Examples

See [Pong demo](pong-demo.md) for a complete two-player game example.

## Shader lighting

Run `crystal build src/shader_lighting_demo.cr -o bin/shader_lighting` and then
`./bin/shader_lighting`. The example compiles GLSL 330 vertex/fragment shaders,
creates a shader program, updates resolution/time uniforms, and draws a
full-screen triangle. Its fragment shader intersects a sphere and applies
ambient, diffuse, specular, attenuated point-light, and rim lighting. Press
Escape to quit.
