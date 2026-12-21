package main

import "core:crypto"
import "core:mem"
import "core:net"
import "core:os"
import "core:strings"
import "core:time"

import clog "shared:logging"

// Keep this packet layout identical in cli and srv.
// Wire bytes, little-endian:
//   magic C U V 1 | kind u8 | 3 zero pad bytes | nonce u32
//   | client send time in milliseconds u32 | population u32
// CONNECT and DISCONNECT nonce is the client session id.
// PING and PONG nonce is the per-ping uid. A pong echoes that uid and the client send time.
// Population is the number of sessions still inside the server lease, including this client.
// Latency is how long that pong took.
//
// AUTH / character list use a separate envelope with the same magic:
//   magic | kind | pad[3] | session_id u32 | body_len u32 | body[body_len]
// CHAR_CREATE body: type_len u16 | type bytes | name_len u16 | name bytes
// Create names are 1-14 characters of letters, numbers, and underscores.
//
// RTS uses the same envelope. The server owns the match.
// RTS_BEGIN / RTS_LEAVE / RTS_BEGIN_OK have an empty body.
// RTS_BEGIN_FAIL body: reason_len u8 | reason bytes
// RTS_CMD body starts with a command byte:
//   MOVE   1 | n u8 | unit ids[n] | x i16 | z i16   positions are world * 100
//   GATHER 2 | n u8 | unit ids[n] | node id u8
//   ATTACK 3 | n u8 | unit ids[n] | enemy id u8
//   BUILD  4 | kind u8 | x i16 | z i16
//   TRAIN  5 | building id u8
// RTS_STATE body:
//   tick u32 | time_ms u32 | life u8 | defeated u8
//   wood u16 | stone u16 | food u16
//   unit_n u8 | enemy_n u8 | building_n u8 | node_n u8
//   units:     slot u8 | kind u8 | x i16 | z i16 | hp u8
//   enemies:   slot u8 | x i16 | z i16 | hp u8
//   buildings: slot u8 | kind u8 | x i16 | z i16 | busy u8 | training u8
//   nodes:     slot u8 | kind u8 | x i16 | z i16 | amount u8

SESSION_PORT :: 47821
SESSION_MAGIC :: u32le(0x31565543)
LOBBY_PING_INTERVAL :: 5 * time.Second
SESSION_ID_FILE :: "session.id"
MAX_DATAGRAM :: 1200
MAX_CHARACTERS :: 12
MAX_CHAR_ID_LEN :: 64
MAX_CHAR_NAME_LEN :: 64
MAX_CREATE_NAME_LEN :: 14
MAX_CHAR_TYPE_LEN :: 32
MAX_CHAR_INFO_LEN :: 64
MAX_ALIAS_LEN :: 64
MAX_PROOF_LEN :: 256
CHAR_LIST_VISIBLE_ROWS :: 4

PLATFORM_MOCK :: u8(1)

NET_KIND_CONNECT :: u8(1)
NET_KIND_CONFIRM :: u8(2)
NET_KIND_DISCONNECT :: u8(3)
NET_KIND_PING :: u8(4)
NET_KIND_PONG :: u8(5)
NET_KIND_AUTH :: u8(6)
NET_KIND_AUTH_OK :: u8(7)
NET_KIND_AUTH_FAIL :: u8(8)
NET_KIND_CHAR_LIST_REQ :: u8(9)
NET_KIND_CHAR_LIST :: u8(10)
NET_KIND_CHAR_CREATE :: u8(11)
NET_KIND_CHAR_CREATE_FAIL :: u8(12)
NET_KIND_CHAR_DELETE :: u8(13)
NET_KIND_CHAR_DELETE_FAIL :: u8(14)
NET_KIND_RTS_BEGIN :: u8(15)
NET_KIND_RTS_BEGIN_OK :: u8(16)
NET_KIND_RTS_BEGIN_FAIL :: u8(17)
NET_KIND_RTS_CMD :: u8(18)
NET_KIND_RTS_STATE :: u8(19)
NET_KIND_RTS_LEAVE :: u8(20)

RTS_CMD_MOVE :: u8(1)
RTS_CMD_GATHER :: u8(2)
RTS_CMD_ATTACK :: u8(3)
RTS_CMD_BUILD :: u8(4)
RTS_CMD_TRAIN :: u8(5)
RTS_POS_SCALE :: f32(100)

