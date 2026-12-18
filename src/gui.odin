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
GUI_MAX_QUADS :: 4096
GUI_MAX_VERTICES :: GUI_MAX_QUADS * 6 + 6
GUI_TEXT_QUADS :: 512

CHAR_PANEL_W :: f32(460)
CHAR_PANEL_PAD :: f32(14)
CHAR_ROW_H :: f32(108)
CHAR_ROW_GAP :: f32(10)
CHAR_BORDER :: f32(3)
CHAR_CREATE_BTN_W :: f32(220)
CHAR_CREATE_BTN_H :: f32(52)
CHAR_SCROLL_W :: f32(6)

GUI_COLOR_PANEL :: [4]f32{0.08, 0.085, 0.09, 0.94}
GUI_COLOR_ROW :: [4]f32{0.12, 0.125, 0.13, 1}
GUI_COLOR_SELECT :: [4]f32{0.92, 0.78, 0.18, 1}
GUI_COLOR_TYPE :: [4]f32{0.55, 0.72, 0.92, 1}
GUI_COLOR_INFO :: [4]f32{0.82, 0.72, 0.38, 1}
GUI_COLOR_TEXT :: [4]f32{0.93, 0.94, 0.96, 1}
GUI_COLOR_BTN :: [4]f32{0.22, 0.23, 0.25, 1}
GUI_COLOR_SCROLL :: [4]f32{0.35, 0.36, 0.38, 1}

GUIVertex :: struct {
	position: [2]f32,
	color:    [4]f32,
}

#assert(size_of(GUIVertex) == 24)
#assert(offset_of(GUIVertex, color) == 8)

