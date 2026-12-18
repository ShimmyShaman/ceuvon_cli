package main

import la "core:math/linalg"

// World owns the connect-screen scene. The Forge draws it through a hardware visibility buffer.

World :: struct {
	camera: Camera,
	model:  la.Matrix4f32,
}

init_world :: proc(apd: ^AppData) -> (apr: AppResultType) {
	init_camera(&apd.world.camera)
	apd.world.model = la.MATRIX4F32_IDENTITY
	return
}

destroy_world :: proc(world: ^World) {
	world.camera = {}
	world.model = {}
}

update_world :: proc(world: ^World, gt: GameTime, aspect: f32) {
	update_camera(&world.camera, aspect, {0, 0, 0}, 0)
	world.model = la.matrix4_rotate_f32(gt.totalf, {0, 1, 0})
}