NetDatagram :: struct {
	magic:      u32le,
	kind:       u8,
	_pad:       [3]u8,
	nonce:      u32le,
	sent_ms:    u32le,
	population: u32le,
}

NetEnvelope :: struct {
	magic:      u32le,
	kind:       u8,
	_pad:       [3]u8,
	session_id: u32le,
	body_len:   u32le,
}

#assert(size_of(NetDatagram) == 20)
#assert(offset_of(NetDatagram, kind) == 4)
#assert(offset_of(NetDatagram, nonce) == 8)
#assert(offset_of(NetDatagram, sent_ms) == 12)
#assert(offset_of(NetDatagram, population) == 16)
#assert(size_of(NetEnvelope) == 16)

SessionScreen :: enum {
	Connect,
	Lobby,
	Rts,
}

CharacterSummary :: struct {
	id:   string,
	name: string,
	type: string,
	info: string,
}

ClientSession :: struct {
	socket:           net.UDP_Socket,
	open:             bool,
	screen:           SessionScreen,
	awaiting:         bool,
	awaiting_auth:    bool,
	awaiting_chars:   bool,
	awaiting_create:  bool,
	awaiting_delete:  bool,
	awaiting_rts:     bool,
	create_overlay:   bool,
	name_overlay:     bool,
	delete_overlay:   bool,
	loadout_overlay:  bool,
	authenticated:    bool,
	recv_warned:      bool,
	have_status:      bool,
	have_characters:  bool,
	have_rts_state:   bool,
	rts_state_len:    int,
	session_id:       u32,
	ping_seq:         u32,
	ping_nonce:       u32,
	ping_sent_ms:     u32le,
	latency_ms:       int,
	population:       u32,
	char_selected:    int, // 0..n-1 characters, n = CREATE NEW when shown; -1 none
	char_scroll:      int,
	epoch:            time.Time,
	last_ping:        time.Time,
	ping_sent:        time.Time,
	server:           net.Endpoint,
	mock_alias:       string,
	mock_proof:       string,
	player_uuid:      string,
	auth_error:       string,
	create_error:     string,
	name_error:       string,
	delete_error:     string,
	delete_target_id: string,
	create_type:      [MAX_CHAR_TYPE_LEN]u8,
	create_type_len:  int,
	create_name:      [MAX_CREATE_NAME_LEN]u8,
	create_name_len:  int,
	characters:       [dynamic]CharacterSummary,
	rts_state:        [MAX_DATAGRAM]u8,
}

init_session :: proc(apd: ^AppData) -> (apr: AppResultType) {
	// Port 0 asks the OS for an ephemeral local port so recv is valid before the first send.
	sock, sock_err := net.make_bound_udp_socket(net.IP4_Loopback, 0)
	if sock_err != nil {
		clog.error("Failed to open UDP socket:", sock_err)
		apr = .InitializationFailure
		return
	}
	if block_err := net.set_blocking(sock, false); block_err != nil {
		net.close(sock)
		clog.error("Failed to set UDP socket non-blocking:", block_err)
		apr = .InitializationFailure
		return
	}

	apd.session.socket = sock
	apd.session.open = true
	apd.session.screen = .Connect
	apd.session.session_id = load_or_create_session_id()
	apd.session.epoch = time.now()
	apd.session.server = {
		address = net.IP4_Loopback,
		port = SESSION_PORT,
	}
	apd.session.mock_alias = mock_platform_alias(apd.config)
	apd.session.mock_proof = strings.clone(apd.config.mock_proof)
	apd.session.characters = make([dynamic]CharacterSummary)
	clog.debug(
		"UDP client ready for 127.0.0.1 port",
		SESSION_PORT,
		"session",
		apd.session.session_id,
		"mock",
		apd.session.mock_alias,
	)
	return
}

destroy_session :: proc(session: ^ClientSession) {
	clear_identity_state(session)
	delete(session.mock_alias)
	delete(session.mock_proof)
	delete(session.characters)
	if session.open {
		net.close(session.socket)
		session.open = false
	}
}

session_button_label :: proc(session: ^ClientSession) -> string {
	if session.screen == .Lobby || session.screen == .Rts {
		return "Disconnect"
	}
	return "Begin"
}

