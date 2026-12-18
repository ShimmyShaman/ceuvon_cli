package main

import "core:crypto"
import "core:mem"
import "core:net"
import "core:os"
import "core:time"

import clog "logging"

// Keep this packet layout identical in ceuvon_cli and ceuvon_srv.
// Wire bytes, little-endian:
//   magic C U V 1 | kind u8 | 3 zero pad bytes | nonce u32
//   | client send time in milliseconds u32 | population u32
// CONNECT and DISCONNECT nonce is the client session id.
// PING and PONG nonce is the per-ping uid. A pong echoes that uid and the client send time.
// Population is the number of sessions still inside the server lease, including this client.
// Latency is how long that pong took.

SESSION_PORT :: 47821
SESSION_MAGIC :: u32le(0x31565543)
LOBBY_PING_INTERVAL :: 5 * time.Second
SESSION_ID_FILE :: "session.id"

NET_KIND_CONNECT :: u8(1)
NET_KIND_CONFIRM :: u8(2)
NET_KIND_DISCONNECT :: u8(3)
NET_KIND_PING :: u8(4)
NET_KIND_PONG :: u8(5)

NetDatagram :: struct {
	magic:      u32le,
	kind:       u8,
	_pad:       [3]u8,
	nonce:      u32le,
	sent_ms:    u32le,
	population: u32le,
}

#assert(size_of(NetDatagram) == 20)
#assert(offset_of(NetDatagram, kind) == 4)
#assert(offset_of(NetDatagram, nonce) == 8)
#assert(offset_of(NetDatagram, sent_ms) == 12)
#assert(offset_of(NetDatagram, population) == 16)

SessionScreen :: enum {
	Connect,
	Lobby,
}

ClientSession :: struct {
	socket:       net.UDP_Socket,
	open:         bool,
	screen:       SessionScreen,
	awaiting:     bool,
	recv_warned:  bool,
	have_status:  bool,
	session_id:   u32,
	ping_seq:     u32,
	ping_nonce:   u32,
	ping_sent_ms: u32le,
	latency_ms:   int,
	population:   u32,
	epoch:        time.Time,
	last_ping:    time.Time,
	ping_sent:    time.Time,
	server:       net.Endpoint,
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
	clog.debug("UDP client ready for 127.0.0.1 port", SESSION_PORT, "session", apd.session.session_id)
	return
}

destroy_session :: proc(session: ^ClientSession) {
	if !session.open {
		return
	}
	net.close(session.socket)
	session.open = false
}

session_button_label :: proc(session: ^ClientSession) -> string {
	if session.screen == .Lobby {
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
	case .Lobby:
		if send_session(session, NET_KIND_DISCONNECT, session.session_id, 0) {
			session.awaiting = false
			session.screen = .Connect
			session.have_status = false
			clog.debug("Sent disconnect, session", session.session_id)
		}
	}
}

poll_session :: proc(session: ^ClientSession) {
	if !session.open {
		return
	}

	// Read before and after the ping so a fast reply is timed in this poll, not one frame later.
	recv_session(session)
	send_lobby_ping(session)
	recv_session(session)
}

@(private = "file")
recv_session :: proc(session: ^ClientSession) {
	buf: [256]u8
	for {
		n, _, err := net.recv_udp(session.socket, buf[:])
		if err != nil {
			if err != .Would_Block && err != .Connection_Refused && !session.recv_warned {
				session.recv_warned = true
				clog.warn("UDP recv:", err)
			}
			return
		}
		if n < size_of(NetDatagram) {
			continue
		}

		pkt: NetDatagram
		mem.copy(&pkt, &buf[0], size_of(NetDatagram))
		if pkt.magic != SESSION_MAGIC {
			continue
		}

		switch pkt.kind {
		case NET_KIND_CONFIRM:
			if !session.awaiting || pkt.nonce != u32le(session.session_id) {
				continue
			}
			session.awaiting = false
			session.screen = .Lobby
			session.last_ping = {}
			session.ping_nonce = 0
			session.have_status = false
			clog.debug("Server confirmed the session, id", session.session_id)
		case NET_KIND_PONG:
			if session.screen != .Lobby || pkt.nonce != u32le(session.ping_nonce) || pkt.sent_ms != session.ping_sent_ms {
				continue
			}
			ms := time.duration_milliseconds(time.since(session.ping_sent))
			if ms < 0 {
				continue
			}
			session.latency_ms = int(ms + 0.5)
			session.population = u32(pkt.population)
			session.have_status = true
			clog.debug("Lobby ping", session.latency_ms, "ms,", session.population, "users")
		}
	}
}

@(private = "file")
send_lobby_ping :: proc(session: ^ClientSession) {
	if session.screen != .Lobby {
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
