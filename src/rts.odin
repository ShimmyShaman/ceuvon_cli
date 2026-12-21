package main

import "core:math"
import la "core:math/linalg"
import "core:mem"

import sdl "vendor:sdl3"

import clog "shared:logging"

// Client RTS view. Authoritative match state arrives in RTS_STATE snapshots.
// Selection, camera, and the build ghost stay local. Orders go out as RTS_CMD.

RTS_MAP_HALF :: f32(24)
RTS_START_LIFE :: f32(100)
RTS_START_POP_CAP :: 5
RTS_HOUSE_POP :: 1
RTS_MAX_UNITS :: 40
RTS_MAX_ENEMIES :: 40
RTS_MAX_BUILDINGS :: 24
RTS_MAX_NODES :: 24
RTS_SELECT_RADIUS :: f32(0.7)

UnitKind :: enum {
	Villager,
}

EnemyKind :: enum {
	Raider,
}

BuildingKind :: enum {
	None,
	House,
	GathererHut,
}

ResourceKind :: enum {
	None,
	Wood,
	Stone,
	Food,
}

NodeKind :: enum {
	Tree,
	Stone,
	Berries,
}

RtsUnit :: struct {
	alive:    bool,
	kind:     UnitKind,
	pos:      [3]f32,
	hp:       f32,
	hp_max:   f32,
	selected: bool,
}

RtsEnemy :: struct {
	alive:  bool,
	pos:    [3]f32,
	hp:     f32,
	hp_max: f32,
}

RtsBuilding :: struct {
	alive:    bool,
	kind:     BuildingKind,
	pos:      [3]f32,
	hp:       f32,
	selected: bool,
	training: UnitKind,
	busy:     bool,
}

RtsNode :: struct {
	alive:  bool,
	kind:   NodeKind,
	pos:    [3]f32,
	amount: int,
	max:    int,
}

Rts :: struct {
	active:          bool,
	defeated:        bool,
	have_state:      bool,
	time:            f32,
	life:            f32,
	wood:            int,
	stone:           int,
	food:            int,
	tick:            u32,
	camera_target:   [3]f32,
	camera_yaw:      f32,
	camera_distance: f32,
	build_menu:      bool,
	placing:         BuildingKind,
	place_pos:       [3]f32,
	place_ok:        bool,
	units:           [RTS_MAX_UNITS]RtsUnit,
	enemies:         [RTS_MAX_ENEMIES]RtsEnemy,
	buildings:       [RTS_MAX_BUILDINGS]RtsBuilding,
	nodes:           [RTS_MAX_NODES]RtsNode,
	left_down:       bool,
	dragging:        bool,
	drag_x0:         f32,
	drag_y0:         f32,
	drag_x1:         f32,
	drag_y1:         f32,
	mouse_x:         f32,
	mouse_y:         f32,
	screen_w:        f32,
	screen_h:        f32,
	session:         ^ClientSession,
}

rts_start :: proc(rts: ^Rts) {
	session := rts.session
	rts^ = {}
	rts.active = true
	rts.life = RTS_START_LIFE
	rts.camera_target = {0, 0, 0}
	rts.camera_yaw = 0.7
	rts.camera_distance = 18
	rts.session = session
	clog.info("RTS view started, waiting for server state")
}

rts_stop :: proc(rts: ^Rts) {
	if rts.active {
		clog.info("RTS stopped")
	}
	rts^ = {}
}

