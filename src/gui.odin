package main

import "core:fmt"
import "core:math"
import "core:mem"

import easy_font "vendor:stb/easy_font"
import sdl "vendor:sdl3"

import clog "logging"

// Immediate-mode 2D overlay drawn from render_frame after the 3D world.
// The FPS counter is pinned to the top right.

GUI_VERT_SPV_PATH := "shaders/gui.vert.spv"
GUI_FRAG_SPV_PATH := "shaders/gui.frag.spv"

GUI_FPS_INTERVAL :: f32(0.5)
GUI_FONT_SCALE :: f32(3)
GUI_MARGIN :: f32(18)
GUI_PAD :: f32(12)
GUI_MAX_QUADS :: 1024
GUI_MAX_VERTICES :: GUI_MAX_QUADS * 6 + 6

GUIVertex :: struct {
	position: [2]f32,
	color:    [4]f32,
}

GUIUniforms :: struct {
	screen: [4]f32,
}

#assert(size_of(GUIVertex) == 24)
#assert(offset_of(GUIVertex, color) == 8)
#assert(size_of(GUIUniforms) == 16)

GUI :: struct {
	pipeline:       ^sdl.GPUGraphicsPipeline,
	vertex_buffer:  ^sdl.GPUBuffer,
	transfer:       ^sdl.GPUTransferBuffer,
	vertices:       [dynamic]GUIVertex,
	displayed_fps:  f32,
	sample_frames:  int,
	sample_time:    f32,
	pointer_down:   bool,
	screen_w:       u32,
	screen_h:       u32,
	button_x:       f32,
	button_y:       f32,
	button_w:       f32,
	button_h:       f32,
}

init_gui :: proc(gui: ^GUI, device: ^sdl.GPUDevice, window: ^sdl.Window) -> (apr: AppResultType) {
	color_format := sdl.GetGPUSwapchainTextureFormat(device, window)
	if color_format == .INVALID {
		clog.error("Failed to read swapchain format for GUI:", sdl.GetError())
		apr = .InitializationFailure
		return
	}

	gui.pipeline = create_gui_pipeline(device, color_format) or_return

	byte_size := GUI_MAX_VERTICES * size_of(GUIVertex)
	gui.vertex_buffer = sdl.CreateGPUBuffer(device, {usage = {.VERTEX}, size = u32(byte_size)})
	if gui.vertex_buffer == nil {
		clog.error("Failed to create GUI vertex buffer:", sdl.GetError())
		apr = .InitializationFailure
		return
	}

	gui.transfer = sdl.CreateGPUTransferBuffer(device, {usage = .UPLOAD, size = u32(byte_size)})
	if gui.transfer == nil {
		clog.error("Failed to create GUI transfer buffer:", sdl.GetError())
		apr = .InitializationFailure
		return
	}

	gui.vertices = make([dynamic]GUIVertex, 0, GUI_MAX_VERTICES)
	clog.info("2D GUI ready. FPS counter is in the top right and refreshes every 0.5s.")
	return
}

destroy_gui :: proc(gui: ^GUI, device: ^sdl.GPUDevice) {
	delete(gui.vertices)
	gui.vertices = nil
	if device == nil {
		return
	}
	if gui.pipeline != nil {
		sdl.ReleaseGPUGraphicsPipeline(device, gui.pipeline)
		gui.pipeline = nil
	}
	if gui.vertex_buffer != nil {
		sdl.ReleaseGPUBuffer(device, gui.vertex_buffer)
		gui.vertex_buffer = nil
	}
	if gui.transfer != nil {
		sdl.ReleaseGPUTransferBuffer(device, gui.transfer)
		gui.transfer = nil
	}
}

// Average the frames that landed in the current half-second window, then hold that number until the next window closes.
sample_gui_fps :: proc(gui: ^GUI, dt: f32) {
	gui.sample_frames += 1
	gui.sample_time += dt
	if gui.sample_time < GUI_FPS_INTERVAL {
		return
	}
	gui.displayed_fps = f32(gui.sample_frames) / gui.sample_time
	gui.sample_frames = 0
	gui.sample_time = 0
}

