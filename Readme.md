# ceuvon

Odin application using SDL3. The long-term goal is a 3D application that imports models created in Blender (GLB, glTF, and later FBX).

Models are made in Mixar and rigged with Mixie's built-in agent or with Mixamo. Animation is keyed by hand in the NLA editor, or driven by Grok Build through the Blender MCP bridge.

## Toolchain

Odin is installed at `C:\dev\Odin`.

The Vulkan SDK is installed at `C:\dev\VulkanSDK`. Shaders are compiled with `glslc`, which is already built at `C:\dev\VulkanSDK\Bin\glslc.exe`.

## Recommended stack

Rendering stays on Odin and SDL3. `sdl.Renderer` is the 2D API and is replaced by the SDL3 GPU API. Blender models are imported as glTF 2.0, preferably GLB, through `vendor:cgltf`. FBX is optional and comes later.

| Need | Choice |
|---|---|
| Graphics | SDL3 GPU API (`sdl.CreateGPUDevice` and related calls, already in `vendor:sdl3`). Runs on Direct3D 12, Vulkan, or Metal. |
| Shaders | GLSL, compiled to SPIR-V with `glslc` from the Vulkan SDK (`C:\dev\VulkanSDK\Bin\glslc.exe`). |
| Math | `core:math/linalg` (built in): matrices, quaternions, perspective, and look-at. |
| glTF / GLB loading | `vendor:cgltf` (built in). |
| Textures | SDL3_image (already in `bin/`) or `vendor:stb/image`. |
| FBX (later) | [ufbx](https://github.com/ufbx/ufbx), a single C file called from Odin. |
| Player UI | Hand-rolled screen stack, drawn with the SDL3 GPU API. Title, pause, settings, and other menus the player sees are pushed and popped. One control has focus, and keyboard or gamepad moves that focus. |
| Debug UI | [odin-imgui](https://gitlab.com/L-4/odin-imgui) (Dear ImGui), with an SDL3 / SDL GPU backend. Inspectors and live tweaking only. |
| GPU debugging | [RenderDoc](https://renderdoc.org/). |
| Later extras | [meshoptimizer](https://github.com/zeux/meshoptimizer) for mesh optimisation, and [Jolt Physics](https://github.com/jrouwe/JoltPhysics) through its C bindings if physics is needed. |

GLB is the preferred import format: one file holding meshes, materials, textures, and animations. For models made in Blender, exporting GLB is simpler and more reliable than FBX. FBX is a fallback for third-party assets.