rts_apply_state :: proc(rts: ^Rts, body: []u8) {
	if !rts.active || len(body) < 20 {
		return
	}
	selected_units: [RTS_MAX_UNITS]bool
	selected_buildings: [RTS_MAX_BUILDINGS]bool
	for i in 0 ..< RTS_MAX_UNITS {
		selected_units[i] = rts.units[i].selected
	}
	for i in 0 ..< RTS_MAX_BUILDINGS {
		selected_buildings[i] = rts.buildings[i].selected
	}

	rts.tick = u32(u32le_from(body[0:4]))
	rts.time = f32(u32(u32le_from(body[4:8]))) / 1000
	rts.life = f32(body[8])
	rts.defeated = body[9] != 0
	rts.wood = int(u16le_from(body[10:12]))
	rts.stone = int(u16le_from(body[12:14]))
	rts.food = int(u16le_from(body[14:16]))
	unit_n := int(body[16])
	enemy_n := int(body[17])
	building_n := int(body[18])
	node_n := int(body[19])

	rts.units = {}
	rts.enemies = {}
	rts.buildings = {}
	rts.nodes = {}

	offset := 20
	for i in 0 ..< unit_n {
		if offset + 7 > len(body) {
			return
		}
		slot := int(body[offset])
		if slot >= 0 && slot < RTS_MAX_UNITS {
			hp := f32(body[offset + 6])
			rts.units[slot] = {
				alive = true,
				kind = .Villager,
				pos = {rts_decode_pos(body[offset + 2:offset + 4]), 0, rts_decode_pos(body[offset + 4:offset + 6])},
				hp = hp,
				hp_max = 22,
				selected = selected_units[slot],
			}
		}
		offset += 7
	}
	for i in 0 ..< enemy_n {
		if offset + 6 > len(body) {
			return
		}
		slot := int(body[offset])
		if slot >= 0 && slot < RTS_MAX_ENEMIES {
			rts.enemies[slot] = {
				alive = true,
				pos = {rts_decode_pos(body[offset + 1:offset + 3]), 0, rts_decode_pos(body[offset + 3:offset + 5])},
				hp = f32(body[offset + 5]),
				hp_max = 30,
			}
		}
		offset += 6
	}
	for i in 0 ..< building_n {
		if offset + 8 > len(body) {
			return
		}
		slot := int(body[offset])
		if slot >= 0 && slot < RTS_MAX_BUILDINGS {
			kind := BuildingKind(body[offset + 1])
			rts.buildings[slot] = {
				alive = true,
				kind = kind,
				pos = {rts_decode_pos(body[offset + 2:offset + 4]), 0, rts_decode_pos(body[offset + 4:offset + 6])},
				hp = 80,
				selected = selected_buildings[slot],
			}
		}
		offset += 8
	}
	for i in 0 ..< node_n {
		if offset + 7 > len(body) {
			return
		}
		slot := int(body[offset])
		if slot >= 0 && slot < RTS_MAX_NODES {
			amount := int(body[offset + 6])
			rts.nodes[slot] = {
				alive = amount > 0,
				kind = NodeKind(body[offset + 1]),
				pos = {rts_decode_pos(body[offset + 2:offset + 4]), 0, rts_decode_pos(body[offset + 4:offset + 6])},
				amount = amount,
				max = amount,
			}
		}
		offset += 7
	}
	if !rts.have_state {
		clog.info("RTS state received from server, units", unit_n, "nodes", node_n)
	}
	rts.have_state = true
}

rts_pop_used :: proc(rts: ^Rts) -> int {
	n := 0
	for unit in rts.units {
		if unit.alive {
			n += 1
		}
	}
	return n
}

rts_pop_cap :: proc(rts: ^Rts) -> int {
	cap := RTS_START_POP_CAP
	for building in rts.buildings {
		if building.alive && building.kind == .House {
			cap += RTS_HOUSE_POP
		}
	}
	return cap
}

update_rts :: proc(rts: ^Rts, camera: ^Camera, dt: f32, aspect: f32, window: ^sdl.Window) {
	if !rts.active {
		return
	}
	if window != nil {
		w, h: i32
		if sdl.GetWindowSizeInPixels(window, &w, &h) && w > 0 && h > 0 {
			rts.screen_w = f32(w)
			rts.screen_h = f32(h)
			mx, my: f32
			buttons := sdl.GetMouseState(&mx, &my)
			px, py, ok := mouse_pixels_from_window(window, mx, my)
			if ok {
				rts.mouse_x = px
				rts.mouse_y = py
				if rts.left_down && .LEFT in buttons {
					rts_handle_mouse_move(rts, px, py)
				}
			}
		}
		rts_update_camera_input(rts, dt)
	}
	if rts.placing != .None {
		if hit, ok := rts_ground_hit(camera, rts.mouse_x, rts.mouse_y, rts.screen_w, rts.screen_h); ok {
			rts.place_pos = hit
			rts.place_ok = rts_can_place(rts, rts.placing, hit)
		}
	}
	update_rts_camera(camera, aspect, rts.camera_target, rts.camera_yaw, rts.camera_distance)
}