render_gui :: proc(apd: ^AppData, command_buffer: ^sdl.GPUCommandBuffer, target: ^sdl.GPUTexture, width, height: u32) -> (apr: AppResultType) {
	gui := &apd.gui
	if gui.pipeline == nil || gui.vertex_buffer == nil || target == nil || width == 0 || height == 0 {
		clog.error("GUI draw resources are missing")
		apr = .RenderFailure
		return
	}

	sample_gui_fps(gui, apd.gt.deltaf)
	build_gui_vertices(gui, width, height, &apd.world, apd.gt.update_ms, apd.gt.render_ms, session_button_label(&apd.session))
	if len(gui.vertices) == 0 {
		return
	}
	if len(gui.vertices) > GUI_MAX_VERTICES {
		clog.error("GUI vertex buffer is too small for this frame")
		apr = .RenderFailure
		return
	}

	byte_size := len(gui.vertices) * size_of(GUIVertex)
	mapped := sdl.MapGPUTransferBuffer(apd.device, gui.transfer, true)
	if mapped == nil {
		clog.error("Failed to map GUI transfer buffer:", sdl.GetError())
		apr = .RenderFailure
		return
	}
	mem.copy(mapped, raw_data(gui.vertices), byte_size)
	sdl.UnmapGPUTransferBuffer(apd.device, gui.transfer)

	copy_pass := sdl.BeginGPUCopyPass(command_buffer)
	if copy_pass == nil {
		clog.error("Failed to begin GUI copy pass:", sdl.GetError())
		apr = .RenderFailure
		return
	}
	sdl.UploadToGPUBuffer(
		copy_pass,
		{transfer_buffer = gui.transfer},
		{buffer = gui.vertex_buffer, size = u32(byte_size)},
		true,
	)
	sdl.EndGPUCopyPass(copy_pass)

	color := sdl.GPUColorTargetInfo{
		texture = target,
		load_op = .LOAD,
		store_op = .STORE,
	}
	pass := sdl.BeginGPURenderPass(command_buffer, &color, 1, nil)
	if pass == nil {
		clog.error("Failed to begin GUI render pass:", sdl.GetError())
		apr = .RenderFailure
		return
	}

	sdl.BindGPUGraphicsPipeline(pass, gui.pipeline)
	sdl.SetGPUViewport(pass, sdl.GPUViewport{
		w = f32(width),
		h = f32(height),
		max_depth = 1,
	})
	sdl.SetGPUScissor(pass, sdl.Rect{
		w = i32(width),
		h = i32(height),
	})

	binding := sdl.GPUBufferBinding{buffer = gui.vertex_buffer}
	sdl.BindGPUVertexBuffers(pass, 0, &binding, 1)

	uniforms := GUIUniforms{
		screen = {f32(width), f32(height), 0, 0},
	}
	sdl.PushGPUVertexUniformData(command_buffer, 0, &uniforms, u32(size_of(uniforms)))
	sdl.DrawGPUPrimitives(pass, u32(len(gui.vertices)), 1, 0, 0)
	sdl.EndGPURenderPass(pass)
	return
}

@(private = "file")
build_gui_vertices :: proc(gui: ^GUI, width, height: u32, world: ^World, update_ms, render_ms: f32, button_label: string) {
	gui.screen_w = width
	gui.screen_h = height
	clear(&gui.vertices)
	append_fps_counter(&gui.vertices, gui.displayed_fps, update_ms, render_ms, width, height)
	x, y, w, h := session_button_rect(width, height)
	gui.button_x = x
	gui.button_y = y
	gui.button_w = w
	gui.button_h = h
	append_session_button(&gui.vertices, button_label, x, y, w, h)
}

session_button_rect :: proc(width, height: u32) -> (x, y, w, h: f32) {
	w = 360
	h = 88
	x = max((f32(width) - w) * 0.5, 0)
	y = max((f32(height) - h) * 0.5, 0)
	return
}

