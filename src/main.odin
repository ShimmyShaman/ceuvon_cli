package main

import "core:os"
import "core:path/filepath"
import "core:strings"
import "core:time"

import sdl "vendor:sdl3"

import clog "shared:logging"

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
	if len(os.args) > 0 {
		exe_dir := filepath.dir(os.args[0])
		if exe_dir != "" {
			_ = os.set_working_directory(exe_dir)
		}
	}
	clog.info("Initializing ceuvon...")
	apd.config = parse_client_config()
	clog.info("Mock identity:", MOCK_ALIAS_PREFIX, apd.config.mock_id)
	init_graphics(apd) or_return
	init_audio()
	init_world(apd) or_return
	init_gui(&apd.gui) or_return
	init_session(apd) or_return
	clog.info("ceuvon initialized.")
	return
}

destroy_app :: proc(apd: ^AppData) {
	clog.info("Destroying ceuvon...")
	destroy_session(&apd.session)
	destroy_client_config(&apd.config)
	destroy_audio()
	destroy_world(&apd.world)
	destroy_gui(&apd.gui)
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
		sync_rts_session(apd)

		update_mark := time.tick_now()
		w, h: i32
		aspect: f32 = 1280.0 / 720.0
		if apd.window != nil && sdl.GetWindowSizeInPixels(apd.window, &w, &h) && h > 0 {
			aspect = f32(w) / f32(h)
		}
		update_world(&apd.world, apd.gt, aspect, apd.window, apd.session.screen == .Rts)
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

	props := sdl.GetWindowProperties(apd.window)
	hwnd := sdl.GetPointerProperty(props, sdl.PROP_WINDOW_WIN32_HWND_POINTER, nil)
	pw, ph: i32
	if !sdl.GetWindowSizeInPixels(apd.window, &pw, &ph) || pw <= 0 || ph <= 0 {
		pw, ph = 1920, 1080
	}
	if ceuvon_render_init(hwnd, u32(pw), u32(ph)) == 0 {
		clog.error("Failed to create The Forge renderer:", cstring_to_string(ceuvon_render_last_error()))
		apr = .InitializationFailure
		return
	}

	clog.info("Renderer: The Forge, DirectX 12, hardware visibility buffer")
	return
}

destroy_graphics :: proc(apd: ^AppData) {
	ceuvon_render_shutdown()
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
			case .ESCAPE:
				if apd.session.screen == .Rts {
					if rts_handle_escape(&apd.world.rts) {
						session_leave_rts(&apd.session)
					}
					continue
				}
				if apd.session.screen == .Lobby && (apd.session.create_overlay || apd.session.name_overlay) {
					session_close_create_overlay(&apd.session)
					continue
				}
				if apd.session.screen == .Lobby && apd.session.delete_overlay {
					session_close_delete_overlay(&apd.session)
					continue
				}
				if apd.session.screen == .Lobby && apd.session.loadout_overlay {
					session_close_loadout_overlay(&apd.session)
					continue
				}
				return true
			case .BACKSPACE, .KP_BACKSPACE:
				if apd.session.screen == .Lobby && apd.session.name_overlay {
					session_backspace_create_name(&apd.session)
					continue
				}
			case .RETURN, .KP_ENTER:
				if apd.session.screen == .Lobby && apd.session.name_overlay {
					session_confirm_create_character(&apd.session)
					continue
				}
			case .F4:
				return true
			}
		case .TEXT_INPUT:
			if apd.session.screen == .Lobby && apd.session.name_overlay && event.text.text != nil {
				session_append_create_name(&apd.session, string(event.text.text))
			}
		case .MOUSE_BUTTON_DOWN:
			if apd.session.screen == .Rts {
				px, py, ok := mouse_pixels_from_window(apd.window, event.button.x, event.button.y)
				if !ok {
					continue
				}
				if event.button.button == sdl.BUTTON_LEFT {
					if gui_handle_rts_click(&apd.gui, &apd.world.rts, px, py) {
						continue
					}
					rts_handle_left_down(&apd.world.rts, &apd.world.camera, px, py)
				} else if event.button.button == sdl.BUTTON_RIGHT {
					rts_handle_right_down(&apd.world.rts, &apd.world.camera, px, py)
				}
				continue
			}
			if event.button.button == sdl.BUTTON_LEFT && event.button.down {
				if apd.session.screen == .Lobby &&
				   gui_handle_lobby_click(&apd.gui, &apd.session, apd.window, event.button.x, event.button.y) {
					continue
				}
				if session_any_overlay(&apd.session) {
					continue
				}
				if gui_button_hit(&apd.gui, apd.window, event.button.x, event.button.y) {
					session_on_button(&apd.session)
				}
			}
		case .MOUSE_BUTTON_UP:
			if apd.session.screen == .Rts && event.button.button == sdl.BUTTON_LEFT {
				px, py, ok := mouse_pixels_from_window(apd.window, event.button.x, event.button.y)
				if ok {
					shift := sdl.GetModState() & {.LSHIFT, .RSHIFT} != {}
					rts_handle_left_up(&apd.world.rts, &apd.world.camera, px, py, shift)
				}
			}
		case .MOUSE_MOTION:
			if apd.session.screen == .Rts {
				px, py, ok := mouse_pixels_from_window(apd.window, event.motion.x, event.motion.y)
				if ok {
					rts_handle_mouse_move(&apd.world.rts, px, py)
				}
			}
		case .MOUSE_WHEEL:
			if apd.session.screen == .Rts {
				rts_handle_wheel(&apd.world.rts, event.wheel.y)
			} else if apd.session.screen == .Lobby {
				gui_handle_lobby_wheel(&apd.session, event.wheel.y)
			}
		}
	}
	sync_name_text_input(apd)
	return false
}

