package main

import sdl "vendor:sdl3"

import clog "logging"

// World owns the 3D scene and submits it through the SDL3 GPU API.

World :: struct {
	device:          ^sdl.GPUDevice,
	camera:          Camera,
	depth_texture:   ^sdl.GPUTexture,
	depth_format:    sdl.GPUTextureFormat,
	depth_width:     u32,
	depth_height:    u32,
}

init_world :: proc(apd: ^AppData) -> (apr: AppResultType) {
	world := &apd.world
	world.device = apd.device

	init_camera(&world.camera)

	world.depth_format = choose_depth_format(apd.device) or_else .INVALID
	if world.depth_format == .INVALID {
		clog.error("No supported depth texture format")
		apr = .InitializationFailure
		return
	}

	color_format := sdl.GetGPUSwapchainTextureFormat(apd.device, apd.window)
	if color_format == .INVALID {
		clog.error("Failed to read swapchain format:", sdl.GetError())
		apr = .InitializationFailure
		return
	}

	w, h: i32
	sdl.GetWindowSizeInPixels(apd.window, &w, &h)
	if w > 0 && h > 0 {
		ensure_world_depth(world, u32(w), u32(h)) or_return
	}

	// TODO: Init the world elements
	return
}

destroy_world :: proc(world: ^World, window: ^sdl.Window) {
	// TODO: Destroy the world elements

	if world.device != nil {
		_ = sdl.WaitForGPUIdle(world.device)
	}
	if world.depth_texture != nil {
		sdl.ReleaseGPUTexture(world.device, world.depth_texture)
		world.depth_texture = nil
	}
	world.device = nil
}

update_world :: proc(world: ^World, gt: GameTime, window: ^sdl.Window) {

	w, h: i32
	aspect: f32 = 1280.0 / 720.0
	if window != nil && sdl.GetWindowSizeInPixels(window, &w, &h) && h > 0 {
		aspect = f32(w) / f32(h)
	}
}

render_world :: proc(world: ^World, command_buffer: ^sdl.GPUCommandBuffer, render_pass: ^sdl.GPURenderPass, width, height: u32) -> (apr: AppResultType) {
	view_proj := camera_view_proj(&world.camera)
	camera_pos := world.camera.pos
	return
}

ensure_world_depth :: proc(world: ^World, width, height: u32) -> (apr: AppResultType) {
	// clog.todo("move this to gpu.odin")
	if width == 0 || height == 0 {
		return
	}
	if world.depth_texture != nil && world.depth_width == width && world.depth_height == height {
		return
	}

	texture := sdl.CreateGPUTexture(world.device, {
		type = .D2,
		format = world.depth_format,
		usage = {.DEPTH_STENCIL_TARGET},
		width = width,
		height = height,
		layer_count_or_depth = 1,
		num_levels = 1,
		sample_count = ._1,
	})
	if texture == nil {
		clog.error("Failed to create depth texture:", sdl.GetError())
		apr = .RenderFailure
		return
	}

	if world.depth_texture != nil {
		sdl.ReleaseGPUTexture(world.device, world.depth_texture)
	}
	world.depth_texture = texture
	world.depth_width = width
	world.depth_height = height
	return
}

@(private = "file")
choose_depth_format :: proc(device: ^sdl.GPUDevice) -> (format: sdl.GPUTextureFormat, ok: bool) {
	if sdl.GPUTextureSupportsFormat(device, .D32_FLOAT, .D2, {.DEPTH_STENCIL_TARGET}) {
		return .D32_FLOAT, true
	}
	if sdl.GPUTextureSupportsFormat(device, .D24_UNORM, .D2, {.DEPTH_STENCIL_TARGET}) {
		return .D24_UNORM, true
	}
	return .INVALID, false
}
