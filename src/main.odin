package main

import "core:time"

import sdl "vendor:sdl3"

import clog "logging"

main :: proc() {
	clog.create_logger("log.txt")
	defer clog.destroy_logger()

	apd: AppData
	res := init_app(&apd)
	defer destroy_app(&apd)

	if res != .Success {
		clog.error("Failed to initialize app:", res)
		return
	}

	clog.debug("ceuvon started. Press Escape or F4 to close.")
	if res = game_loop(&apd); res != .Success {
		clog.error("Game loop terminated with error:", res)
	}
}

init_app :: proc(apd: ^AppData) -> (apr: AppResultType) {
	clog.info("Initializing ceuvon...")
	init_graphics(apd) or_return
	init_audio()
	init_world(apd) or_return
	init_gui(&apd.gui, apd.device, apd.window) or_return
	init_session(apd) or_return
	clog.info("ceuvon initialized.")
	return
}

destroy_app :: proc(apd: ^AppData) {
	clog.info("Destroying ceuvon...")
	destroy_session(&apd.session)
	destroy_audio()
	destroy_world(&apd.world, apd.window)
	destroy_gui(&apd.gui, apd.device)
	destroy_graphics(apd)
	clog.info("ceuvon destroyed.")
}

game_loop :: proc(apd: ^AppData) -> (apr: AppResultType) {
	using gt := &apd.gt

	gt.start = time.now()
	gt.latest = gt.start

	for {
		now := time.now()
		gt.delta = time.diff(gt.latest, now)
		gt.deltaf = cast(f32)gt.delta / cast(f32)time.Second
		gt.total = time.diff(gt.start, now)
		gt.totalf = cast(f32)gt.total / cast(f32)time.Second
		gt.latest = now
		gt.frame_count += 1

		if update_input(apd) {
			break
		}
		poll_session(&apd.session)

		update_mark := time.tick_now()
		update_world(&apd.world, apd.gt, apd.window)
		update_dt := time.tick_since(update_mark)

		render_mark := time.tick_now()
		render_frame(apd) or_return
		render_dt := time.tick_since(render_mark)

		gt.update_accum += update_dt
		gt.render_accum += render_dt
		gt.timing_frames += 1
		gt.timing_window += gt.deltaf
		if gt.timing_window >= GUI_FPS_INTERVAL && gt.timing_frames > 0 {
			frames := f64(gt.timing_frames)
			gt.update_ms = f32(f64(i64(gt.update_accum)) / frames / f64(time.Millisecond))
			gt.render_ms = f32(f64(i64(gt.render_accum)) / frames / f64(time.Millisecond))
			gt.update_accum = 0
			gt.render_accum = 0
			gt.timing_frames = 0
			gt.timing_window = 0
		}
	}
	return
}

init_graphics :: proc(apd: ^AppData) -> (apr: AppResultType) {
	if !sdl.Init({.VIDEO}) {
		clog.error("SDL_Init failed:", sdl.GetError())
		apr = .InitializationFailure
		return
	}

	apd.window = sdl.CreateWindow("ceuvon", 1920, 1080, {.MAXIMIZED, .BORDERLESS, .FULLSCREEN})
	if apd.window == nil {
		clog.error("Failed to create window:", sdl.GetError())
		apr = .InitializationFailure
		return
	}

	apd.device = sdl.CreateGPUDevice({.SPIRV}, true, nil)
	if apd.device == nil {
		clog.error("Failed to create GPU device:", sdl.GetError())
		apr = .InitializationFailure
		return
	}

	if !sdl.ClaimWindowForGPUDevice(apd.device, apd.window) {
		clog.error("Failed to claim window for GPU device:", sdl.GetError())
		apr = .InitializationFailure
		return
	}

	if !sdl.SetGPUSwapchainParameters(apd.device, apd.window, .SDR, .VSYNC) {
		clog.error("Failed to set swapchain parameters:", sdl.GetError())
		apr = .InitializationFailure
		return
	}

	clog.info("GPU device:", sdl.GetGPUDeviceDriver(apd.device))
	return
}

