package clog

import "base:runtime"

import "core:c/libc"
import "core:fmt"
import "core:sync"
import "core:thread"
import olog "core:log"
import "core:mem"
import "core:time"
import "core:os"
import "core:strings"

import clog "../logging"
import ut "../utility"

// Async Logging Module
/* Usage:
    import "clog"

    main :: proc() {
        clog.create_logger()
        defer clog.destroy_logger()

        clog.info("This is an info message")
        clog.todo("Submit Player Position to Server")

        // HBV (Hold Back Value) logging
        // A way to log values/messages that are held back from being printed/logged until a trigger is called
        clog.hbv(cli.frame_time.historical_frame_count, "client::_begin_game_loop() after present")
        clog.register(cli.frame_time.historical_frame_count, "after-present")
*/

LogEntry :: struct {
  level: olog.Level,
  todo: bool,
  print_to_console: bool,
  log_once: bool, 
  str: string,
  location: runtime.Source_Code_Location,
}

HBVEntry :: struct {
  frame_index: int,
  print_to_console: bool,
  str: string,
  location: runtime.Source_Code_Location,
}

Logger :: struct {
  thread: ^thread.Thread,
  running: bool,
  end: bool,

  mutex: sync.Mutex,
  io_mu: sync.Mutex,
  queue: [dynamic]LogEntry,
  hbv: [128]HBVEntry,
  hbv_index: int,
  trigger: HBVEntry,

  hs: ^ut.HashSet,
}

@(private="file") _logger: ^Logger
@(private="file") _logger_mu: sync.Mutex
@(private="file") _in_flight: int
@(private="file") _log_path: string = "log.txt"
@(private="file") _register_mu: sync.Mutex

@(private="file")
logger_thread_fn :: proc(data: rawptr) {
  // fmt.println("logger_thread_fn begun")
  logger := cast(^Logger) data
  defer logger.running = false

  if os.exists(_log_path) {
    rerr := os.remove(_log_path)
    if rerr != nil {
      // fmt.println("ERROR> Failed to remove file", _log_path, ":", ut.get_errno_string(rerr))
      fmt.println("ERROR> Failed to remove file", _log_path, ":", os.error_string(rerr))
      _discard_queue(logger)
      return
    }
  }

  h, herr := os.open(_log_path, os.O_RDWR | os.O_CREATE, os.perm(0o666))
  if herr != nil {
    // fmt.println("ERROR> Failed to open Logger file", _log_path, "for writing:", ut.get_errno_string(herr))
    fmt.println("ERROR> Failed to open Logger file", _log_path, ":", os.error_string(herr))
    cwd, wd_err := os.get_working_directory(context.temp_allocator)
    if wd_err == nil {
      fmt.println("current working directory:", cwd)
    } else {
      fmt.println("current working directory: unavailable:", os.error_string(wd_err))
    }
    _discard_queue(logger)
    return
  }

  ologger := olog.create_file_logger(h)
  context.logger = ologger
  // create_file_logger takes ownership of the file and closes it on destroy.
  defer {
    sync.lock(&logger.io_mu)
    olog.destroy_file_logger(ologger)
    sync.unlock(&logger.io_mu)
  }

  sync.lock(&logger.io_mu)
  olog.info("*# Logging started #*")
  sync.unlock(&logger.io_mu)

  tick := time.now()

  for {
    sync.lock(&logger.mutex)
    pending := logger.queue
    logger.queue = nil
    stopped := logger.end
    sync.unlock(&logger.mutex)

    if len(pending) > 0 {
      sync.lock(&logger.io_mu)
      for entry in pending {
        olog.log(entry.level, entry.str, location=entry.location)
        delete(entry.str)
      }
      sync.unlock(&logger.io_mu)
    }
    delete(pending)

    if time.diff(tick, time.now()) > time.Second * 5 {
      tick = time.now()
      sync.lock(&logger.io_mu)
      // olog.debug("Logging tick")
      sync.unlock(&logger.io_mu)
    }

    if stopped do break
    time.sleep(time.Millisecond)
  }
  // fmt.println("logger_thread_fn end")
}

