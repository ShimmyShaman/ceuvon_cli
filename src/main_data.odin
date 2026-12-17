package main

import "core:time"

import sdl "vendor:sdl3"

AppData :: struct {
	window:  ^sdl.Window,
	device:  ^sdl.GPUDevice,
	world:   World,
	gui:     GUI,
	gt:      GameTime,
	session: ClientSession,
}

GameTime :: struct {
	start, latest:    time.Time,
	delta, total:     time.Duration,
	deltaf, totalf:   f32,
	frame_count:      u64,
	update_accum:     time.Duration,
	render_accum:     time.Duration,
	timing_frames:    int,
	timing_window:    f32,
	update_ms:        f32,
	render_ms:        f32,
}

AppResultType :: enum {
	Success,
	InitializationFailure,
	RenderFailure,
}