// Connect sends a datagram and stays on Connect until the matching confirmation arrives.
// Disconnect tells the server, then leaves the lobby and returns to Connect.
session_on_button :: proc(session: ^ClientSession) {
	switch session.screen {
	case .Connect:
		if session.session_id == 0 {
			clog.error("Session id is missing")
			return
		}
		if send_session(session, NET_KIND_CONNECT, session.session_id, 0) {
			session.awaiting = true
			clog.debug("Sent connect, session", session.session_id)
		}
	case .Lobby, .Rts:
		if send_session(session, NET_KIND_DISCONNECT, session.session_id, 0) {
			reset_lobby_state(session)
			session.screen = .Connect
			clog.debug("Sent disconnect, session", session.session_id)
		}
	}
}

poll_session :: proc(session: ^ClientSession) {
	if !session.open {
		return
	}

	recv_session(session)
	send_lobby_ping(session)
	recv_session(session)
}

@(private = "file")
recv_session :: proc(session: ^ClientSession) {
	buf: [MAX_DATAGRAM]u8
	for {
		n, _, err := net.recv_udp(session.socket, buf[:])
		if err != nil {
			if err != .Would_Block && err != .Connection_Refused && !session.recv_warned {
				session.recv_warned = true
				clog.warn("UDP recv:", err)
			}
			return
		}
		if n < size_of(NetEnvelope) {
			continue
		}

		magic: u32le
		mem.copy(&magic, &buf[0], 4)
		if magic != SESSION_MAGIC {
			continue
		}

		kind := buf[4]
		switch kind {
		case NET_KIND_CONFIRM, NET_KIND_PONG:
			if n < size_of(NetDatagram) {
				continue
			}
			pkt: NetDatagram
			mem.copy(&pkt, &buf[0], size_of(NetDatagram))
			handle_lease_packet(session, pkt)
		case NET_KIND_AUTH_OK,
		     NET_KIND_AUTH_FAIL,
		     NET_KIND_CHAR_LIST,
		     NET_KIND_CHAR_CREATE_FAIL,
		     NET_KIND_CHAR_DELETE_FAIL,
		     NET_KIND_RTS_BEGIN_OK,
		     NET_KIND_RTS_BEGIN_FAIL,
		     NET_KIND_RTS_STATE:
			handle_envelope(session, buf[:n])
		}
	}
}

@(private = "file")
handle_lease_packet :: proc(session: ^ClientSession, pkt: NetDatagram) {
	switch pkt.kind {
	case NET_KIND_CONFIRM:
		if !session.awaiting || pkt.nonce != u32le(session.session_id) {
			return
		}
		session.awaiting = false
		session.screen = .Lobby
		session.last_ping = {}
		session.ping_nonce = 0
		session.have_status = false
		clear_identity_state(session)
		clog.debug("Server confirmed the session, id", session.session_id)
		if send_auth(session) {
			session.awaiting_auth = true
			clog.debug("Sent mock AUTH for", session.mock_alias)
		}
	case NET_KIND_PONG:
		if (session.screen != .Lobby && session.screen != .Rts) || pkt.nonce != u32le(session.ping_nonce) || pkt.sent_ms != session.ping_sent_ms {
			return
		}
		ms := time.duration_milliseconds(time.since(session.ping_sent))
		if ms < 0 {
			return
		}
		session.latency_ms = int(ms + 0.5)
		session.population = u32(pkt.population)
		session.have_status = true
		clog.debug("Lobby ping", session.latency_ms, "ms,", session.population, "users")
	}
}

