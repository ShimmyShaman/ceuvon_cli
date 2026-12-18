package main

import "core:fmt"
import "core:math"

import easy_font "vendor:stb/easy_font"
import sdl "vendor:sdl3"

import clog "logging"

// Immediate-mode 2D overlay drawn from render_frame after the 3D world.
// The FPS counter is pinned to the top right.

GUI_FPS_INTERVAL :: f32(0.5)
GUI_FONT_SCALE :: f32(3)
GUI_STATUS_SCALE :: f32(1.5)
GUI_MARGIN :: f32(18)
GUI_PAD :: f32(12)
GUI_STATUS_PAD :: f32(8)
GUI_MAX_QUADS :: 1024
GUI_MAX_VERTICES :: GUI_MAX_QUADS * 6 + 6

GUIVertex :: struct {
	position: [2]f32,
	color:    [4]f32,
}

#assert(size_of(GUIVertex) == 24)
#assert(offset_of(GUIVertex, color) == 8)

GUI :: struct {
	vertices:      [dynamic]GUIVertex,
	displayed_fps: f32,
	sample_frames: int,
	sample_time:   f32,
	pointer_down:  bool,
	screen_w:      u32,
	screen_h:      u32,
	button_x:      f32,
	button_y:      f32,
	button_w:      f32,
	button_h:      f32,
}

init_gui :: proc(gui: ^GUI) -> (apr: AppResultType) {
	gui.vertices = make([dynamic]GUIVertex, 0, GUI_MAX_VERTICES)
	clog.info("2D GUI ready. FPS / lobby status / character list overlays are enabled.")
	return
}