gui_button_hit :: proc(gui: ^GUI, window: ^sdl.Window, mx, my: f32) -> bool {
	if gui.button_w <= 0 || gui.button_h <= 0 {
		return false
	}
	px, py, ok := mouse_to_pixels(window, mx, my)
	if !ok {
		return false
	}
	return px >= gui.button_x && py >= gui.button_y && px < gui.button_x + gui.button_w && py < gui.button_y + gui.button_h
}

@(private = "file")
append_session_button :: proc(vertices: ^[dynamic]GUIVertex, label: string, x, y, w, h: f32) {
	append_gui_quad(vertices, x, y, w, h, {0.24, 0.38, 0.58, 1})
	text_w := f32(easy_font.width(label)) * GUI_FONT_SCALE
	text_h := f32(easy_font.height(label)) * GUI_FONT_SCALE
	append_gui_text(vertices, x + (w - text_w) * 0.5, y + (h - text_h) * 0.5, label, GUI_FONT_SCALE)
}

@(private = "file")
append_fps_counter :: proc(vertices: ^[dynamic]GUIVertex, fps, update_ms, render_ms: f32, width, height: u32) {
	fps_buf, update_buf, render_buf: [40]u8
	fps_label := fmt.bprintf(fps_buf[:], "%d FPS", int(math.round(fps)))
	update_label := format_hud_time(update_buf[:], "update", update_ms)
	render_label := format_hud_time(render_buf[:], "render", render_ms)
	if len(fps_label) == 0 {
		return
	}

	fps_w := f32(easy_font.width(fps_label)) * GUI_FONT_SCALE
	update_w := f32(easy_font.width(update_label)) * GUI_FONT_SCALE
	render_w := f32(easy_font.width(render_label)) * GUI_FONT_SCALE
	line_h := max(
		f32(easy_font.height(fps_label)),
		f32(easy_font.height(update_label)),
		f32(easy_font.height(render_label)),
	) * GUI_FONT_SCALE
	text_w := max(fps_w, update_w, render_w)
	panel_w := text_w + GUI_PAD * 2
	panel_h := line_h * 3 + GUI_PAD * 2
	panel_x := max(f32(0), f32(width) - GUI_MARGIN - panel_w)
	panel_y := min(GUI_MARGIN, max(f32(0), f32(height) - panel_h))
	text_x := panel_x + GUI_PAD
	text_y := panel_y + GUI_PAD

	append_gui_quad(vertices, panel_x, panel_y, panel_w, panel_h, {0.05, 0.06, 0.08, 0.82})
	append_gui_text(vertices, text_x, text_y, fps_label, GUI_FONT_SCALE)
	append_gui_text(vertices, text_x, text_y + line_h, update_label, GUI_FONT_SCALE)
	append_gui_text(vertices, text_x, text_y + line_h * 2, render_label, GUI_FONT_SCALE)
}

// Under 1 ms, show whole microseconds. The HUD font is ASCII, so the unit is "us".
@(private = "file")
format_hud_time :: proc(buf: []u8, name: string, ms: f32) -> string {
	if ms < 1 {
		return fmt.bprintf(buf, "%s %d us", name, int(math.round(ms * 1000)))
	}
	return fmt.bprintf(buf, "%s %.1f ms", name, ms)
}

@(private = "file")
pixel_size :: proc(window: ^sdl.Window) -> (width, height: u32) {
	w, h: i32
	if window != nil && sdl.GetWindowSizeInPixels(window, &w, &h) && w > 0 && h > 0 {
		return u32(w), u32(h)
	}
	return 1280, 720
}

@(private = "file")
mouse_to_pixels :: proc(window: ^sdl.Window, mx, my: f32) -> (x, y: f32, ok: bool) {
	ww, wh: i32
	pw, ph: i32
	if !sdl.GetWindowSize(window, &ww, &wh) || !sdl.GetWindowSizeInPixels(window, &pw, &ph) || ww <= 0 || wh <= 0 {
		return
	}
	return mx * f32(pw) / f32(ww), my * f32(ph) / f32(wh), true
}