@(private = "file")
handle_envelope :: proc(session: ^ClientSession, raw: []u8) {
	env: NetEnvelope
	mem.copy(&env, &raw[0], size_of(NetEnvelope))
	body_len := int(env.body_len)
	if body_len < 0 || size_of(NetEnvelope) + body_len != len(raw) {
		return
	}
	if u32(env.session_id) != session.session_id {
		return
	}
	body := raw[size_of(NetEnvelope):]

	switch env.kind {
	case NET_KIND_AUTH_OK:
		if !session.awaiting_auth || len(body) < 1 {
			return
		}
		uuid_len := int(body[0])
		if uuid_len <= 0 || 1 + uuid_len != len(body) {
			return
		}
		delete(session.player_uuid)
		session.player_uuid = strings.clone(string(body[1:1 + uuid_len]))
		session.awaiting_auth = false
		session.authenticated = true
		delete(session.auth_error)
		session.auth_error = ""
		clog.info("Authenticated as Ceuvon player", session.player_uuid)
		if send_char_list_req(session) {
			session.awaiting_chars = true
			clog.debug("Requested character list")
		}
	case NET_KIND_AUTH_FAIL:
		if len(body) < 1 {
			return
		}
		reason_len := int(body[0])
		if reason_len < 0 || 1 + reason_len != len(body) {
			return
		}
		reason := string(body[1:1 + reason_len])
		session.awaiting_auth = false
		session.awaiting_chars = false
		session.authenticated = false
		delete(session.auth_error)
		session.auth_error = strings.clone(reason)
		clog.error("AUTH failed:", reason)
	case NET_KIND_CHAR_LIST:
		if !session.authenticated {
			return
		}
		chars, ok := decode_char_list(body)
		if !ok {
			clog.error("Bad character list payload")
			return
		}
		clear_characters(session)
		session.characters = chars
		session.awaiting_chars = false
		session.awaiting_create = false
		session.awaiting_delete = false
		session.have_characters = true
		session.create_overlay = false
		session.name_overlay = false
		session.loadout_overlay = false
		clear_create_draft(session)
		delete(session.create_error)
		session.create_error = ""
		delete(session.name_error)
		session.name_error = ""
		delete(session.delete_error)
		session.delete_error = ""
		clear_delete_target(session)
		session_clamp_character_selection(session)
		clog.info("Character list received, count", len(session.characters))
	case NET_KIND_CHAR_CREATE_FAIL:
		reason, ok := decode_reason_body(body)
		if !ok {
			return
		}
		session.awaiting_create = false
		if session.create_type_len > 0 {
			session.name_overlay = true
		}
		delete(session.create_error)
		session.create_error = reason
		delete(session.name_error)
		session.name_error = strings.clone(reason)
		clog.error("Character create failed:", reason)
	case NET_KIND_CHAR_DELETE_FAIL:
		reason, ok := decode_reason_body(body)
		if !ok {
			return
		}
		session.awaiting_delete = false
		delete(session.delete_error)
		session.delete_error = reason
		clog.error("Character delete failed:", reason)
	case NET_KIND_RTS_BEGIN_OK:
		if !session.awaiting_rts {
			return
		}
		session.awaiting_rts = false
		session.screen = .Rts
		clog.info("Server accepted RTS begin")
	case NET_KIND_RTS_BEGIN_FAIL:
		reason, ok := decode_reason_body(body)
		if !ok {
			return
		}
		session.awaiting_rts = false
		clog.error("RTS begin failed:", reason)
	case NET_KIND_RTS_STATE:
		if session.screen != .Rts && !session.awaiting_rts {
			return
		}
		if len(body) > len(session.rts_state) {
			return
		}
		copy(session.rts_state[:], body)
		session.rts_state_len = len(body)
		session.have_rts_state = true
	}
}

session_can_create_character :: proc(session: ^ClientSession) -> bool {
	return session.have_characters && len(session.characters) < MAX_CHARACTERS
}

session_create_row_index :: proc(session: ^ClientSession) -> int {
	if !session_can_create_character(session) {
		return -1
	}
	return len(session.characters)
}

session_list_entry_count :: proc(session: ^ClientSession) -> int {
	n := len(session.characters)
	if session_can_create_character(session) {
		n += 1
	}
	return n
}

session_open_create_overlay :: proc(session: ^ClientSession) {
	if !session.authenticated || !session.have_characters {
		return
	}
	if session.delete_overlay || session.awaiting_delete || session.name_overlay || session.loadout_overlay {
		return
	}
	if !session_can_create_character(session) {
		delete(session.create_error)
		session.create_error = strings.clone("character limit reached")
		return
	}
	clear_create_draft(session)
	delete(session.name_error)
	session.name_error = ""
	session.create_overlay = true
}

session_close_create_overlay :: proc(session: ^ClientSession) {
	session.create_overlay = false
	session.name_overlay = false
	clear_create_draft(session)
	delete(session.name_error)
	session.name_error = ""
}

