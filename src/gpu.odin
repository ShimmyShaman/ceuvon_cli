package main

import "core:mem"
import la "core:math/linalg"
import "core:strings"

import sdl "vendor:sdl3"

import clog "logging"

MESH_VERT_SPV_PATH := "shaders/mesh.vert.spv"
MESH_FRAG_SPV_PATH := "shaders/mesh.frag.spv"

MeshVertex :: struct {
	position: [3]f32,
	normal:   [3]f32,
	color:    [3]f32,
}

MeshUniforms :: struct {
	view_proj: la.Matrix4f32,
	model:     la.Matrix4f32,
}

// std140: three [4]f32s, then four floats. Matches FragUniforms in the shaders.
LightingUniforms :: struct {
	camera_pos:  [4]f32,
	light_dir:   [4]f32,
	light_color: [4]f32,
	ambient:     f32,
	shininess:   f32,
	specular:    f32,
	_pad:        f32,
}

#assert(size_of(LightingUniforms) == 64)

// Mesh shader only. Textured shaders stop at the pad float. `tint` multiplies vertex color.
MeshFragUniforms :: struct {
	camera_pos:  [4]f32,
	light_dir:   [4]f32,
	light_color: [4]f32,
	ambient:     f32,
	shininess:   f32,
	specular:    f32,
	_pad:        f32,
	tint:        [4]f32,
}

#assert(size_of(MeshFragUniforms) == 80)
#assert(offset_of(MeshFragUniforms, tint) == 64)

LIGHT_DIR :: [3]f32{-0.4, 0.82, -0.32}
LIGHT_COLOR :: [3]f32{1.0, 0.97, 0.92}
LIGHT_AMBIENT :: f32(0.28)

create_shader :: proc(device: ^sdl.GPUDevice, code_path: string, stage: sdl.GPUShaderStage, num_samplers, num_uniform_buffers: u32) -> (shader: ^sdl.GPUShader, apr: AppResultType) {
	cpath := strings.clone_to_cstring(code_path)
	defer delete(cpath)

	code_size: uint
	code := sdl.LoadFile(cpath, &code_size)
	if code == nil {
	  clog.error("Failed to load shader:", code_path)
	  apr = .InitializationFailure
	  return
	}
	defer sdl.free(code)

	shader = sdl.CreateGPUShader(device, {
		code_size = code_size,
		code = cast([^]u8)code,
		entrypoint = "main",
		format = {.SPIRV},
		stage = stage,
		num_samplers = num_samplers,
		num_uniform_buffers = num_uniform_buffers,
	})
	if shader == nil {
		clog.error("Failed to create shader:", code_path)
		apr = .InitializationFailure
		return
	}
	return
}

create_color_mesh_pipeline :: proc(device: ^sdl.GPUDevice, color_format, depth_format: sdl.GPUTextureFormat, name: string) -> (pipeline: ^sdl.GPUGraphicsPipeline, apr: AppResultType) {
	vert := create_shader(device, MESH_VERT_SPV_PATH, .VERTEX, 0, 1) or_return
	frag := create_shader(device, MESH_FRAG_SPV_PATH, .FRAGMENT, 0, 1) or_return
	defer sdl.ReleaseGPUShader(device, vert)
	defer sdl.ReleaseGPUShader(device, frag)

	buffer_descs := [1]sdl.GPUVertexBufferDescription{{
		pitch = u32(size_of(MeshVertex)),
		input_rate = .VERTEX,
	}}
	attributes := [3]sdl.GPUVertexAttribute{
		{format = .FLOAT3, offset = 0},
		{location = 1, format = .FLOAT3, offset = u32(offset_of(MeshVertex, normal))},
		{location = 2, format = .FLOAT3, offset = u32(offset_of(MeshVertex, color))},
	}
	color_targets := [1]sdl.GPUColorTargetDescription{{
		format = color_format,
	}}

	pipeline = sdl.CreateGPUGraphicsPipeline(device, {
		vertex_shader = vert,
		fragment_shader = frag,
		vertex_input_state = {
			vertex_buffer_descriptions = raw_data(buffer_descs[:]),
			num_vertex_buffers = 1,
			vertex_attributes = raw_data(attributes[:]),
			num_vertex_attributes = 3,
		},
		primitive_type = .TRIANGLELIST,
		rasterizer_state = {
			fill_mode = .FILL,
			cull_mode = .BACK,
			front_face = .COUNTER_CLOCKWISE,
			enable_depth_clip = true,
		},
		multisample_state = {
			sample_count = ._1,
		},
		depth_stencil_state = {
			compare_op = .LESS,
			enable_depth_test = true,
			enable_depth_write = true,
		},
		target_info = {
			color_target_descriptions = raw_data(color_targets[:]),
			num_color_targets = 1,
			depth_stencil_format = depth_format,
			has_depth_stencil_target = true,
		},
	})
	if pipeline == nil {
		clog.error("Failed to create", name, "pipeline:", sdl.GetError())
		apr = .InitializationFailure
		return
	}
	return
}

