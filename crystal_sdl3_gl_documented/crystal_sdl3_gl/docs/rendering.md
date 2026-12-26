# Rendering guide

## Current renderer

The current `Renderer` supports clearing the frame to a chosen color and drawing solid-color axis-aligned rectangles.

```crystal
def draw(renderer : Renderer)
  renderer.fill_rect(
    Rect.new(40.0_f32, 40.0_f32, 160.0_f32, 80.0_f32),
    Color.rgb(230, 90, 100)
  )
end
```

## Frame lifecycle

```text
begin_frame(clear_color)
    ↓
game.draw(renderer)
    ↓
present()
```

`begin_frame` queries the drawable pixel size, updates the OpenGL viewport, disables scissoring for the full-frame clear, clears the color buffer, and enables scissoring again.

`fill_rect` converts top-left-origin coordinates into OpenGL bottom-left-origin scissor coordinates, clips the rectangle to the drawable bounds, sets the clear color, and clears only that region.

## Important limitations

- Each rectangle changes the scissor box and clear color, then clears a region of the color buffer.
- There is no vertex buffer, index buffer, shader, texture, blending pipeline, or sprite batching.
- Alpha is passed to `glClearColor`; this does not composite a translucent rectangle over existing pixels. Treat rectangles as opaque drawing.
- Large numbers of rectangles will be inefficient.
- There is no camera, scaling abstraction, transform stack, or logical-resolution viewport.

## Coordinates

Origin is top-left; positive X points right; positive Y points down. Units are drawable pixels. Rectangles partly outside the window are clipped.

On high-DPI displays, drawable pixel dimensions can be larger than logical window dimensions. The starter does not yet provide a logical-to-drawable coordinate conversion helper.

## Planned renderer evolution

A fuller renderer should add OpenGL function loading through `SDL_GL_GetProcAddress`, shader compilation, VAO/VBO management, an orthographic projection, texture upload, sprite batching, alpha blending, and camera/transform support. These features are not implemented yet.