rts_build_mesh :: proc(rts: ^Rts, mesh: ^Mesh) {
	mesh_clear(mesh)
	mesh_add_box(mesh, {0, -0.15, 0}, {RTS_MAP_HALF * 2, 0.3, RTS_MAP_HALF * 2}, {0.40, 0.43, 0.38})
	mesh_add_box(mesh, {0, 0.2, 0}, {2.2, 0.4, 2.2}, {0.46, 0.46, 0.44})
	mesh_add_box(mesh, {0, 1.3, 0}, {0.7, 1.8, 0.55}, {0.52, 0.51, 0.48})
	mesh_add_box(mesh, {0, 2.4, 0}, {0.5, 0.5, 0.5}, {0.56, 0.54, 0.50})
	life_t := math.clamp(rts.life / RTS_START_LIFE, 0, 1)
	flicker := 0.08 * math.sin(rts.time * 9)
	flame_h := 0.25 + life_t * 1.15 + flicker
	flame_w := 0.22 + life_t * 0.28
	flame_color := [3]f32{0.62, 0.42 + life_t * 0.08, 0.28}
	mesh_add_box(mesh, {0, 2.75 + flame_h * 0.5, 0}, {flame_w, max(flame_h, 0.12), flame_w}, flame_color)
	if life_t > 0.15 {
		mesh_add_box(mesh, {0.08, 2.85 + flame_h * 0.7, -0.04}, {flame_w * 0.55, flame_h * 0.45, flame_w * 0.55}, {0.70, 0.52, 0.32})
	}

	for node in rts.nodes {
		if !node.alive || node.amount <= 0 {
			continue
		}
		switch node.kind {
		case .Tree:
			mesh_add_box(mesh, node.pos + {0, 0.7, 0}, {0.28, 1.4, 0.28}, {0.40, 0.34, 0.28})
			mesh_add_box(mesh, node.pos + {0, 1.7, 0}, {1.3, 1.2, 1.3}, {0.34, 0.42, 0.32})
		case .Stone:
			mesh_add_box(mesh, node.pos + {0, 0.35, 0}, {1.1, 0.7, 0.9}, {0.50, 0.50, 0.48})
			mesh_add_box(mesh, node.pos + {0.35, 0.55, 0.1}, {0.6, 0.5, 0.55}, {0.46, 0.46, 0.45})
		case .Berries:
			mesh_add_box(mesh, node.pos + {0, 0.35, 0}, {1.0, 0.7, 1.0}, {0.36, 0.40, 0.32})
			mesh_add_box(mesh, node.pos + {0.15, 0.7, -0.1}, {0.45, 0.35, 0.45}, {0.48, 0.34, 0.40})
		}
	}

	for building in rts.buildings {
		if !building.alive {
			continue
		}
		color, size := rts_building_look(building.kind)
		if building.selected {
			color += {0.08, 0.08, 0.07}
		}
		mesh_add_box(mesh, building.pos + {0, size.y * 0.5, 0}, size, color)
	}

	if rts.placing != .None {
		_, size := rts_building_look(rts.placing)
		ghost := [3]f32{0.42, 0.50, 0.40} if rts.place_ok else [3]f32{0.50, 0.34, 0.32}
		mesh_add_box(mesh, rts.place_pos + {0, size.y * 0.5, 0}, size, ghost)
	}

	for unit in rts.units {
		if !unit.alive {
			continue
		}
		size := [3]f32{0.46, 0.72, 0.46}
		color := [3]f32{0.58, 0.52, 0.40}
		if unit.selected {
			mesh_add_box(mesh, unit.pos + {0, 0.05, 0}, {1.05, 0.1, 1.05}, {0.70, 0.66, 0.46})
			color += {0.08, 0.08, 0.06}
		}
		mesh_add_box(mesh, unit.pos + {0, size.y * 0.5, 0}, size, color)
	}

	for enemy in rts.enemies {
		if !enemy.alive {
			continue
		}
		mesh_add_box(mesh, enemy.pos + {0, 0.42, 0}, {0.58, 0.84, 0.58}, {0.56, 0.32, 0.30})
	}
}

rts_handle_left_down :: proc(rts: ^Rts, camera: ^Camera, px, py: f32) {
	if !rts.active {
		return
	}
	rts.left_down = true
	rts.dragging = false
	rts.drag_x0 = px
	rts.drag_y0 = py
	rts.drag_x1 = px
	rts.drag_y1 = py
	rts.mouse_x = px
	rts.mouse_y = py
}