GUI :: struct {
	vertices:         [dynamic]GUIVertex,
	displayed_fps:    f32,
	sample_frames:    int,
	sample_time:      f32,
	pointer_down:     bool,
	screen_w:         u32,
	screen_h:         u32,
	button_x:         f32,
	button_y:         f32,
	button_w:         f32,
	button_h:         f32,
	char_panel_x:     f32,
	char_panel_y:     f32,
	char_panel_w:     f32,
	char_panel_h:     f32,
	char_list_active: bool,
	create_btn_x:     f32,
	create_btn_y:     f32,
	create_btn_w:     f32,
	create_btn_h:     f32,
	create_btn_on:    bool,
	row_count:        int,
	row_x:            [MAX_CHARACTERS + 1]f32,
	row_y:            [MAX_CHARACTERS + 1]f32,
	row_w:            [MAX_CHARACTERS + 1]f32,
	row_h:            [MAX_CHARACTERS + 1]f32,
	row_index:        [MAX_CHARACTERS + 1]int, // absolute list index for each visible row slot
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
	gui.char_list_active = false
	gui.create_btn_on = false
	gui.row_count = 0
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
		append_character_list(gui, session, width, height)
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

gui_handle_lobby_click :: proc(gui: ^GUI, session: ^ClientSession, window: ^sdl.Window, mx, my: f32) -> bool {
	if !gui.char_list_active {
		return false
	}
	px, py, ok := mouse_to_pixels(window, mx, my)
	if !ok {
		return false
	}

	if gui.create_btn_on &&
	   px >= gui.create_btn_x &&
	   py >= gui.create_btn_y &&
	   px < gui.create_btn_x + gui.create_btn_w &&
	   py < gui.create_btn_y + gui.create_btn_h {
		create_idx := session_create_row_index(session)
		if create_idx >= 0 && session.char_selected == create_idx {
			session_request_create_character(session)
		}
		return true
	}

	for i in 0 ..< gui.row_count {
		if px >= gui.row_x[i] &&
		   py >= gui.row_y[i] &&
		   px < gui.row_x[i] + gui.row_w[i] &&
		   py < gui.row_y[i] + gui.row_h[i] {
			session.char_selected = gui.row_index[i]
			return true
		}
	}

	if px >= gui.char_panel_x &&
	   py >= gui.char_panel_y &&
	   px < gui.char_panel_x + gui.char_panel_w &&
	   py < gui.char_panel_y + gui.char_panel_h {
		return true
	}
	return false
}

gui_handle_lobby_wheel :: proc(session: ^ClientSession, dy: f32) {
	entries := session_list_entry_count(session)
	if entries <= CHAR_LIST_VISIBLE_ROWS {
		session.char_scroll = 0
		return
	}
	step := 1
	if dy > 0 {
		session.char_scroll -= step
	} else if dy < 0 {
		session.char_scroll += step
	}
	max_scroll := max(0, entries - CHAR_LIST_VISIBLE_ROWS)
	if session.char_scroll < 0 {
		session.char_scroll = 0
	}
	if session.char_scroll > max_scroll {
		session.char_scroll = max_scroll
	}
}

@(private = "file")
append_session_button :: proc(vertices: ^[dynamic]GUIVertex, label: string, x, y, w, h: f32) {
	append_gui_quad(vertices, x, y, w, h, {0.24, 0.38, 0.58, 1})
	text_w := f32(easy_font.width(label)) * GUI_FONT_SCALE
	text_h := f32(easy_font.height(label)) * GUI_FONT_SCALE
	append_gui_text_color(vertices, x + (w - text_w) * 0.5, y + (h - text_h) * 0.5, label, GUI_FONT_SCALE, GUI_COLOR_TEXT)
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
	append_gui_text_color(vertices, text_x, text_y, population_label, scale, GUI_COLOR_TEXT)
	append_gui_text_color(vertices, text_x, text_y + line_h, latency_label, scale, GUI_COLOR_TEXT)
}

@(private = "file")
append_character_list :: proc(gui: ^GUI, session: ^ClientSession, width, height: u32) {
	vertices := &gui.vertices
	status_buf: [96]u8
	status: string
	if session.auth_error != "" {
		status = fmt.bprintf(status_buf[:], "Auth failed: %s", session.auth_error)
	} else if session.awaiting_auth {
		status = "Authenticating..."
	} else if session.awaiting_chars {
		status = "Loading characters..."
	} else if !session.authenticated || !session.have_characters {
		status = "Waiting for characters..."
	} else if session.create_error != "" {
		status = fmt.bprintf(status_buf[:], "%s", session.create_error)
	} else if session.awaiting_create {
		status = "Creating..."
	}

	entries := session_list_entry_count(session)
	show_list := session.have_characters && session.authenticated
	visible := min(CHAR_LIST_VISIBLE_ROWS, max(entries, 1 if show_list else 0))
	if !show_list {
		visible = 1
	}

	panel_w := CHAR_PANEL_W
	content_h := CHAR_PANEL_PAD * 2 + f32(visible) * CHAR_ROW_H + f32(max(visible - 1, 0)) * CHAR_ROW_GAP
	if status != "" && !show_list {
		content_h = CHAR_PANEL_PAD * 2 + 48
	}
	panel_h := content_h
	panel_x := max(f32(0), (f32(width) - panel_w) * 0.5)
	panel_y := max(f32(0), (f32(height) - panel_h) * 0.5)

	gui.char_list_active = true
	gui.char_panel_x = panel_x
	gui.char_panel_y = panel_y
	gui.char_panel_w = panel_w
	gui.char_panel_h = panel_h

	append_gui_quad(vertices, panel_x, panel_y, panel_w, panel_h, GUI_COLOR_PANEL)

	if !show_list {
		if status != "" {
			scale := GUI_STATUS_SCALE
			tw := f32(easy_font.width(status)) * scale
			th := f32(easy_font.height(status)) * scale
			append_gui_text_color(
				vertices,
				panel_x + (panel_w - tw) * 0.5,
				panel_y + (panel_h - th) * 0.5,
				status,
				scale,
				GUI_COLOR_TEXT,
			)
		}
		return
	}

	session_clamp_character_selection(session)
	create_idx := session_create_row_index(session)
	name_scale := f32(2.2)
	meta_scale := f32(1.45)
	btn_scale := f32(1.8)

	for slot in 0 ..< visible {
		abs_i := session.char_scroll + slot
		if abs_i >= entries {
			break
		}
		row_x := panel_x + CHAR_PANEL_PAD
		row_y := panel_y + CHAR_PANEL_PAD + f32(slot) * (CHAR_ROW_H + CHAR_ROW_GAP)
		row_w := panel_w - CHAR_PANEL_PAD * 2 - CHAR_SCROLL_W - 8
		row_h := CHAR_ROW_H
		selected := abs_i == session.char_selected

		if selected {
			append_gui_quad(vertices, row_x, row_y, row_w, row_h, GUI_COLOR_SELECT)
			append_gui_quad(
				vertices,
				row_x + CHAR_BORDER,
				row_y + CHAR_BORDER,
				row_w - CHAR_BORDER * 2,
				row_h - CHAR_BORDER * 2,
				GUI_COLOR_ROW,
			)
		} else {
			append_gui_quad(vertices, row_x, row_y, row_w, row_h, GUI_COLOR_ROW)
		}

		gui.row_x[gui.row_count] = row_x
		gui.row_y[gui.row_count] = row_y
		gui.row_w[gui.row_count] = row_w
		gui.row_h[gui.row_count] = row_h
		gui.row_index[gui.row_count] = abs_i
		gui.row_count += 1

		inner_x := row_x + 18
		inner_y := row_y + 16

		if create_idx >= 0 && abs_i == create_idx {
			btn_w := CHAR_CREATE_BTN_W
			btn_h := CHAR_CREATE_BTN_H
			btn_x := row_x + (row_w - btn_w) * 0.5
			btn_y := row_y + (row_h - btn_h) * 0.5
			append_gui_quad(vertices, btn_x, btn_y, btn_w, btn_h, GUI_COLOR_BTN)
			label := "CREATE NEW"
			if session.awaiting_create {
				label = "CREATING..."
			}
			tw := f32(easy_font.width(label)) * btn_scale
			th := f32(easy_font.height(label)) * btn_scale
			append_gui_text_color(vertices, btn_x + (btn_w - tw) * 0.5, btn_y + (btn_h - th) * 0.5, label, btn_scale, GUI_COLOR_TEXT)
			if selected {
				gui.create_btn_on = true
				gui.create_btn_x = btn_x
				gui.create_btn_y = btn_y
				gui.create_btn_w = btn_w
				gui.create_btn_h = btn_h
			}
			continue
		}

		if abs_i < 0 || abs_i >= len(session.characters) {
			continue
		}
		ch := session.characters[abs_i]
		name := ch.name
		append_gui_text_color(vertices, inner_x, inner_y, name, name_scale, GUI_COLOR_TEXT)
		line1 := inner_y + f32(easy_font.height(name)) * name_scale + 8

		type_label := "TYPE:"
		append_gui_text_color(vertices, inner_x, line1, type_label, meta_scale, GUI_COLOR_TYPE)
		type_w := f32(easy_font.width(type_label)) * meta_scale
		type_val := ch.type if len(ch.type) > 0 else "-"
		append_gui_text_color(vertices, inner_x + type_w + 10, line1, type_val, meta_scale, GUI_COLOR_TEXT)
		line2 := line1 + f32(easy_font.height(type_label)) * meta_scale + 4

		info_label := "INFO:"
		append_gui_text_color(vertices, inner_x, line2, info_label, meta_scale, GUI_COLOR_INFO)
		info_w := f32(easy_font.width(info_label)) * meta_scale
		info_val := ch.info if len(ch.info) > 0 else "-"
		append_gui_text_color(vertices, inner_x + info_w + 10, line2, info_val, meta_scale, GUI_COLOR_TEXT)
	}

	if entries > CHAR_LIST_VISIBLE_ROWS {
		track_x := panel_x + panel_w - CHAR_PANEL_PAD - CHAR_SCROLL_W
		track_y := panel_y + CHAR_PANEL_PAD
		track_h := panel_h - CHAR_PANEL_PAD * 2
		append_gui_quad(vertices, track_x, track_y, CHAR_SCROLL_W, track_h, {0.05, 0.05, 0.055, 1})
		max_scroll := entries - CHAR_LIST_VISIBLE_ROWS
		thumb_h := max(track_h * f32(CHAR_LIST_VISIBLE_ROWS) / f32(entries), 24)
		thumb_y := track_y
		if max_scroll > 0 {
			thumb_y = track_y + (track_h - thumb_h) * f32(session.char_scroll) / f32(max_scroll)
		}
		append_gui_quad(vertices, track_x, thumb_y, CHAR_SCROLL_W, thumb_h, GUI_COLOR_SCROLL)
	}

	if status != "" && (session.create_error != "" || session.awaiting_create) {
		scale := GUI_STATUS_SCALE
		tw := f32(easy_font.width(status)) * scale
		append_gui_text_color(
			vertices,
			panel_x + (panel_w - tw) * 0.5,
			panel_y + panel_h + 8,
			status,
			scale,
			GUI_COLOR_INFO,
		)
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
	append_gui_text_color(vertices, text_x, text_y, fps_label, GUI_FONT_SCALE, GUI_COLOR_TEXT)
	append_gui_text_color(vertices, text_x, text_y + line_h, update_label, GUI_FONT_SCALE, GUI_COLOR_TEXT)
	append_gui_text_color(vertices, text_x, text_y + line_h * 2, render_label, GUI_FONT_SCALE, GUI_COLOR_TEXT)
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
mouse_to_pixels :: proc(window: ^sdl.Window, mx, my: f32) -> (x, y: f32, ok: bool) {
	ww, wh: i32
	pw, ph: i32
	if !sdl.GetWindowSize(window, &ww, &wh) || !sdl.GetWindowSizeInPixels(window, &pw, &ph) || ww <= 0 || wh <= 0 {
		return
	}
	return mx * f32(pw) / f32(ww), my * f32(ph) / f32(wh), true
}

@(private = "file")
append_gui_text_color :: proc(vertices: ^[dynamic]GUIVertex, x, y: f32, label: string, scale: f32, color: [4]f32) {
	if len(label) == 0 {
		return
	}

	quads: [GUI_TEXT_QUADS]easy_font.Quad
	r := u8(math.clamp(color[0] * 255, 0, 255))
	g := u8(math.clamp(color[1] * 255, 0, 255))
	b := u8(math.clamp(color[2] * 255, 0, 255))
	a := u8(math.clamp(color[3] * 255, 0, 255))
	quad_count := easy_font.print(x, y, label, {r, g, b, a}, quads[:], scale)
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