destroy_gui :: proc(gui: ^GUI) {
	delete(gui.vertices)
	gui.vertices = nil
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

prepare_gui :: proc(apd: ^AppData, width, height: u32) -> (apr: AppResultType) {
	gui := &apd.gui
	if width == 0 || height == 0 {
		clear(&gui.vertices)
		return
	}

	sample_gui_fps(gui, apd.gt.deltaf)
	build_gui_vertices(gui, width, height, apd.gt.update_ms, apd.gt.render_ms, &apd.session)
	if len(gui.vertices) > GUI_MAX_VERTICES {
		clog.error("GUI vertex buffer is too small for this frame")
		apr = .RenderFailure
	}
	return
}

@(private = "file")
build_gui_vertices :: proc(gui: ^GUI, width, height: u32, update_ms, render_ms: f32, session: ^ClientSession) {
	gui.screen_w = width
	gui.screen_h = height
	clear(&gui.vertices)
	append_fps_counter(&gui.vertices, gui.displayed_fps, update_ms, render_ms, width, height)
	lobby := session.screen == .Lobby
	x, y, w, h := session_button_rect(width, height, lobby)
	gui.button_x = x
	gui.button_y = y
	gui.button_w = w
	gui.button_h = h
	append_session_button(&gui.vertices, session_button_label(session), x, y, w, h)
	if lobby {
		append_lobby_status(&gui.vertices, session, width, height)
		append_character_list(&gui.vertices, session, width, height)
	}
}

// The connect button stays centered. In the lobby the disconnect button sits on the middle of the left side.
session_button_rect :: proc(width, height: u32, lobby: bool) -> (x, y, w, h: f32) {
	w = 360
	h = 88
	y = max((f32(height) - h) * 0.5, 0)
	if lobby {
		x = GUI_MARGIN
		return
	}
	x = max((f32(width) - w) * 0.5, 0)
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
append_lobby_status :: proc(vertices: ^[dynamic]GUIVertex, session: ^ClientSession, width, height: u32) {
	latency_buf, population_buf: [40]u8
	latency_label: string
	population_label: string
	if session.have_status {
		if session.latency_ms < 1 {
			latency_label = "<1 ms"
		} else {
			latency_label = fmt.bprintf(latency_buf[:], "%d ms", session.latency_ms)
		}
		if session.population == 1 {
			population_label = "1 user"
		} else {
			population_label = fmt.bprintf(population_buf[:], "%d users", session.population)
		}
	} else {
		latency_label = "-- ms"
		population_label = "-- users"
	}

	scale := GUI_STATUS_SCALE
	population_w := f32(easy_font.width(population_label)) * scale
	latency_w := f32(easy_font.width(latency_label)) * scale
	line_h := max(f32(easy_font.height(population_label)), f32(easy_font.height(latency_label))) * scale
	text_w := max(population_w, latency_w)
	panel_w := text_w + GUI_STATUS_PAD * 2
	panel_h := line_h * 2 + GUI_STATUS_PAD * 2
	panel_x := GUI_MARGIN
	panel_y := max(f32(0), f32(height) - GUI_MARGIN - panel_h)
	text_x := panel_x + GUI_STATUS_PAD
	text_y := panel_y + GUI_STATUS_PAD

	append_gui_quad(vertices, panel_x, panel_y, panel_w, panel_h, {0.05, 0.06, 0.08, 0.82})
	append_gui_text(vertices, text_x, text_y, population_label, scale)
	append_gui_text(vertices, text_x, text_y + line_h, latency_label, scale)
}

@(private = "file")
append_character_list :: proc(vertices: ^[dynamic]GUIVertex, session: ^ClientSession, width, height: u32) {
	scale := GUI_STATUS_SCALE
	title := "Characters"
	status: string
	status_buf: [96]u8
	if session.auth_error != "" {
		status = fmt.bprintf(status_buf[:], "Auth failed: %s", session.auth_error)
	} else if session.awaiting_auth {
		status = "Authenticating..."
	} else if session.awaiting_chars {
		status = "Loading characters..."
	} else if !session.authenticated {
		status = "Waiting for auth"
	} else if !session.have_characters {
		status = "No character list"
	} else if len(session.characters) == 0 {
		status = "No characters"
	} else {
		status = ""
	}

	line_count := 1
	if status != "" {
		line_count += 1
	} else {
		line_count += len(session.characters)
	}
	if session.player_uuid != "" {
		line_count += 1
	}

	title_h := f32(easy_font.height(title)) * scale
	line_h := title_h
	text_w := f32(easy_font.width(title)) * scale
	if status != "" {
		text_w = max(text_w, f32(easy_font.width(status)) * scale)
	}
	for ch in session.characters {
		text_w = max(text_w, f32(easy_font.width(ch.name)) * scale)
	}
	uuid_label_buf: [80]u8
	uuid_label: string
	if session.player_uuid != "" {
		uuid_label = fmt.bprintf(uuid_label_buf[:], "id %s", session.player_uuid)
		text_w = max(text_w, f32(easy_font.width(uuid_label)) * scale)
	}

	panel_w := text_w + GUI_STATUS_PAD * 2
	panel_h := line_h * f32(line_count) + GUI_STATUS_PAD * 2
	panel_x := max(f32(0), f32(width) - GUI_MARGIN - panel_w)
	panel_y := max(f32(0), (f32(height) - panel_h) * 0.5)
	text_x := panel_x + GUI_STATUS_PAD
	text_y := panel_y + GUI_STATUS_PAD

	append_gui_quad(vertices, panel_x, panel_y, panel_w, panel_h, {0.05, 0.06, 0.08, 0.82})
	append_gui_text(vertices, text_x, text_y, title, scale)
	row := f32(1)
	if uuid_label != "" {
		append_gui_text(vertices, text_x, text_y + line_h * row, uuid_label, scale)
		row += 1
	}
	if status != "" {
		append_gui_text(vertices, text_x, text_y + line_h * row, status, scale)
		return
	}
	for ch in session.characters {
		append_gui_text(vertices, text_x, text_y + line_h * row, ch.name, scale)
		row += 1
	}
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