rts_handle_left_up :: proc(rts: ^Rts, camera: ^Camera, px, py: f32, shift: bool) {
	if !rts.active {
		return
	}
	rts.mouse_x = px
	rts.mouse_y = py
	if rts.placing != .None {
		if hit, ok := rts_ground_hit(camera, px, py, rts.screen_w, rts.screen_h); ok && rts_can_place(rts, rts.placing, hit) {
			rts_send_build(rts, rts.placing, hit)
			rts.placing = .None
		}
		rts.left_down = false
		rts.dragging = false
		return
	}
	if rts.dragging {
		rts_box_select(rts, camera, shift)
	} else {
		rts_click_select(rts, camera, px, py, shift)
	}
	rts.left_down = false
	rts.dragging = false
}

rts_handle_mouse_move :: proc(rts: ^Rts, px, py: f32) {
	if !rts.active {
		return
	}
	rts.mouse_x = px
	rts.mouse_y = py
	if rts.left_down {
		rts.drag_x1 = px
		rts.drag_y1 = py
		dx := px - rts.drag_x0
		dy := py - rts.drag_y0
		if dx * dx + dy * dy > 16 {
			rts.dragging = true
		}
	}
}

rts_handle_right_down :: proc(rts: ^Rts, camera: ^Camera, px, py: f32) {
	if !rts.active || rts.defeated {
		return
	}
	if rts.placing != .None {
		rts.placing = .None
		return
	}
	hit, hit_ok := rts_ground_hit(camera, px, py, rts.screen_w, rts.screen_h)
	if hit_ok {
		if enemy_id, ok := rts_nearest_enemy(rts, hit, 1.6); ok {
			rts_send_attack(rts, enemy_id)
			return
		}
		if node_id, ok := rts_nearest_node(rts, hit, 1.8); ok {
			rts_send_gather(rts, node_id)
			return
		}
		rts_send_move(rts, hit)
		return
	}
	if enemy_id, ok := rts_pick_enemy(rts, camera, px, py); ok {
		rts_send_attack(rts, enemy_id)
		return
	}
	if node_id, ok := rts_pick_node(rts, camera, px, py); ok {
		rts_send_gather(rts, node_id)
	}
}

rts_handle_wheel :: proc(rts: ^Rts, dy: f32) {
	if !rts.active {
		return
	}
	rts.camera_distance = math.clamp(rts.camera_distance - dy * 1.4, 10, 28)
}

rts_handle_escape :: proc(rts: ^Rts) -> (leave: bool) {
	if !rts.active {
		return false
	}
	if rts.placing != .None {
		rts.placing = .None
		return false
	}
	if rts.build_menu {
		rts.build_menu = false
		return false
	}
	return true
}

rts_toggle_build_menu :: proc(rts: ^Rts) {
	if !rts.active || rts.defeated {
		return
	}
	rts.build_menu = !rts.build_menu
	if !rts.build_menu {
		rts.placing = .None
	}
}

rts_choose_building :: proc(rts: ^Rts, kind: BuildingKind) {
	if !rts.active || rts.defeated || kind == .None {
		return
	}
	if !rts_can_afford(rts, kind) {
		return
	}
	rts.placing = kind
	rts.build_menu = true
}

@(private = "file")
rts_update_camera_input :: proc(rts: ^Rts, dt: f32) {
	keys := sdl.GetKeyboardState(nil)
	if keys == nil {
		return
	}
	speed := rts.camera_distance * 0.7 * dt
	forward := [3]f32{math.sin(rts.camera_yaw), 0, math.cos(rts.camera_yaw)}
	right := [3]f32{math.cos(rts.camera_yaw), 0, -math.sin(rts.camera_yaw)}
	if keys[int(sdl.Scancode.W)] || keys[int(sdl.Scancode.UP)] {
		rts.camera_target -= forward * speed
	}
	if keys[int(sdl.Scancode.S)] || keys[int(sdl.Scancode.DOWN)] {
		rts.camera_target += forward * speed
	}
	if keys[int(sdl.Scancode.D)] || keys[int(sdl.Scancode.RIGHT)] {
		rts.camera_target += right * speed
	}
	if keys[int(sdl.Scancode.A)] || keys[int(sdl.Scancode.LEFT)] {
		rts.camera_target -= right * speed
	}
	limit := RTS_MAP_HALF - 2
	rts.camera_target.x = math.clamp(rts.camera_target.x, -limit, limit)
	rts.camera_target.z = math.clamp(rts.camera_target.z, -limit, limit)
}

