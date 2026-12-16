#+build windows
package clog

import "core:os"

// Windows named pipe. Synchronous write: an overlapped non-blocking handle
// does not match os.write, which expects the write to finish in the call.
@(private)
_register_open :: proc() -> (fd: ^os.File, err: os.Error) {
	return os.open(`\\.\pipe\ceuvon-rpipe`, {.Write}, os.perm(0o666))
}
