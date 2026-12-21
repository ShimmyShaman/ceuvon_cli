#pragma once

#include <stdint.h>

/* Column-major 4x4, matching Odin's matrix layout and HLSL float4x4. */
/* GUI vertices match src/gui.odin: pixel position, then RGBA. */
/* Mesh vertices are world-space positions. Triangle records hold world normals and colors. */

typedef struct CeuvonGuiVertex
{
    float x, y;
    float r, g, b, a;
} CeuvonGuiVertex;

typedef struct CeuvonMeshVertex
{
    float x, y, z;
} CeuvonMeshVertex;

typedef struct CeuvonTriRecord
{
    float nx, ny, nz, nw;
    float r, g, b, a;
} CeuvonTriRecord;

#ifdef __cplusplus
extern "C"
{
#endif

__declspec(dllexport) int         ceuvon_render_init(void* hwnd, uint32_t width, uint32_t height);
__declspec(dllexport) void        ceuvon_render_shutdown(void);
__declspec(dllexport) const char* ceuvon_render_last_error(void);
__declspec(dllexport) int         ceuvon_render_frame(const float view_proj[16], const float model[16], const CeuvonMeshVertex* mesh_vertices,
                                                      uint32_t mesh_vertex_count, const uint16_t* mesh_indices, uint32_t mesh_index_count,
                                                      const CeuvonTriRecord* mesh_triangles, uint32_t mesh_triangle_count,
                                                      const CeuvonGuiVertex* gui_vertices, uint32_t gui_vertex_count, uint32_t width,
                                                      uint32_t height);

#ifdef __cplusplus
}
#endif