@(private="file")
_discard_queue :: proc(logger: ^Logger) {
  sync.lock(&logger.mutex)
  defer sync.unlock(&logger.mutex)
  for entry in logger.queue {
    delete(entry.str)
  }
  clear_dynamic_array(&logger.queue)
}

create_logger :: proc(log_path := "log.txt") {
  // lowest := olog.Level.Debug, opt := olog.Default_File_Logger_Opts, ident := "") {

  // Publish the path before the thread starts. The thread only reads it.
  _log_path = log_path

  logger := new(Logger)
  logger.running = true
  logger.end = false
  logger.hs = ut.hashset_create()
  logger.thread = thread.create_and_start_with_data(logger, logger_thread_fn)

  sync.lock(&_logger_mu)
  _logger = logger
  sync.unlock(&_logger_mu)

  todo("min log levels", delay_date = quick_date(11, 3, 2027))
	return
}

quick_date :: proc(day, month, year: int) -> time.Time {
  t, _ := time.datetime_to_time(year, month, day, 0, 0, 0)
  return t
}

destroy_logger :: proc() {
  // time.sleep(time.Second  * 3)
  sync.lock(&_logger_mu)
  logger := _logger
  sync.unlock(&_logger_mu)
  if logger == nil {
    fmt.println("Logger already destroyed")
    return
  }
  // time.sleep(time.Second  * 2)
  {
    sync.lock(&logger.mutex)
    defer sync.unlock(&logger.mutex)
    logger.end = true
  }
  
  // time.sleep(time.Second  * 2)
  for logger.running {
    time.sleep(time.Millisecond)
  }
  thread.join(logger.thread)

  // Drop the global only when no caller is inside a log procedure.
  for {
    sync.lock(&_logger_mu)
    idle := _in_flight == 0
    if idle {
      _logger = nil
    }
    sync.unlock(&_logger_mu)
    if idle do break
    time.sleep(time.Millisecond)
  }

  ut.hashset_destroy(logger.hs)
  logger.hs = nil

  for entry in logger.queue {
    delete(entry.str)
  }
  delete(logger.queue)

  for entry in logger.hbv {
    if len(entry.str) > 0 {
      delete(entry.str)
    }
  }

  sync.lock(&_register_mu)
  if _register.open && _register.fd != nil {
    _ = os.close(_register.fd)
    _register.open = false
    _register.fd = nil
  }
  sync.unlock(&_register_mu)

  free(logger)
  // fmt.println("Logging Destroyed Successfully")
  time.sleep(time.Millisecond * 100)
}

// Heap-backed format. fmt.tprint uses the shared temporary allocator and races
// when several threads log at once.
@(private="file")
_format :: proc(args: ..any, sep := " ") -> string {
  return fmt.aprint(..args, sep=sep)
}

@(private="file")
_logger_enter :: proc() -> ^Logger {
  sync.lock(&_logger_mu)
  defer sync.unlock(&_logger_mu)
  if _logger == nil {
    return nil
  }
  _in_flight += 1
  return _logger
}

@(private="file")
_logger_leave :: proc() {
  sync.lock(&_logger_mu)
  _in_flight -= 1
  sync.unlock(&_logger_mu)
}

// Same text and level collapse to one hash. 0 and 1 are rejected by the hash set.
@(private="file")
_once_hash :: proc(text: string, level: olog.Level) -> int {
  hash := 57 * len(text) + 31 * int(level) + 17
  for ch in text {
    hash = hash * 131 + int(ch)
  }
  if hash == 0 || hash == 1 {
    hash = 2
  }
  return hash
}

