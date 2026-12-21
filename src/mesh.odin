package main

import la "core:math/linalg"

MESH_MAX_VERTICES :: 16384
MESH_MAX_INDICES :: 24576
MESH_MAX_TRIANGLES :: 8192

MeshVertex :: struct {
	position: [3]f32,
}

#assert(size_of(MeshVertex) == 12)

TriRecord :: struct {
	normal: [4]f32,
	color:  [4]f32,
}

#assert(size_of(TriRecord) == 32)

Mesh :: struct {
	vertices:  [dynamic]MeshVertex,
	indices:   [dynamic]u16,
	triangles: [dynamic]TriRecord,
}

mesh_init :: proc(mesh: ^Mesh) {
	mesh.vertices = make([dynamic]MeshVertex, 0, 1024)
	mesh.indices = make([dynamic]u16, 0, 1536)
	mesh.triangles = make([dynamic]TriRecord, 0, 512)
}

mesh_destroy :: proc(mesh: ^Mesh) {
	delete(mesh.vertices)
	delete(mesh.indices)
	delete(mesh.triangles)
	mesh^ = {}
}

mesh_clear :: proc(mesh: ^Mesh) {
	clear(&mesh.vertices)
	clear(&mesh.indices)
	clear(&mesh.triangles)
}

mesh_add_box :: proc(mesh: ^Mesh, center, size: [3]f32, color: [3]f32) {
	half := size * 0.5
	minv := center - half
	maxv := center + half
	corners := [8][3]f32{
		{minv.x, minv.y, minv.z},
		{maxv.x, minv.y, minv.z},
		{maxv.x, maxv.y, minv.z},
		{minv.x, maxv.y, minv.z},
		{minv.x, minv.y, maxv.z},
		{maxv.x, minv.y, maxv.z},
		{maxv.x, maxv.y, maxv.z},
		{minv.x, maxv.y, maxv.z},
	}
	quads := [6][4]int{
		{4, 5, 6, 7},
		{0, 3, 2, 1},
		{5, 1, 2, 6},
		{0, 4, 7, 3},
		{7, 6, 2, 3},
		{0, 1, 5, 4},
	}
	normals := [6][3]f32{
		{0, 0, 1},
		{0, 0, -1},
		{1, 0, 0},
		{-1, 0, 0},
		{0, 1, 0},
		{0, -1, 0},
	}
	for face in 0 ..< 6 {
		mesh_add_face(mesh, corners, quads[face], normals[face], color)
	}
}

mesh_add_transformed_box :: proc(mesh: ^Mesh, model: la.Matrix4f32, center, size: [3]f32, color: [3]f32) {
	half := size * 0.5
	minv := center - half
	maxv := center + half
	local := [8][3]f32{
		{minv.x, minv.y, minv.z},
		{maxv.x, minv.y, minv.z},
		{maxv.x, maxv.y, minv.z},
		{minv.x, maxv.y, minv.z},
		{minv.x, minv.y, maxv.z},
		{maxv.x, minv.y, maxv.z},
		{maxv.x, maxv.y, maxv.z},
		{minv.x, maxv.y, maxv.z},
	}
	corners: [8][3]f32
	for i in 0 ..< 8 {
		p := model * [4]f32{local[i].x, local[i].y, local[i].z, 1}
		corners[i] = {p.x, p.y, p.z}
	}
	quads := [6][4]int{
		{4, 5, 6, 7},
		{0, 3, 2, 1},
		{5, 1, 2, 6},
		{0, 4, 7, 3},
		{7, 6, 2, 3},
		{0, 1, 5, 4},
	}
	for face in 0 ..< 6 {
		a := corners[quads[face][0]]
		b := corners[quads[face][1]]
		c := corners[quads[face][2]]
		n := la.normalize(la.cross(b - a, c - a))
		mesh_add_face(mesh, corners, quads[face], n, color)
	}
}

@(private = "file")
mesh_add_face :: proc(mesh: ^Mesh, corners: [8][3]f32, quad: [4]int, normal: [3]f32, color: [3]f32) {
	if len(mesh.vertices) + 4 > MESH_MAX_VERTICES || len(mesh.indices) + 6 > MESH_MAX_INDICES || len(mesh.triangles) + 2 > MESH_MAX_TRIANGLES {
		return
	}
	base := u16(len(mesh.vertices))
	for i in 0 ..< 4 {
		append(&mesh.vertices, MeshVertex{position = corners[quad[i]]})
	}
	local := [6]u16{0, 1, 2, 0, 2, 3}
	for i in 0 ..< 6 {
		append(&mesh.indices, base + local[i])
	}
	record := TriRecord{
		normal = {normal.x, normal.y, normal.z, 0},
		color = {color.x, color.y, color.z, 1},
	}
	append(&mesh.triangles, record, record)
}