draw_colored_mesh :: proc(
	pipeline: ^sdl.GPUGraphicsPipeline,
	vertex_buffer, index_buffer: ^sdl.GPUBuffer,
	index_count: u32,
	command_buffer: ^sdl.GPUCommandBuffer,
	render_pass: ^sdl.GPURenderPass,
	width, height: u32,
	view_proj, model: la.Matrix4f32,
	camera_pos, tint: [3]f32,
	shininess, specular: f32,
) -> (apr: AppResultType) {
	if pipeline == nil || vertex_buffer == nil || index_buffer == nil {
		clog.error("Mesh draw resources are missing")
		apr = .RenderFailure
		return
	}

	sdl.BindGPUGraphicsPipeline(render_pass, pipeline)
	sdl.SetGPUViewport(render_pass, sdl.GPUViewport{
		w = f32(width),
		h = f32(height),
		max_depth = 1,
	})
	sdl.SetGPUScissor(render_pass, sdl.Rect{
		w = i32(width),
		h = i32(height),
	})

	vertex_binding := sdl.GPUBufferBinding{buffer = vertex_buffer}
	sdl.BindGPUVertexBuffers(render_pass, 0, &vertex_binding, 1)
	sdl.BindGPUIndexBuffer(render_pass, sdl.GPUBufferBinding{buffer = index_buffer}, ._16BIT)

	uniforms := MeshUniforms{
		view_proj = view_proj,
		model = model,
	}
	sdl.PushGPUVertexUniformData(command_buffer, 0, &uniforms, u32(size_of(uniforms)))
	push_mesh_lighting(command_buffer, camera_pos, shininess, specular, tint)
	sdl.DrawGPUIndexedPrimitives(render_pass, index_count, 1, 0, 0, 0)
	return
}

push_mesh_lighting :: proc(command_buffer: ^sdl.GPUCommandBuffer, camera_pos: [3]f32, shininess, specular: f32, tint: [3]f32) {
	light_dir := la.normalize(LIGHT_DIR)
	uniforms := MeshFragUniforms{
		camera_pos = {camera_pos.x, camera_pos.y, camera_pos.z, 1},
		light_dir = {light_dir.x, light_dir.y, light_dir.z, 0},
		light_color = {LIGHT_COLOR.x, LIGHT_COLOR.y, LIGHT_COLOR.z, 1},
		ambient = LIGHT_AMBIENT,
		shininess = shininess,
		specular = specular,
		tint = {tint.x, tint.y, tint.z, 1},
	}
	sdl.PushGPUFragmentUniformData(command_buffer, 0, &uniforms, u32(size_of(uniforms)))
}

push_lighting :: proc(command_buffer: ^sdl.GPUCommandBuffer, camera_pos: [3]f32, shininess, specular: f32) {
	light_dir := la.normalize(LIGHT_DIR)
	uniforms := LightingUniforms{
		camera_pos = {camera_pos.x, camera_pos.y, camera_pos.z, 1},
		light_dir = {light_dir.x, light_dir.y, light_dir.z, 0},
		light_color = {LIGHT_COLOR.x, LIGHT_COLOR.y, LIGHT_COLOR.z, 1},
		ambient = LIGHT_AMBIENT,
		shininess = shininess,
		specular = specular,
	}
	sdl.PushGPUFragmentUniformData(command_buffer, 0, &uniforms, u32(size_of(uniforms)))
}

// Each face gets its own normal so Phong shades the sides of a box instead of blending them.
append_box :: proc(vertices: ^[dynamic]MeshVertex, indices: ^[dynamic]u16, min, max: [3]f32, colors: [8][3]f32) {
	corners := [8][3]f32{
		{min.x, min.y, min.z},
		{max.x, min.y, min.z},
		{max.x, max.y, min.z},
		{min.x, max.y, min.z},
		{min.x, min.y, max.z},
		{max.x, min.y, max.z},
		{max.x, max.y, max.z},
		{min.x, max.y, max.z},
	}
	// Counter-clockwise when viewed from outside. Index pattern is 0,1,2, 0,2,3.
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
	for quad, face in quads {
		base := u16(len(vertices))
		normal := normals[face]
		for corner in quad {
			append(vertices, MeshVertex{
				position = corners[corner],
				normal = normal,
				color = colors[corner],
			})
		}
		append(indices, base + 0, base + 1, base + 2, base + 0, base + 2, base + 3)
	}
}