@(private = "file")
rts_click_select :: proc(rts: ^Rts, camera: ^Camera, px, py: f32, shift: bool) {
	if !shift {
		rts_clear_selection(rts)
	}
	if unit_id, ok := rts_pick_unit(rts, camera, px, py); ok {
		rts.units[unit_id].selected = true
		return
	}
	if building_id, ok := rts_pick_building(rts, camera, px, py); ok {
		rts.buildings[building_id].selected = true
	}
}

@(private = "file")
rts_box_select :: proc(rts: ^Rts, camera: ^Camera, shift: bool) {
	if !shift {
		rts_clear_selection(rts)
	}
	min_x := min(rts.drag_x0, rts.drag_x1)
	max_x := max(rts.drag_x0, rts.drag_x1)
	min_y := min(rts.drag_y0, rts.drag_y1)
	max_y := max(rts.drag_y0, rts.drag_y1)
	for i in 0 ..< RTS_MAX_UNITS {
		unit := &rts.units[i]
		if !unit.alive {
			continue
		}
		sx, sy, ok := rts_world_to_screen(camera, unit.pos + {0, 0.4, 0}, rts.screen_w, rts.screen_h)
		if ok && sx >= min_x && sx <= max_x && sy >= min_y && sy <= max_y {
			unit.selected = true
		}
	}
}

@(private = "file")
rts_send_move :: proc(rts: ^Rts, dest: [3]f32) {
	ids, n := rts_selected_ids(rts)
	if n <= 0 {
		return
	}
	body: [2 + RTS_MAX_UNITS + 4]u8
	body[0] = RTS_CMD_MOVE
	body[1] = u8(n)
	copy(body[2:], ids[:n])
	rts_encode_pos(body[2 + n:4 + n], dest.x)
	rts_encode_pos(body[4 + n:6 + n], dest.z)
	_ = rts_send_cmd(rts, body[:6 + n])
}

@(private = "file")
rts_send_gather :: proc(rts: ^Rts, node_id: int) {
	ids, n := rts_selected_ids(rts)
	if n <= 0 {
		return
	}
	body: [3 + RTS_MAX_UNITS]u8
	body[0] = RTS_CMD_GATHER
	body[1] = u8(n)
	copy(body[2:], ids[:n])
	body[2 + n] = u8(node_id)
	_ = rts_send_cmd(rts, body[:3 + n])
}

@(private = "file")
rts_send_attack :: proc(rts: ^Rts, enemy_id: int) {
	ids, n := rts_selected_ids(rts)
	if n <= 0 {
		return
	}
	body: [3 + RTS_MAX_UNITS]u8
	body[0] = RTS_CMD_ATTACK
	body[1] = u8(n)
	copy(body[2:], ids[:n])
	body[2 + n] = u8(enemy_id)
	_ = rts_send_cmd(rts, body[:3 + n])
}

@(private = "file")
rts_send_build :: proc(rts: ^Rts, kind: BuildingKind, pos: [3]f32) {
	body: [6]u8
	body[0] = RTS_CMD_BUILD
	body[1] = u8(kind)
	rts_encode_pos(body[2:4], pos.x)
	rts_encode_pos(body[4:6], pos.z)
	_ = rts_send_cmd(rts, body[:])
}

@(private = "file")
rts_send_cmd :: proc(rts: ^Rts, body: []u8) -> bool {
	if rts.session == nil {
		return false
	}
	return session_send_rts_cmd(rts.session, body)
}

@(private = "file")
rts_selected_ids :: proc(rts: ^Rts) -> (ids: [RTS_MAX_UNITS]u8, n: int) {
	for i in 0 ..< RTS_MAX_UNITS {
		if rts.units[i].alive && rts.units[i].selected {
			ids[n] = u8(i)
			n += 1
		}
	}
	return
}

rts_can_afford :: proc(rts: ^Rts, kind: BuildingKind) -> bool {
	wood, stone := rts_building_cost(kind)
	return rts.wood >= wood && rts.stone >= stone
}

