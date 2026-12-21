package main

import "core:fmt"
import "core:os"
import "core:strings"

import clog "shared:logging"

DEFAULT_MOCK_ID :: "player"
DEFAULT_MOCK_PROOF :: "ceuvon-mock"
MOCK_ALIAS_PREFIX :: "mock:"

ClientConfig :: struct {
	mock_id:    string,
	mock_proof: string,
}

parse_client_config :: proc() -> ClientConfig {
	cfg := ClientConfig{
		mock_id = strings.clone(DEFAULT_MOCK_ID),
		mock_proof = strings.clone(DEFAULT_MOCK_PROOF),
	}
	args := os.args[1:]
	for i := 0; i < len(args); i += 1 {
		arg := args[i]
		if value, ok := flag_value(args, &i, "--mock-id"); ok {
			delete(cfg.mock_id)
			cfg.mock_id = strings.clone(value)
			continue
		}
		if value, ok := flag_value(args, &i, "--mock-proof"); ok {
			delete(cfg.mock_proof)
			cfg.mock_proof = strings.clone(value)
			continue
		}
		clog.warn("Unknown client argument:", arg)
	}
	if len(cfg.mock_id) == 0 {
		delete(cfg.mock_id)
		cfg.mock_id = strings.clone(DEFAULT_MOCK_ID)
	}
	return cfg
}

destroy_client_config :: proc(cfg: ^ClientConfig) {
	delete(cfg.mock_id)
	delete(cfg.mock_proof)
	cfg^ = {}
}

mock_platform_alias :: proc(cfg: ClientConfig) -> string {
	return fmt.aprintf("%s%s", MOCK_ALIAS_PREFIX, cfg.mock_id)
}

@(private = "file")
flag_value :: proc(args: []string, i: ^int, name: string) -> (value: string, ok: bool) {
	arg := args[i^]
	prefix := fmt.tprintf("%s=", name)
	if strings.has_prefix(arg, prefix) {
		return arg[len(prefix):], true
	}
	if arg == name {
		if i^ + 1 >= len(args) {
			clog.error("Missing value for", name)
			return "", false
		}
		i^ += 1
		return args[i^], true
	}
	return "", false
}