session_begin_character_name :: proc(session: ^ClientSession, char_type: string) {
	if !session.create_overlay {
		return
	}
	if !session.authenticated || !session.have_characters {
		return
	}
	if len(char_type) == 0 || len(char_type) > MAX_CHAR_TYPE_LEN {
		return
	}
	copy(session.create_type[:], transmute([]u8)char_type)
	session.create_type_len = len(char_type)
	session.create_name_len = 0
	if char_type == CHAR_CREATE_TYPE_WARDEN {
		default_name := CHAR_CREATE_WARDEN_DEFAULT_NAME
		copy(session.create_name[:], transmute([]u8)default_name)
		session.create_name_len = len(default_name)
	}
	delete(session.name_error)
	session.name_error = ""
	session.create_overlay = false
	session.name_overlay = true
}

session_create_type :: proc(session: ^ClientSession) -> string {
	if session.create_type_len <= 0 {
		return ""
	}
	return string(session.create_type[:session.create_type_len])
}

session_create_name :: proc(session: ^ClientSession) -> string {
	if session.create_name_len <= 0 {
		return ""
	}
	return string(session.create_name[:session.create_name_len])
}

session_append_create_name :: proc(session: ^ClientSession, text: string) {
	if !session.name_overlay || session.awaiting_create {
		return
	}
	for i in 0 ..< len(text) {
		c := text[i]
		if c < 32 {
			continue
		}
		if !create_name_char_ok(c) {
			set_name_error(session, "character name may only use letters, numbers, and underscores")
			return
		}
		if session.create_name_len >= MAX_CREATE_NAME_LEN {
			set_name_error(session, "character name must be under 15 characters")
			return
		}
		session.create_name[session.create_name_len] = c
		session.create_name_len += 1
		delete(session.name_error)
		session.name_error = ""
	}
}

session_backspace_create_name :: proc(session: ^ClientSession) {
	if !session.name_overlay || session.awaiting_create || session.create_name_len <= 0 {
		return
	}
	session.create_name_len -= 1
	delete(session.name_error)
	session.name_error = ""
}

character_create_name_error :: proc(name: string) -> string {
	if len(name) == 0 {
		return "character name is required"
	}
	if len(name) > MAX_CREATE_NAME_LEN {
		return "character name must be under 15 characters"
	}
	for i in 0 ..< len(name) {
		if !create_name_char_ok(name[i]) {
			return "character name may only use letters, numbers, and underscores"
		}
	}
	return ""
}

@(private = "file")
create_name_char_ok :: proc(c: u8) -> bool {
	return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_'
}

@(private = "file")
set_name_error :: proc(session: ^ClientSession, reason: string) {
	delete(session.name_error)
	session.name_error = strings.clone(reason)
}

@(private = "file")
clear_create_draft :: proc(session: ^ClientSession) {
	session.create_type_len = 0
	session.create_name_len = 0
}

session_open_delete_overlay :: proc(session: ^ClientSession, char_id: string) {
	if !session.authenticated || !session.have_characters || len(char_id) == 0 {
		return
	}
	if session.create_overlay || session.name_overlay || session.awaiting_delete || session.loadout_overlay {
		return
	}
	clear_delete_target(session)
	session.delete_target_id = strings.clone(char_id)
	session.delete_overlay = true
	delete(session.delete_error)
	session.delete_error = ""
}

session_close_delete_overlay :: proc(session: ^ClientSession) {
	session.delete_overlay = false
	if !session.awaiting_delete {
		clear_delete_target(session)
	}
}

session_confirm_delete_character :: proc(session: ^ClientSession) {
	if !session.delete_overlay || session.delete_target_id == "" {
		return
	}
	if session.awaiting_delete {
		return
	}
	if send_char_delete(session, session.delete_target_id) {
		session.awaiting_delete = true
		session.delete_overlay = false
		delete(session.delete_error)
		session.delete_error = ""
		clog.debug("Sent character delete", session.delete_target_id)
	}
}

session_any_overlay :: proc(session: ^ClientSession) -> bool {
	return session.create_overlay || session.name_overlay || session.delete_overlay || session.loadout_overlay
}

session_selected_character :: proc(session: ^ClientSession) -> (ch: CharacterSummary, ok: bool) {
	idx := session.char_selected
	if idx < 0 || idx >= len(session.characters) {
		return
	}
	return session.characters[idx], true
}

session_selected_is_warden :: proc(session: ^ClientSession) -> bool {
	ch, ok := session_selected_character(session)
	return ok && ch.type == CHAR_CREATE_TYPE_WARDEN
}