@(private = "file")
rts_can_place :: proc(rts: ^Rts, kind: BuildingKind, pos: [3]f32) -> bool {
	_, size := rts_building_look(kind)
	if abs(pos.x) > RTS_MAP_HALF - 2 || abs(pos.z) > RTS_MAP_HALF - 2 {
		return false
	}
	if rts_xz_distance(pos, {0, 0, 0}) < 3.2 {
		return false
	}
	for node in rts.nodes {
		if node.alive && rts_xz_distance(pos, node.pos) < 2.0 {
			return false
		}
	}
	for building in rts.buildings {
		if building.alive && rts_xz_distance(pos, building.pos) < (size.x + 1.6) * 0.5 {
			return false
		}
	}
	return true
}

@(private = "file")
rts_building_cost :: proc(kind: BuildingKind) -> (wood, stone: int) {
	switch kind {
	case .House:
		return 20, 0
	case .GathererHut:
		return 25, 10
	case .None:
		return 0, 0
	}
	return 0, 0
}

rts_building_look :: proc(kind: BuildingKind) -> (color: [3]f32, size: [3]f32) {
	switch kind {
	case .House:
		return {0.50, 0.46, 0.40}, {1.6, 1.2, 1.6}
	case .GathererHut:
		return {0.46, 0.48, 0.40}, {2.0, 1.05, 1.8}
	case .None:
		return {0.4, 0.4, 0.4}, {1, 1, 1}
	}
	return {0.4, 0.4, 0.4}, {1, 1, 1}
}

@(private = "file")
rts_clear_selection :: proc(rts: ^Rts) {
	for i in 0 ..< RTS_MAX_UNITS {
		rts.units[i].selected = false
	}
	for i in 0 ..< RTS_MAX_BUILDINGS {
		rts.buildings[i].selected = false
	}
}

@(private = "file")
rts_nearest_enemy :: proc(rts: ^Rts, pos: [3]f32, range: f32) -> (id: int, ok: bool) {
	best := range
	id = -1
	for i in 0 ..< RTS_MAX_ENEMIES {
		if !rts.enemies[i].alive {
			continue
		}
		d := rts_xz_distance(pos, rts.enemies[i].pos)
		if d < best {
			best = d
			id = i
			ok = true
		}
	}
	return
}

@(private = "file")
rts_nearest_node :: proc(rts: ^Rts, pos: [3]f32, range: f32) -> (id: int, ok: bool) {
	best := range
	id = -1
	for i in 0 ..< RTS_MAX_NODES {
		if !rts.nodes[i].alive || rts.nodes[i].amount <= 0 {
			continue
		}
		d := rts_xz_distance(pos, rts.nodes[i].pos)
		if d < best {
			best = d
			id = i
			ok = true
		}
	}
	return
}

@(private = "file")
rts_pick_unit :: proc(rts: ^Rts, camera: ^Camera, px, py: f32) -> (id: int, ok: bool) {
	best := f32(28)
	id = -1
	for i in 0 ..< RTS_MAX_UNITS {
		if !rts.units[i].alive {
			continue
		}
		sx, sy, projected := rts_world_to_screen(camera, rts.units[i].pos + {0, 0.4, 0}, rts.screen_w, rts.screen_h)
		if !projected {
			continue
		}
		dx := sx - px
		dy := sy - py
		d := math.sqrt(dx * dx + dy * dy)
		if d < best {
			best = d
			id = i
			ok = true
		}
	}
	return
}

@(private = "file")
rts_pick_enemy :: proc(rts: ^Rts, camera: ^Camera, px, py: f32) -> (id: int, ok: bool) {
	best := f32(30)
	id = -1
	for i in 0 ..< RTS_MAX_ENEMIES {
		if !rts.enemies[i].alive {
			continue
		}
		sx, sy, projected := rts_world_to_screen(camera, rts.enemies[i].pos + {0, 0.45, 0}, rts.screen_w, rts.screen_h)
		if !projected {
			continue
		}
		dx := sx - px
		dy := sy - py
		d := math.sqrt(dx * dx + dy * dy)
		if d < best {
			best = d
			id = i
			ok = true
		}
	}
	return
}

