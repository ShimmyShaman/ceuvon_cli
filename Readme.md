# ceuvon

Odin game with [The Forge](https://codeberg.org/The-Forge/The-Forge) as the renderer, behind a narrow C-compatible interface. The long-term goal is a 3D video game.

Models are authored inMixar and rigged with Mixie's built-in agent or with LLM AI and Animation is built by LLM-AI and keyed by hand in the NLA Editor Blender, and then exported as GLB, and processed into runtime assets.

The art style is stylized naturalistic RTS and Third-Person RPG with a medieval manuscript-inspired painterly sensibility, rendered with PBR materials, directional sunlight, ambient/AO, and approximated global illumination. The priority is a bright, readable battlefield that still feels material-rich and atmospheric rather than either pure cartoon or full photorealism.

The sibling server repo lives at `..\srv` (`C:\dev\ceuvon\srv`). Shared Odin packages (`logging`, `utility`) live at the dual-repo parent `C:\dev\ceuvon` — not inside either `.git`. Builds pass `-collection:shared=..` (see `ols.json`).

Quick mock play from the parent folder: `..\play-ceuvon.bat` (builds if needed, then starts `ceuvon_srv.exe` + `ceuvon.exe`).

## Lobby mock identity

After **Begin**, the client authenticates with a mock platform alias and shows the lobby character list (concept v4): name, `TYPE:`, `INFO:`, plus a selectable **CREATE NEW** row (hidden at the server 12-character cap). Select the create row, then press the button.

```text
py -3 build.py --mock-id=adam
py -3 build.py --mock-id=bea --mock-proof=ceuvon-mock
```

Defaults: `--mock-id=player`, `--mock-proof=ceuvon-mock` (must match the server). The UDP `session.id` file remains a connection lease only.

## Stack

Odin owns the game and submits a frame. The Forge owns the device, shaders, passes, and presentation. The public Forge 1.64 tree is the PC / DirectX 12 runtime, which is why DirectX 12 is the first graphics API.

| Need | Choice |
|---|---|
| Game language | Odin |
| Rendering framework | The Forge, behind a narrow C-compatible interface |
| Graphics API | DirectX 12 initially |
| Shaders | Forge Shading Language (FSL) |
| Rendering architecture | GPU-driven visibility rendering: hardware visibility buffer with GPU pre-skinning (TVB1) |
| Assets | Blender → glTF/GLB → processed runtime assets |
| Animation | GPU skinning, evaluating Ozz |
| Networking | Existing Odin UDP session |
| Audio | Existing miniaudio implementation |
| UI | Custom Odin UI logic with a Forge rendering backend |

Player screens stay a hand-rolled stack. Title, pause, settings, and the other menus are pushed and popped. One control has focus, and keyboard or gamepad moves that focus. Odin owns that logic. The Forge draws it.

## Rendering

The scene pass is a hardware visibility buffer with GPU pre-skinning.

Opaque and alpha-tested geometry go through that pass: buildings, terrain, alpha-tested trees, and units.

Animated units are GPU pre-skinned into the same pass. This stays the plan at a dozen units and at a thousand. Skinning cost grows with vertex count, so a thousand units is a later profile. The architecture stays the same.

Blended transparency is a small forward pass after the visibility shade, for fire, smoke, and banners. Full-screen order-independent transparency stays off unless a scene actually needs it.

The visibility pass is The-Forge:TVB1. TVB2 is outside this plan.

## Toolchain

Odin is installed at `C:\dev\Odin`. The Forge source is at `C:\dev\The-Forge`. `build.py` compiles the FSL shaders, links `ceuvon_render.dll` against the Forge DirectX 12 libraries, and copies the runtime DLLs into `bin/`.

The connect screen is a hardware visibility buffer. A rigid cube is drawn into the visibility target and shaded from the triangle id. Animated units will GPU pre-skin into that same vertex buffer before the visibility pass. The button and the timing text are built in Odin and drawn by The Forge after the shade. SDL3 still owns the window and input. The Forge owns the device, the passes, and presentation.