sync_name_text_input :: proc(apd: ^AppData) {
	if apd.window == nil {
		return
	}
	want := apd.session.screen == .Lobby && apd.session.name_overlay
	active := sdl.TextInputActive(apd.window)
	if want && !active {
		_ = sdl.StartTextInput(apd.window)
	} else if !want && active {
		_ = sdl.StopTextInput(apd.window)
	}
}

render_frame :: proc(apd: ^AppData) -> (apr: AppResultType) {
	w, h: i32
	if apd.window == nil || !sdl.GetWindowSizeInPixels(apd.window, &w, &h) || w <= 0 || h <= 0 {
		return
	}

	prepare_gui(apd, u32(w), u32(h)) or_return
	gui := raw_data(apd.gui.vertices[:]) if len(apd.gui.vertices) > 0 else nil
	view_proj := camera_view_proj(&apd.world.camera)
	mesh := &apd.world.mesh
	verts := raw_data(mesh.vertices[:]) if len(mesh.vertices) > 0 else nil
	indices := raw_data(mesh.indices[:]) if len(mesh.indices) > 0 else nil
	tris := raw_data(mesh.triangles[:]) if len(mesh.triangles) > 0 else nil
	if ceuvon_render_frame(
		raw_data(&view_proj),
		raw_data(&apd.world.model),
		verts,
		u32(len(mesh.vertices)),
		indices,
		u32(len(mesh.indices)),
		tris,
		u32(len(mesh.triangles)),
		gui,
		u32(len(apd.gui.vertices)),
		u32(w),
		u32(h),
	) == 0 {
		clog.error("Forge frame failed:", cstring_to_string(ceuvon_render_last_error()))
		apr = .RenderFailure
	}
	return
}

sync_rts_session :: proc(apd: ^AppData) {
	if apd.session.screen == .Rts {
		if !apd.world.rts.active {
			rts_start(&apd.world.rts)
		}
		apd.world.rts.session = &apd.session
		if apd.session.have_rts_state {
			rts_apply_state(&apd.world.rts, apd.session.rts_state[:apd.session.rts_state_len])
			apd.session.have_rts_state = false
		}
		return
	}
	if apd.world.rts.active {
		rts_stop(&apd.world.rts)
	}
}

@(private)
cstring_to_string :: proc(text: cstring) -> string {
	if text == nil {
		return ""
	}
	return strings.clone_from_cstring(text)
}
