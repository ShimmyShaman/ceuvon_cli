package main

import "core:c"

foreign import ceuvon_render "../native/ceuvon_render.lib"

@(default_calling_convention = "c")
foreign ceuvon_render {
	ceuvon_render_init       :: proc(hwnd: rawptr, width, height: u32) -> c.int ---
	ceuvon_render_shutdown   :: proc() ---
	ceuvon_render_last_error :: proc() -> cstring ---
	ceuvon_render_frame      :: proc(
		view_proj, model: [^]f32,
		mesh_vertices: [^]MeshVertex,
		mesh_vertex_count: u32,
		mesh_indices: [^]u16,
		mesh_index_count: u32,
		mesh_triangles: [^]TriRecord,
		mesh_triangle_count: u32,
		gui: [^]GUIVertex,
		gui_count, width, height: u32,
	) -> c.int ---
}
