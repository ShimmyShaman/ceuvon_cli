#+build linux
package clog

import "core:os"

// POSIX fifo. A reader has to be attached or the non-blocking open fails.
@(private)
_register_open :: proc() -> (fd: ^os.File, err: os.Error) {
	return os.open("/home/rolly/proj/cass/rip/rpipe", {.Write, .Non_Blocking}, os.perm(0o666))
}