upload_gpu_buffer :: proc(device: ^sdl.GPUDevice, usage: sdl.GPUBufferUsageFlags, data: rawptr, size: int) -> (buffer: ^sdl.GPUBuffer, apr: AppResultType) {
	if size <= 0 {
		apr = .InitializationFailure
		return
	}

	buffer = sdl.CreateGPUBuffer(device, {usage = usage, size = u32(size)})
	if buffer == nil {
		clog.error("Failed to create GPU buffer:", sdl.GetError())
		apr = .InitializationFailure
		return
	}

	transfer := sdl.CreateGPUTransferBuffer(device, {usage = .UPLOAD, size = u32(size)})
	if transfer == nil {
		clog.error("Failed to create GPU transfer buffer:", sdl.GetError())
		sdl.ReleaseGPUBuffer(device, buffer)
		buffer = nil
		apr = .InitializationFailure
		return
	}

	mapped := sdl.MapGPUTransferBuffer(device, transfer, false)
	if mapped == nil {
		clog.error("Failed to map GPU transfer buffer:", sdl.GetError())
		sdl.ReleaseGPUTransferBuffer(device, transfer)
		sdl.ReleaseGPUBuffer(device, buffer)
		buffer = nil
		apr = .InitializationFailure
		return
	}
	mem.copy(mapped, data, size)
	sdl.UnmapGPUTransferBuffer(device, transfer)

	cmd := sdl.AcquireGPUCommandBuffer(device)
	if cmd == nil {
		clog.error("Failed to acquire upload command buffer:", sdl.GetError())
		sdl.ReleaseGPUTransferBuffer(device, transfer)
		sdl.ReleaseGPUBuffer(device, buffer)
		buffer = nil
		apr = .InitializationFailure
		return
	}

	copy_pass := sdl.BeginGPUCopyPass(cmd)
	sdl.UploadToGPUBuffer(
		copy_pass,
		{transfer_buffer = transfer},
		{buffer = buffer, size = u32(size)},
		false,
	)
	sdl.EndGPUCopyPass(copy_pass)

	fence := sdl.SubmitGPUCommandBufferAndAcquireFence(cmd)
	if fence == nil || !sdl.WaitForGPUFences(device, true, &fence, 1) {
		clog.error("Failed to upload GPU buffer:", sdl.GetError())
		if fence != nil {
			sdl.ReleaseGPUFence(device, fence)
		}
		sdl.ReleaseGPUTransferBuffer(device, transfer)
		sdl.ReleaseGPUBuffer(device, buffer)
		buffer = nil
		apr = .InitializationFailure
		return
	}

	sdl.ReleaseGPUFence(device, fence)
	sdl.ReleaseGPUTransferBuffer(device, transfer)
	return
}

upload_gpu_texture_rgba8 :: proc(device: ^sdl.GPUDevice, pixels: rawptr, width, height: i32) -> (texture: ^sdl.GPUTexture, apr: AppResultType) {
	if pixels == nil || width <= 0 || height <= 0 {
		apr = .InitializationFailure
		return
	}

	size := int(width) * int(height) * 4
	texture = sdl.CreateGPUTexture(device, {
		type = .D2,
		format = .R8G8B8A8_UNORM,
		usage = {.SAMPLER},
		width = u32(width),
		height = u32(height),
		layer_count_or_depth = 1,
		num_levels = 1,
		sample_count = ._1,
	})
	if texture == nil {
		clog.error("Failed to create GPU texture:", sdl.GetError())
		apr = .InitializationFailure
		return
	}

	transfer := sdl.CreateGPUTransferBuffer(device, {usage = .UPLOAD, size = u32(size)})
	if transfer == nil {
		clog.error("Failed to create GPU texture transfer buffer:", sdl.GetError())
		sdl.ReleaseGPUTexture(device, texture)
		texture = nil
		apr = .InitializationFailure
		return
	}

	mapped := sdl.MapGPUTransferBuffer(device, transfer, false)
	if mapped == nil {
		clog.error("Failed to map GPU texture transfer buffer:", sdl.GetError())
		sdl.ReleaseGPUTransferBuffer(device, transfer)
		sdl.ReleaseGPUTexture(device, texture)
		texture = nil
		apr = .InitializationFailure
		return
	}
	mem.copy(mapped, pixels, size)
	sdl.UnmapGPUTransferBuffer(device, transfer)

	cmd := sdl.AcquireGPUCommandBuffer(device)
	if cmd == nil {
		clog.error("Failed to acquire texture upload command buffer:", sdl.GetError())
		sdl.ReleaseGPUTransferBuffer(device, transfer)
		sdl.ReleaseGPUTexture(device, texture)
		texture = nil
		apr = .InitializationFailure
		return
	}

	copy_pass := sdl.BeginGPUCopyPass(cmd)
	sdl.UploadToGPUTexture(
		copy_pass,
		{
			transfer_buffer = transfer,
			pixels_per_row = u32(width),
			rows_per_layer = u32(height),
		},
		{
			texture = texture,
			w = u32(width),
			h = u32(height),
			d = 1,
		},
		false,
	)
	sdl.EndGPUCopyPass(copy_pass)

	fence := sdl.SubmitGPUCommandBufferAndAcquireFence(cmd)
	if fence == nil || !sdl.WaitForGPUFences(device, true, &fence, 1) {
		clog.error("Failed to upload GPU texture:", sdl.GetError())
		if fence != nil {
			sdl.ReleaseGPUFence(device, fence)
		}
		sdl.ReleaseGPUTransferBuffer(device, transfer)
		sdl.ReleaseGPUTexture(device, texture)
		texture = nil
		apr = .InitializationFailure
		return
	}

	sdl.ReleaseGPUFence(device, fence)
	sdl.ReleaseGPUTransferBuffer(device, transfer)
	return
}