@(private = "file")
append_gui_text :: proc(vertices: ^[dynamic]GUIVertex, x, y: f32, label: string, scale: f32) {
	if len(label) == 0 {
		return
	}

	quads: [GUI_MAX_QUADS]easy_font.Quad
	quad_count := easy_font.print(x, y, label, {236, 240, 246, 255}, quads[:], scale)
	for q in quads[:quad_count] {
		qx := q.tl.v.x
		qy := q.tl.v.y
		w := q.br.v.x - qx
		h := q.br.v.y - qy
		if w <= 0 || h <= 0 {
			continue
		}
		c := q.tl.c
		append_gui_quad(vertices, qx, qy, w, h, {
			f32(c[0]) / 255,
			f32(c[1]) / 255,
			f32(c[2]) / 255,
			f32(c[3]) / 255,
		})
	}
}

@(private = "file")
append_gui_quad :: proc(vertices: ^[dynamic]GUIVertex, x, y, w, h: f32, color: [4]f32) {
	p0 := [2]f32{x, y}
	p1 := [2]f32{x + w, y}
	p2 := [2]f32{x + w, y + h}
	p3 := [2]f32{x, y + h}
	append(vertices, GUIVertex{p0, color}, GUIVertex{p1, color}, GUIVertex{p2, color})
	append(vertices, GUIVertex{p0, color}, GUIVertex{p2, color}, GUIVertex{p3, color})
}

@(private = "file")
create_gui_pipeline :: proc(device: ^sdl.GPUDevice, color_format: sdl.GPUTextureFormat) -> (pipeline: ^sdl.GPUGraphicsPipeline, apr: AppResultType) {
	vert := create_shader(device, GUI_VERT_SPV_PATH, .VERTEX, 0, 1) or_return
	frag := create_shader(device, GUI_FRAG_SPV_PATH, .FRAGMENT, 0, 0) or_return
	defer sdl.ReleaseGPUShader(device, vert)
	defer sdl.ReleaseGPUShader(device, frag)

	buffer_descs := [1]sdl.GPUVertexBufferDescription{{
		pitch = u32(size_of(GUIVertex)),
		input_rate = .VERTEX,
	}}
	attributes := [2]sdl.GPUVertexAttribute{
		{format = .FLOAT2, offset = 0},
		{location = 1, format = .FLOAT4, offset = u32(offset_of(GUIVertex, color))},
	}
	color_targets := [1]sdl.GPUColorTargetDescription{{
		format = color_format,
		blend_state = {
			src_color_blendfactor = .SRC_ALPHA,
			dst_color_blendfactor = .ONE_MINUS_SRC_ALPHA,
			color_blend_op = .ADD,
			src_alpha_blendfactor = .ONE,
			dst_alpha_blendfactor = .ONE_MINUS_SRC_ALPHA,
			alpha_blend_op = .ADD,
			enable_blend = true,
		},
	}}

	pipeline = sdl.CreateGPUGraphicsPipeline(device, {
		vertex_shader = vert,
		fragment_shader = frag,
		vertex_input_state = {
			vertex_buffer_descriptions = raw_data(buffer_descs[:]),
			num_vertex_buffers = 1,
			vertex_attributes = raw_data(attributes[:]),
			num_vertex_attributes = 2,
		},
		primitive_type = .TRIANGLELIST,
		rasterizer_state = {
			fill_mode = .FILL,
			cull_mode = .NONE,
			front_face = .COUNTER_CLOCKWISE,
		},
		multisample_state = {
			sample_count = ._1,
		},
		target_info = {
			color_target_descriptions = raw_data(color_targets[:]),
			num_color_targets = 1,
		},
	})
	if pipeline == nil {
		clog.error("Failed to create GUI pipeline:", sdl.GetError())
		apr = .InitializationFailure
		return
	}
	return
}