@(private="file")
_write_console :: proc(entry: LogEntry) {
  if !entry.print_to_console do return

  switch entry.level {
    case olog.Level.Debug:
      if entry.todo {
        fmt.println("\033[95m", "TODO] ", entry.location, "> ", entry.str, "\033[0m", sep="")
      } else {
        fmt.println("\033[94m", entry.str, "\033[0m", sep="")
      }
    case olog.Level.Info:
      fmt.println("\033[96m", entry.str, "\033[0m", sep="")
    case olog.Level.Warning:
      fmt.println("\033[93m", entry.location, " WARN] ", entry.str, "\033[0m", sep="")
    case olog.Level.Error:
      fmt.println("\033[91m", "ERROR] ", entry.location, "> ", entry.str, "\033[0m", sep="")
    case olog.Level.Fatal:
      fmt.println("\033[91m", "FATAL] ", entry.str, "\033[0m", sep="")
    case:
      fmt.println("\033[0m", entry.str, sep="")
  }
}

// Caller holds an in-flight reference to logger.
@(private="file")
_enqueue :: proc(logger: ^Logger, entry: LogEntry) {
  sync.lock(&logger.mutex)
  defer sync.unlock(&logger.mutex)

  if logger.end {
    delete(entry.str)
    return
  }

  if entry.log_once {
    hash := _once_hash(entry.str, entry.level)
    if ut.hashset_contains(logger.hs, hash) {
      delete(entry.str)
      return
    }
    ut.hashset_add(logger.hs, hash)
  }

  _write_console(entry)
  append(&logger.queue, entry)
}

May_13_2025: time.Time: { _nsec = 1747127592002777500 } // May 13, 2025 12:59:52.000277750 UTC
todo :: proc(args: ..any, sep := " ", print_to_console := true, log_once := true, delay_date := May_13_2025, location := #caller_location) {
  if time.now()._nsec < delay_date._nsec do return
  logger := _logger_enter()
  if logger == nil do return
  defer _logger_leave()

  // if delay_date._nsec != May_13_2025._nsec {
    // fmt.println("TODO> ", time.now(), " > ", delay_date)
    // fmt.println("TODO> ", time.now()._nsec, " > ", delay_date._nsec)
  // }

  _enqueue(logger, LogEntry{
    level = olog.Level.Debug,
    todo = true,
    str = _format(..args, sep=sep),
    location = location,
    log_once = log_once,
    print_to_console = print_to_console,
  })
}

info :: proc(args: ..any, sep := " ", print_to_console := false, location := #caller_location) {
  logger := _logger_enter()
  if logger == nil do return
  defer _logger_leave()

  _enqueue(logger, LogEntry{
    level = olog.Level.Info,
    str = _format(..args, sep=sep),
    location = location,
    log_once = false,
    print_to_console = print_to_console,
  })
}

mark :: proc(args: ..any, sep := " ", print_to_console := true, location := #caller_location) {
  logger := _logger_enter()
  if logger == nil do return
  defer _logger_leave()

  text := _format(..args, sep=sep)
  defer delete(text)

  sync.lock(&logger.mutex)
  defer sync.unlock(&logger.mutex)
  fmt.print("\033[92m", location)
  if len(args) > 0 do fmt.print(":", text)
  fmt.println("\033[0m", sep="")
}

debug :: proc(args: ..any, sep := " ", print_to_console := true, location := #caller_location) {
  logger := _logger_enter()
  if logger == nil do return
  defer _logger_leave()

  _enqueue(logger, LogEntry{
    level = olog.Level.Debug,
    str = _format(..args, sep=sep),
    location = location,
    log_once = false,
    print_to_console = print_to_console,
  })
}

warn :: proc(args: ..any, sep := " ", print_to_console := true, log_once := false, location := #caller_location) {
  logger := _logger_enter()
  if logger == nil do return
  defer _logger_leave()

  _enqueue(logger, LogEntry{
    level = olog.Level.Warning,
    str = _format(..args, sep=sep),
    location = location,
    log_once = log_once,
    print_to_console = print_to_console,
  })
}