session_open_loadout_overlay :: proc(session: ^ClientSession) {
	if !session.authenticated || !session.have_characters {
		return
	}
	if session.create_overlay || session.name_overlay || session.delete_overlay || session.awaiting_delete || session.awaiting_create {
		return
	}
	if !session_selected_is_warden(session) {
		return
	}
	session.loadout_overlay = true
	clog.debug("Opened warden loadout")
}

session_close_loadout_overlay :: proc(session: ^ClientSession) {
	session.loadout_overlay = false
	clog.debug("Closed warden loadout")
}

// Non-warden Play still has no world. Warden Begin asks the server to start the RTS.
session_continue_play :: proc(session: ^ClientSession) {
	ch, ok := session_selected_character(session)
	if !ok {
		return
	}
	clog.debug("Play", ch.name, "type", ch.type, "stays in the lobby; world entry is only implemented for Warden RTS")
}

session_on_play :: proc(session: ^ClientSession) {
	if session_selected_is_warden(session) {
		session_open_loadout_overlay(session)
		return
	}
	session_continue_play(session)
}

session_begin_loadout :: proc(session: ^ClientSession) {
	if !session.loadout_overlay {
		return
	}
	ch, ok := session_selected_character(session)
	session.loadout_overlay = false
	if !ok || ch.type != CHAR_CREATE_TYPE_WARDEN {
		session_continue_play(session)
		return
	}
	if session.awaiting_rts {
		return
	}
	if send_envelope(session, NET_KIND_RTS_BEGIN, nil) {
		session.awaiting_rts = true
		clog.info("Begin requested RTS for", ch.name)
	}
}

session_leave_rts :: proc(session: ^ClientSession) {
	if session.screen != .Rts && !session.awaiting_rts {
		return
	}
	_ = send_envelope(session, NET_KIND_RTS_LEAVE, nil)
	session.awaiting_rts = false
	session.have_rts_state = false
	session.rts_state_len = 0
	session.screen = .Lobby
	clog.info("Left RTS, returned to lobby")
}

session_send_rts_cmd :: proc(session: ^ClientSession, body: []u8) -> bool {
	if session.screen != .Rts || len(body) == 0 {
		return false
	}
	return send_envelope(session, NET_KIND_RTS_CMD, body)
}

session_confirm_create_character :: proc(session: ^ClientSession) {
	if !session.name_overlay {
		return
	}
	if !session.authenticated || !session.have_characters {
		return
	}
	if !session_can_create_character(session) {
		delete(session.create_error)
		session.create_error = strings.clone("character limit reached")
		session_close_create_overlay(session)
		return
	}
	if session.awaiting_create {
		return
	}
	char_type := session_create_type(session)
	char_name := session_create_name(session)
	if err := character_create_name_error(char_name); err != "" {
		set_name_error(session, err)
		return
	}
	if send_char_create(session, char_type, char_name) {
		session.awaiting_create = true
		session.name_overlay = false
		delete(session.create_error)
		session.create_error = ""
		delete(session.name_error)
		session.name_error = ""
		clog.debug("Sent character create type", char_type, "name", char_name)
	}
}

@(private = "file")
send_auth :: proc(session: ^ClientSession) -> bool {
	alias := session.mock_alias
	proof := session.mock_proof
	if len(alias) == 0 ||
	   len(alias) > MAX_ALIAS_LEN ||
	   len(proof) == 0 ||
	   len(proof) > MAX_PROOF_LEN {
		clog.error("Mock identity is invalid")
		return false
	}
	body: [5 + MAX_ALIAS_LEN + MAX_PROOF_LEN]u8
	body[0] = PLATFORM_MOCK
	u16le_to(body[1:3], u16(len(alias)))
	u16le_to(body[3:5], u16(len(proof)))
	copy(body[5:], transmute([]u8)alias)
	copy(body[5 + len(alias):], transmute([]u8)proof)
	return send_envelope(session, NET_KIND_AUTH, body[:5 + len(alias) + len(proof)])
}

@(private = "file")
send_char_list_req :: proc(session: ^ClientSession) -> bool {
	return send_envelope(session, NET_KIND_CHAR_LIST_REQ, nil)
}