destroy_graphics :: proc(apd: ^AppData) {
	if apd.device != nil {
		_ = sdl.WaitForGPUIdle(apd.device)
		if apd.window != nil {
			sdl.ReleaseWindowFromGPUDevice(apd.device, apd.window)
		}
		sdl.DestroyGPUDevice(apd.device)
		apd.device = nil
	}
	if apd.window != nil {
		sdl.DestroyWindow(apd.window)
		apd.window = nil
	}
	sdl.Quit()
}

update_input :: proc(apd: ^AppData) -> (do_end_loop: bool) {
	event: sdl.Event
	for sdl.PollEvent(&event) {
		#partial switch event.type {
		case .QUIT:
			return true
		case .KEY_DOWN:
			#partial switch event.key.scancode {
			case .ESCAPE, .F4:
				return true
			}
		case .MOUSE_BUTTON_DOWN:
			if event.button.button == sdl.BUTTON_LEFT && event.button.down {
				if gui_button_hit(&apd.gui, apd.window, event.button.x, event.button.y) {
					session_on_button(&apd.session)
				}
			}
		}
	}
	return false
}

render_frame :: proc(apd: ^AppData) -> (apr: AppResultType) {
	cmd := sdl.AcquireGPUCommandBuffer(apd.device)
	if cmd == nil {
		clog.error("Failed to acquire command buffer:", sdl.GetError())
		apr = .RenderFailure
		return
	}

	swapchain: ^sdl.GPUTexture
	width, height: u32
	if !sdl.WaitAndAcquireGPUSwapchainTexture(cmd, apd.window, &swapchain, &width, &height) {
		clog.error("Failed to acquire swapchain texture:", sdl.GetError())
		_ = sdl.CancelGPUCommandBuffer(cmd)
		apr = .RenderFailure
		return
	}

	if swapchain == nil || width == 0 || height == 0 {
		if !sdl.SubmitGPUCommandBuffer(cmd) {
			clog.error("Failed to submit empty command buffer:", sdl.GetError())
			apr = .RenderFailure
		}
		return
	}

	if err := ensure_world_depth(&apd.world, width, height); err != .Success {
		_ = sdl.CancelGPUCommandBuffer(cmd)
		apr = err
		return
	}

	color := sdl.GPUColorTargetInfo{
		texture = swapchain,
		clear_color = {15.0 / 255.0, 16.0 / 255.0, 20.0 / 255.0, 1},
		load_op = .CLEAR,
		store_op = .STORE,
		cycle = true,
	}
	depth := sdl.GPUDepthStencilTargetInfo{
		texture = apd.world.depth_texture,
		clear_depth = 1,
		load_op = .CLEAR,
		store_op = .DONT_CARE,
		stencil_load_op = .DONT_CARE,
		stencil_store_op = .DONT_CARE,
		cycle = true,
	}
	pass := sdl.BeginGPURenderPass(cmd, &color, 1, &depth)
	if pass == nil {
		clog.error("Failed to begin render pass:", sdl.GetError())
		_ = sdl.CancelGPUCommandBuffer(cmd)
		apr = .RenderFailure
		return
	}

	apr = render_world(&apd.world, cmd, pass, width, height)
	sdl.EndGPURenderPass(pass)
	if apr != .Success {
		_ = sdl.CancelGPUCommandBuffer(cmd)
		return
	}

	// 2D GUI after the 3D world. The FPS counter is the first element, top right.
	apr = render_gui(apd, cmd, swapchain, width, height)
	if apr != .Success {
		_ = sdl.CancelGPUCommandBuffer(cmd)
		return
	}

	if !sdl.SubmitGPUCommandBuffer(cmd) {
		clog.error("Failed to submit command buffer:", sdl.GetError())
		apr = .RenderFailure
		return
	}
	return
}