error :: proc(args: ..any, sep := " ", print_to_console := true, location := #caller_location) {
  logger := _logger_enter()
  if logger == nil do return
  defer _logger_leave()

  _enqueue(logger, LogEntry{
    level = olog.Level.Error,
    str = _format(..args, sep=sep),
    location = location,
    log_once = false,
    print_to_console = print_to_console,
  })
}

fatal :: proc(args: ..any, sep := " ", print_to_console := true, location := #caller_location) {
  logger := _logger_enter()
  if logger == nil do return
  defer _logger_leave()

  _enqueue(logger, LogEntry{
    level = olog.Level.Fatal,
    str = _format(..args, sep=sep),
    location = location,
    log_once = false,
    print_to_console = print_to_console,
  })
}

/// ---------------------------------------------------------------------------------------------- ///
/// ---------------------------------------- Async Holdback Values-------------------------------- ///

// Hold-Back-Value
hbv :: proc(frame_index: int, args: ..any, sep := " ", location := #caller_location) {
  logger := _logger_enter()
  if logger == nil do return
  defer _logger_leave()

  str := _format(..args, sep=sep)

  sync.lock(&logger.mutex)
  defer sync.unlock(&logger.mutex)

  if logger.end {
    delete(str)
    return
  }

  slot := &logger.hbv[logger.hbv_index]
  if len(slot.str) > 0 {
    delete(slot.str)
  }
  slot^ = HBVEntry {
    frame_index = frame_index,
    str = str,
    location = location,
  }
  logger.hbv_index = (logger.hbv_index + 1) % len(logger.hbv)
}

// Trigger
trigger :: proc(frame_index: int, args: ..any, sep := " ", print_to_console := true, location := #caller_location) {
  logger := _logger_enter()
  if logger == nil do return
  defer _logger_leave()

  str := _format(..args, sep=sep)

  sync.lock(&logger.mutex)
  defer sync.unlock(&logger.mutex)

  if logger.end {
    delete(str)
    return
  }

  append(&logger.queue, LogEntry {
    str = str,
    location = location,
    print_to_console = print_to_console,
  })
  
  for i := 0; i < len(logger.hbv); i += 1 {
    hbv := logger.hbv[(logger.hbv_index + i) % len(logger.hbv)]
    if len(hbv.str) > 0 && frame_index - hbv.frame_index < 2 {
      append(&logger.queue, LogEntry {
        level = olog.Level.Debug,
        str = strings.clone(hbv.str),
        location = hbv.location,
        log_once = false,
        print_to_console = hbv.print_to_console,
      })
    }
  }
}

@(private)
Register :: struct {
  open: bool,
  fd: ^os.File,
  last_try: time.Time,
}
@(private)
_register: Register

register :: proc(frame_index: int, args: ..any, location := #caller_location) -> bool {
  if _logger_enter() == nil do return false
  defer _logger_leave()

  sync.lock(&_register_mu)
  defer sync.unlock(&_register_mu)

  if !_register.open {
    if time.diff(_register.last_try, time.now()) > time.Second * 5 {
      fd, oen := _register_open()
      if oen != nil {
        error("Failed to open pipe file:", os.error_string(oen), location=location)
        return false
      }
    
      _register.open = true
      _register.fd = fd
      _register.last_try = time.now()
    } else {
      return false
    }
  }

  strp := fmt.aprint("FrameIndex:", frame_index, " Location:", location, " Details:", sep="")
  defer delete(strp)
  strs := fmt.aprint(..args, sep="")
  defer delete(strs)
  str := fmt.aprintln(strp, strs, sep="")
  defer delete(str)

  data: []u8 = transmute([]u8) str
  _, werr := os.write(_register.fd, data)
  if werr != nil {
    error("Failed to write to pipe file:", os.error_string(werr), location=location)
    cen := os.close(_register.fd)
    if cen != nil {
      error("Failed to close pipe file:", os.error_string(cen), location=location)
    }

    _register.open = false
    _register.fd = nil
    _register.last_try = time.now()

    return false
  }

  return true
}