@(private = "file")
rts_pick_node :: proc(rts: ^Rts, camera: ^Camera, px, py: f32) -> (id: int, ok: bool) {
	best := f32(34)
	id = -1
	for i in 0 ..< RTS_MAX_NODES {
		if !rts.nodes[i].alive || rts.nodes[i].amount <= 0 {
			continue
		}
		sx, sy, projected := rts_world_to_screen(camera, rts.nodes[i].pos + {0, 0.8, 0}, rts.screen_w, rts.screen_h)
		if !projected {
			continue
		}
		dx := sx - px
		dy := sy - py
		d := math.sqrt(dx * dx + dy * dy)
		if d < best {
			best = d
			id = i
			ok = true
		}
	}
	return
}

@(private = "file")
rts_pick_building :: proc(rts: ^Rts, camera: ^Camera, px, py: f32) -> (id: int, ok: bool) {
	best := f32(36)
	id = -1
	for i in 0 ..< RTS_MAX_BUILDINGS {
		if !rts.buildings[i].alive {
			continue
		}
		_, size := rts_building_look(rts.buildings[i].kind)
		sx, sy, projected := rts_world_to_screen(camera, rts.buildings[i].pos + {0, size.y * 0.5, 0}, rts.screen_w, rts.screen_h)
		if !projected {
			continue
		}
		dx := sx - px
		dy := sy - py
		d := math.sqrt(dx * dx + dy * dy)
		if d < best {
			best = d
			id = i
			ok = true
		}
	}
	return
}

rts_ground_hit :: proc(camera: ^Camera, px, py, width, height: f32) -> (hit: [3]f32, ok: bool) {
	if width <= 1 || height <= 1 {
		return
	}
	ndc_x := (px / width) * 2 - 1
	ndc_y := 1 - (py / height) * 2
	inv := la.matrix4_inverse(camera.view_proj)
	near4 := inv * [4]f32{ndc_x, ndc_y, 0, 1}
	far4 := inv * [4]f32{ndc_x, ndc_y, 1, 1}
	if abs(near4.w) < 0.00001 || abs(far4.w) < 0.00001 {
		return
	}
	near := [3]f32{near4.x / near4.w, near4.y / near4.w, near4.z / near4.w}
	far := [3]f32{far4.x / far4.w, far4.y / far4.w, far4.z / far4.w}
	dir := far - near
	if abs(dir.y) < 0.00001 {
		return
	}
	t := -near.y / dir.y
	if t < 0 {
		return
	}
	hit = near + dir * t
	hit.y = 0
	ok = true
	return
}

@(private = "file")
rts_world_to_screen :: proc(camera: ^Camera, pos: [3]f32, width, height: f32) -> (sx, sy: f32, ok: bool) {
	clip := camera.view_proj * [4]f32{pos.x, pos.y, pos.z, 1}
	if clip.w <= 0.0001 {
		return
	}
	ndc_x := clip.x / clip.w
	ndc_y := clip.y / clip.w
	sx = (ndc_x * 0.5 + 0.5) * width
	sy = (1 - (ndc_y * 0.5 + 0.5)) * height
	ok = true
	return
}

@(private = "file")
rts_xz_distance :: proc(a, b: [3]f32) -> f32 {
	dx := a.x - b.x
	dz := a.z - b.z
	return math.sqrt(dx * dx + dz * dz)
}

@(private = "file")
rts_encode_pos :: proc(b: []u8, v: f32) {
	q := i16(math.round(v * RTS_POS_SCALE))
	u16le_to(b, u16(q))
}

@(private = "file")
rts_decode_pos :: proc(b: []u8) -> f32 {
	q := i16(u16le_from(b))
	return f32(q) / RTS_POS_SCALE
}

@(private = "file")
u16le_from :: proc(b: []u8) -> u16le {
	v: u16le
	mem.copy(&v, raw_data(b), 2)
	return v
}

@(private = "file")
u16le_to :: proc(b: []u8, v: u16) {
	le := u16le(v)
	mem.copy(raw_data(b), &le, 2)
}

@(private = "file")
u32le_from :: proc(b: []u8) -> u32le {
	v: u32le
	mem.copy(&v, raw_data(b), 4)
	return v
}

mouse_pixels_from_window :: proc(window: ^sdl.Window, mx, my: f32) -> (x, y: f32, ok: bool) {
	ww, wh: i32
	pw, ph: i32
	if window == nil || !sdl.GetWindowSize(window, &ww, &wh) || !sdl.GetWindowSizeInPixels(window, &pw, &ph) || ww <= 0 || wh <= 0 {
		return
	}
	return mx * f32(pw) / f32(ww), my * f32(ph) / f32(wh), true
}
