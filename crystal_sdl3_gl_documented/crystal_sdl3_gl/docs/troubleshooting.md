# Troubleshooting

## `cannot find -lSDL3`

Install SDL3 and confirm the linker can see it:

```sh
sudo pacman -S sdl3
ldconfig -p | grep SDL3
```

## `cannot find -lGL`

Install Mesa's OpenGL libraries:

```sh
sudo pacman -S mesa
ldconfig -p | grep libGL
```

The current implementation directly links the Linux OpenGL library named `GL`.

## SDL window or GL context creation fails

Check that a working graphics driver is installed, the session has access to a display server (Wayland or X11), the GPU driver supports OpenGL 3.3 Core, and SDL3 is installed correctly. Run from a graphical desktop session unless display forwarding or a virtual display is configured.

## `pkg-config --modversion sdl3` fails

Check the package:

```sh
pacman -Q sdl3
```

If SDL3 is installed in a nonstandard prefix, ensure its `.pc` file is discoverable through `PKG_CONFIG_PATH`. `pkg-config` is an installation check; the current source uses direct linker annotations.

## Crystal type or FFI errors

Check your Crystal version and compare declarations with the SDL3 headers installed on your machine. Do not arbitrarily change pointer types or struct sizes: incorrect FFI declarations can cause crashes or memory corruption.

## Window opens but rectangles do not appear

Confirm `fill_rect` is called from `draw`, dimensions are positive, the rectangle overlaps the window, and color channels are valid. `Color.new` expects normalized floats from 0.0 to 1.0; `Color.rgb` accepts integer channels from 0 to 255.

## High-DPI sizing looks different

The renderer queries SDL drawable pixel dimensions, which can be larger than logical window dimensions. The starter does not yet expose a logical-coordinate scaling helper.

## Include when reporting a bug

Provide Crystal version, SDL3 version, OS and graphics driver, exact build command, complete error output, and a minimal reproducer.
