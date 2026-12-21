package main

import "core:math"
import la "core:math/linalg"

// Camera matches Nimbus PlayerCamera: an offset behind the avatar's yaw,
// looking at the avatar. The avatar owns yaw and position. view_proj is
// pushed from each draw.

Camera :: struct {
	look_dir:             [3]f32,
	pos:                  [3]f32,
	player_camera_offset: [2]f32,
	look_target_offset:   [3]f32,
	up:                   [3]f32,
	fov:                  f32,
	near_plane:           f32,
	far_plane:            f32,

	view, proj, view_proj: la.Matrix4f32,

	yaw:    f32,
	target: [3]f32,
}

init_camera :: proc(camera: ^Camera) {
	camera.player_camera_offset = {5.6, 4.4}
	camera.look_target_offset = {0, 1.3, 0}
	camera.up = {0, 1, 0}
	camera.fov = 0.7
	camera.near_plane = 0.1
	camera.far_plane = 10000
	camera.target = {0, 0, 0}
	camera.yaw = 0
	refresh_camera(camera, 1280.0 / 720.0)
}

update_camera :: proc(camera: ^Camera, aspect: f32, target: [3]f32, yaw: f32) {
	camera.target = target
	camera.yaw = yaw
	refresh_camera(camera, aspect)
}

update_rts_camera :: proc(camera: ^Camera, aspect: f32, target: [3]f32, yaw, distance: f32) {
	camera.target = target
	camera.yaw = yaw
	camera.look_target_offset = {0, 0.4, 0}
	horiz := [2]f32{math.sin(yaw), math.cos(yaw)}
	camera.pos = target + {horiz.x * distance, distance * 0.82, horiz.y * distance}
	camera.look_dir = la.normalize(target + camera.look_target_offset - camera.pos)
	camera.view = la.matrix4_look_at(camera.pos, target + camera.look_target_offset, camera.up)
	proj := la.matrix4_perspective(camera.fov, aspect, camera.near_plane, camera.far_plane)
	depth_fit := la.Matrix4f32{
		1, 0, 0, 0,
		0, 1, 0, 0,
		0, 0, 0.5, 0.5,
		0, 0, 0, 1,
	}
	camera.proj = depth_fit * proj
	camera.view_proj = camera.proj * camera.view
}

camera_view_proj :: proc(camera: ^Camera) -> la.Matrix4f32 {
	return camera.view_proj
}

@(private = "file")
refresh_camera :: proc(camera: ^Camera, aspect: f32) {
	look_h := [2]f32{math.cos(camera.yaw), -math.sin(camera.yaw)}
	camera.look_dir = {look_h.x, 0, look_h.y}

	horiz_offset := -look_h * camera.player_camera_offset.x
	camera.pos = camera.target + {horiz_offset.x, camera.player_camera_offset.y, horiz_offset.y}

	camera.view = la.matrix4_look_at(camera.pos, camera.target + camera.look_target_offset, camera.up)
	proj := la.matrix4_perspective(camera.fov, aspect, camera.near_plane, camera.far_plane)
	// SDL GPU clip depth is 0 to 1. Odin's perspective is OpenGL-style, -1 to 1.
	depth_fit := la.Matrix4f32{
		1, 0, 0, 0,
		0, 1, 0, 0,
		0, 0, 0.5, 0.5,
		0, 0, 0, 1,
	}
	camera.proj = depth_fit * proj
	camera.view_proj = camera.proj * camera.view
}
