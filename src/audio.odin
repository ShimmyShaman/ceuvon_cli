package main

import "core:os"
import "core:path/filepath"
import "core:strings"

import ma "vendor:miniaudio"

import clog "shared:logging"

// Player cues loaded from ass/sfx. Each effect is its own sound, so a pickup
// and a return in the same frame both play. Restarting one rewinds that clip only.

SoundEffect :: enum {
	Pickup,
	Return,
	RoundOver,
	Caught,
}

SFX_PATHS := [SoundEffect]string{
	.Pickup    = "ass/sfx/pickup.wav",
	.Return    = "ass/sfx/return.wav",
	.RoundOver = "ass/sfx/round_over.wav",
	.Caught    = "ass/sfx/caught.wav",
}

Audio :: struct {
	engine: ma.engine,
	sounds: [SoundEffect]ma.sound,
	loaded: [SoundEffect]bool,
	ready:  bool,
}

audio: Audio

init_audio :: proc() {
	if ma.engine_init(nil, &audio.engine) != .SUCCESS {
		clog.error("Failed to initialize audio")
		return
	}
	audio.ready = true
	for effect in SoundEffect {
		if !load_sfx(effect, SFX_PATHS[effect]) {
			clog.error("Failed to load", SFX_PATHS[effect])
		}
	}
}

destroy_audio :: proc() {
	if !audio.ready {
		return
	}
	for effect in SoundEffect {
		if audio.loaded[effect] {
			ma.sound_uninit(&audio.sounds[effect])
			audio.loaded[effect] = false
		}
	}
	ma.engine_uninit(&audio.engine)
	audio.ready = false
}

play_sound :: proc(effect: SoundEffect) {
	if !audio.ready || !audio.loaded[effect] {
		return
	}
	sound := &audio.sounds[effect]
	if ma.sound_is_playing(sound) {
		_ = ma.sound_stop(sound)
	}
	if ma.sound_seek_to_pcm_frame(sound, 0) != .SUCCESS {
		clog.error("Failed to rewind sound")
		return
	}
	if ma.sound_start(sound) != .SUCCESS {
		clog.error("Failed to play sound")
	}
}

@(private = "file")
load_sfx :: proc(effect: SoundEffect, rel: string) -> bool {
	path, found := locate_asset(rel)
	if !found {
		return false
	}
	defer delete(path)

	cpath, err := strings.clone_to_cstring(path)
	if err != .None {
		return false
	}
	defer delete(cpath)

	if ma.sound_init_from_file(&audio.engine, cpath, {.DECODE, .NO_SPATIALIZATION}, nil, nil, &audio.sounds[effect]) != .SUCCESS {
		return false
	}
	audio.loaded[effect] = true
	return true
}

locate_asset :: proc(rel: string) -> (path: string, ok: bool) {
	if os.exists(rel) {
		return strings.clone(rel), true
	}
	if len(os.args) == 0 {
		return "", false
	}

	exe_dir := filepath.dir(os.args[0])
	from_exe, exe_err := filepath.join([]string{exe_dir, rel})
	if exe_err != .None {
		return "", false
	}
	if os.exists(from_exe) {
		return from_exe, true
	}
	delete(from_exe)

	from_parent, parent_err := filepath.join([]string{exe_dir, "..", rel})
	if parent_err != .None {
		return "", false
	}
	if os.exists(from_parent) {
		return from_parent, true
	}
	delete(from_parent)
	return "", false
}