@(private = "file")
send_char_create :: proc(session: ^ClientSession, char_type, char_name: string) -> bool {
	if len(char_type) == 0 || len(char_type) > MAX_CHAR_TYPE_LEN {
		clog.error("Invalid character type")
		return false
	}
	if err := character_create_name_error(char_name); err != "" {
		clog.error("Invalid character name:", err)
		return false
	}
	body: [4 + MAX_CHAR_TYPE_LEN + MAX_CREATE_NAME_LEN]u8
	u16le_to(body[0:2], u16(len(char_type)))
	copy(body[2:], transmute([]u8)char_type)
	name_off := 2 + len(char_type)
	u16le_to(body[name_off:name_off + 2], u16(len(char_name)))
	copy(body[name_off + 2:], transmute([]u8)char_name)
	return send_envelope(session, NET_KIND_CHAR_CREATE, body[:name_off + 2 + len(char_name)])
}

@(private = "file")
send_char_delete :: proc(session: ^ClientSession, char_id: string) -> bool {
	if len(char_id) == 0 || len(char_id) > MAX_CHAR_ID_LEN {
		clog.error("Invalid character id")
		return false
	}
	body: [2 + MAX_CHAR_ID_LEN]u8
	u16le_to(body[0:2], u16(len(char_id)))
	copy(body[2:], transmute([]u8)char_id)
	return send_envelope(session, NET_KIND_CHAR_DELETE, body[:2 + len(char_id)])
}

@(private = "file")
decode_reason_body :: proc(body: []u8) -> (reason: string, ok: bool) {
	if len(body) < 1 {
		return
	}
	reason_len := int(body[0])
	if reason_len < 0 || 1 + reason_len != len(body) {
		return
	}
	return strings.clone(string(body[1:1 + reason_len])), true
}

@(private = "file")
clear_delete_target :: proc(session: ^ClientSession) {
	delete(session.delete_target_id)
	session.delete_target_id = ""
}

@(private = "file")
decode_char_list :: proc(body: []u8) -> (chars: [dynamic]CharacterSummary, ok: bool) {
	if len(body) < 2 {
		return {}, false
	}
	count := int(u16le_from(body[0:2]))
	if count < 0 || count > MAX_CHARACTERS {
		return {}, false
	}
	chars = make([dynamic]CharacterSummary)
	offset := 2
	for i := 0; i < count; i += 1 {
		if offset + 8 > len(body) {
			clear_character_slice(&chars)
			return {}, false
		}
		id_len := int(u16le_from(body[offset:offset + 2]))
		name_len := int(u16le_from(body[offset + 2:offset + 4]))
		type_len := int(u16le_from(body[offset + 4:offset + 6]))
		info_len := int(u16le_from(body[offset + 6:offset + 8]))
		offset += 8
		if id_len <= 0 ||
		   name_len <= 0 ||
		   type_len < 0 ||
		   info_len < 0 ||
		   id_len > MAX_CHAR_ID_LEN ||
		   name_len > MAX_CHAR_NAME_LEN ||
		   type_len > MAX_CHAR_TYPE_LEN ||
		   info_len > MAX_CHAR_INFO_LEN ||
		   offset + id_len + name_len + type_len + info_len > len(body) {
			clear_character_slice(&chars)
			return {}, false
		}
		id := strings.clone(string(body[offset:offset + id_len]))
		offset += id_len
		name := strings.clone(string(body[offset:offset + name_len]))
		offset += name_len
		char_type := strings.clone(string(body[offset:offset + type_len]))
		offset += type_len
		info := strings.clone(string(body[offset:offset + info_len]))
		offset += info_len
		append(&chars, CharacterSummary{id = id, name = name, type = char_type, info = info})
	}
	if offset != len(body) {
		clear_character_slice(&chars)
		return {}, false
	}
	return chars, true
}

@(private = "file")
send_lobby_ping :: proc(session: ^ClientSession) {
	if session.screen != .Lobby && session.screen != .Rts {
		return
	}

	now := time.now()
	if session.last_ping != {} && time.diff(session.last_ping, now) < LOBBY_PING_INTERVAL {
		return
	}

	session.last_ping = now
	session.ping_seq += 1
	if session.ping_seq == 0 {
		session.ping_seq = 1
	}
	sent_ms := client_ms(session, now)
	if !send_session(session, NET_KIND_PING, session.ping_seq, sent_ms) {
		return
	}
	session.ping_nonce = session.ping_seq
	session.ping_sent = now
	session.ping_sent_ms = sent_ms
}

