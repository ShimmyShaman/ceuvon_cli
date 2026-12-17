package main

import "core:mem"
import "core:net"

import clog "logging"

// Keep this packet layout identical in ceuvon_cli and ceuvon_srv.
// Wire bytes: magic C U V 1, kind, 3 zero pad bytes, little-endian nonce.

SESSION_PORT :: 47821
SESSION_MAGIC :: u32le(0x31565543)

NET_KIND_CONNECT :: u8(1)
NET_KIND_CONFIRM :: u8(2)
NET_KIND_DISCONNECT :: u8(3)

NetDatagram :: struct {
	magic: u32le,
	kind:  u8,
	_pad:  [3]u8,
	nonce: u32le,
}

#assert(size_of(NetDatagram) == 12)
#assert(offset_of(NetDatagram, kind) == 4)
#assert(offset_of(NetDatagram, nonce) == 8)

SessionScreen :: enum {
	Connect,
	Disconnect,
}

ClientSession :: struct {
	socket:   net.UDP_Socket,
	open:     bool,
	screen:   SessionScreen,
	awaiting:    bool,
	recv_warned: bool,
	nonce:       u32,
	server:      net.Endpoint,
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
	apd.session.server = {
		address = net.IP4_Loopback,
		port = SESSION_PORT,
	}
	clog.debug("UDP client ready for 127.0.0.1 port", SESSION_PORT)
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
	if session.screen == .Disconnect {
		return "Disconnect"
	}
	return "Begin"
}

// Connect sends a datagram and stays on Connect until the matching confirmation arrives.
// Disconnect tells the server, then returns to Connect.
session_on_button :: proc(session: ^ClientSession) {
	switch session.screen {
	case .Connect:
		session.nonce += 1
		if session.nonce == 0 {
			session.nonce = 1
		}
		if send_session(session, NET_KIND_CONNECT) {
			session.awaiting = true
			clog.debug("Sent connect, nonce", session.nonce)
		}
	case .Disconnect:
		if send_session(session, NET_KIND_DISCONNECT) {
			session.awaiting = false
			session.screen = .Connect
			clog.debug("Sent disconnect")
		}
	}
}

poll_session :: proc(session: ^ClientSession) {
	if !session.open {
		return
	}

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
		if pkt.magic != SESSION_MAGIC || pkt.kind != NET_KIND_CONFIRM {
			continue
		}
		if !session.awaiting || pkt.nonce != u32le(session.nonce) {
			continue
		}

		session.awaiting = false
		session.screen = .Disconnect
		clog.debug("Server confirmed the session, nonce", session.nonce)
	}
}

@(private = "file")
send_session :: proc(session: ^ClientSession, kind: u8) -> bool {
	if !session.open {
		clog.error("UDP socket is not open")
		return false
	}

	pkt := NetDatagram{
		magic = SESSION_MAGIC,
		kind = kind,
		nonce = u32le(session.nonce),
	}
	raw := transmute([size_of(NetDatagram)]u8)pkt
	n, err := net.send_udp(session.socket, raw[:], session.server)
	if err != nil || n != len(raw) {
		clog.error("UDP send failed:", err)
		return false
	}
	return true
}
