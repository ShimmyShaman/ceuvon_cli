package main

import la "core:math/linalg"

import sdl "vendor:sdl3"

// World owns the connect-screen cube and the RTS greybox view. Match state comes from the server.

World :: struct {
	camera: Camera,
	model:  la.Matrix4f32,
	mesh:   Mesh,
	rts:    Rts,
}

init_world :: proc(apd: ^AppData) -> (apr: AppResultType) {
	init_camera(&apd.world.camera)
	apd.world.model = la.MATRIX4F32_IDENTITY
	mesh_init(&apd.world.mesh)
	return
}

destroy_world :: proc(world: ^World) {
	rts_stop(&world.rts)
	mesh_destroy(&world.mesh)
	world.camera = {}
	world.model = {}
}

update_world :: proc(world: ^World, gt: GameTime, aspect: f32, window: ^sdl.Window, in_rts: bool) {
	if in_rts && world.rts.active {
		update_rts(&world.rts, &world.camera, gt.deltaf, aspect, window)
		rts_build_mesh(&world.rts, &world.mesh)
		world.model = la.MATRIX4F32_IDENTITY
		return
	}

	update_camera(&world.camera, aspect, {0, 0, 0}, 0)
	world.model = la.matrix4_rotate_f32(gt.totalf, {0, 1, 0})
	mesh_clear(&world.mesh)
	mesh_add_transformed_box(&world.mesh, world.model, {0, 0, 0}, {1.2, 1.2, 1.2}, {0.62, 0.50, 0.34})
}