@(private = "file")
client_ms :: proc(session: ^ClientSession, now: time.Time) -> u32le {
	elapsed := i64(time.diff(session.epoch, now)) / i64(time.Millisecond)
	if elapsed < 0 {
		elapsed = 0
	}
	return u32le(u32(elapsed))
}

@(private = "file")
load_or_create_session_id :: proc() -> u32 {
	if data, err := os.read_entire_file(SESSION_ID_FILE, context.allocator); err == nil {
		defer delete(data)
		if len(data) == 4 {
			id: u32le
			mem.copy(&id, raw_data(data), 4)
			if id != 0 {
				clog.debug("Loaded session id", u32(id))
				return u32(id)
			}
		}
	}

	raw: [4]u8
	id: u32le
	for id == 0 {
		crypto.rand_bytes(raw[:])
		id = transmute(u32le)raw
	}
	if err := os.write_entire_file(SESSION_ID_FILE, raw[:]); err != nil {
		clog.warn("Failed to save session id:", err)
	} else {
		clog.debug("Saved session id", u32(id))
	}
	return u32(id)
}

@(private = "file")
send_session :: proc(session: ^ClientSession, kind: u8, nonce: u32, sent_ms: u32le) -> bool {
	if !session.open {
		clog.error("UDP socket is not open")
		return false
	}

	pkt := NetDatagram{
		magic = SESSION_MAGIC,
		kind = kind,
		nonce = u32le(nonce),
		sent_ms = sent_ms,
	}
	raw := transmute([size_of(NetDatagram)]u8)pkt
	n, err := net.send_udp(session.socket, raw[:], session.server)
	if err != nil || n != len(raw) {
		clog.error("UDP send failed:", err)
		return false
	}
	return true
}

@(private = "file")
send_envelope :: proc(session: ^ClientSession, kind: u8, body: []u8) -> bool {
	if !session.open {
		clog.error("UDP socket is not open")
		return false
	}
	body_len := len(body)
	if size_of(NetEnvelope) + body_len > MAX_DATAGRAM {
		clog.error("Envelope too large")
		return false
	}
	buf: [MAX_DATAGRAM]u8
	env := NetEnvelope{
		magic = SESSION_MAGIC,
		kind = kind,
		session_id = u32le(session.session_id),
		body_len = u32le(u32(body_len)),
	}
	mem.copy(&buf[0], &env, size_of(NetEnvelope))
	if body_len > 0 {
		copy(buf[size_of(NetEnvelope):], body)
	}
	n := size_of(NetEnvelope) + body_len
	sent, err := net.send_udp(session.socket, buf[:n], session.server)
	if err != nil || sent != n {
		clog.error("UDP send failed:", err)
		return false
	}
	return true
}

@(private = "file")
reset_lobby_state :: proc(session: ^ClientSession) {
	session.awaiting = false
	session.have_status = false
	clear_identity_state(session)
}

@(private = "file")
clear_identity_state :: proc(session: ^ClientSession) {
	session.awaiting_auth = false
	session.awaiting_chars = false
	session.awaiting_create = false
	session.awaiting_delete = false
	session.awaiting_rts = false
	session.have_rts_state = false
	session.rts_state_len = 0
	session.create_overlay = false
	session.name_overlay = false
	session.delete_overlay = false
	session.loadout_overlay = false
	session.authenticated = false
	session.have_characters = false
	session.char_selected = -1
	session.char_scroll = 0
	delete(session.player_uuid)
	session.player_uuid = ""
	delete(session.auth_error)
	session.auth_error = ""
	delete(session.create_error)
	session.create_error = ""
	delete(session.name_error)
	session.name_error = ""
	delete(session.delete_error)
	session.delete_error = ""
	clear_create_draft(session)
	clear_delete_target(session)
	clear_characters(session)
}

@(private = "file")
clear_characters :: proc(session: ^ClientSession) {
	clear_character_slice(&session.characters)
}

@(private = "file")
clear_character_slice :: proc(chars: ^[dynamic]CharacterSummary) {
	for ch in chars^ {
		delete(ch.id)
		delete(ch.name)
		delete(ch.type)
		delete(ch.info)
	}
	clear(chars)
}

session_clamp_character_selection :: proc(session: ^ClientSession) {
	entries := session_list_entry_count(session)
	if entries <= 0 {
		session.char_selected = -1
		session.char_scroll = 0
		return
	}
	if session.char_selected < 0 || session.char_selected >= entries {
		session.char_selected = 0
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
