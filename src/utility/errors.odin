package utility

import "core:c/libc"
import "core:os"

// get_errno_string :: proc(errno: os.error_code) -> (str: string) {
//   when ODIN_OS == .Linux {
//     switch errno {
//       case os.ERROR_NONE:
//         return "No error"
//       case os.EPERM:
//         return "Operation not permitted"
//       case os.ENOENT:
//         return "No such file or directory"
//       case os.ESRCH:
//         return "No such process"
//       case os.EINTR:
//         return "Interrupted system call"
//       case os.EIO:
//         return "I/O error"
//       case os.ENXIO:
//         return "No such device or address"
//       case os.EBADF:
//         return "Bad file descriptor"
//       case os.EAGAIN:
//         return "Resource temporarily unavailable"
//       case os.ENOMEM:
//         return "Out of memory"
//       case os.EACCES:
//         return "Permission denied"
//       case os.EFAULT:
//         return "Bad address"
//       case os.EEXIST:
//         return "File exists"
//       case os.ENODEV:
//         return "No such device"
//       case os.ENOTDIR:
//         return "Not a directory"
//       case os.EISDIR:
//         return "Is a directory"
//       case os.EINVAL:
//         return "Invalid argument"
//       case os.ENFILE:
//         return "Too many open files in system"
//       case os.EMFILE:
//         return "Too many open files"
//       case os.ETXTBSY:
//         return "Text file busy"
//       case os.EFBIG:
//         return "File too large"
//       case os.ENOSPC:
//         return "No space left on device"
//       case os.ESPIPE:
//         return "Illegal seek"
//       case os.EROFS:
//         return "Read-only file system"
//       case os.EPIPE:
//         return "Broken pipe"
//       case os.ERANGE:
//         return "Result too large"
//       case os.ENAMETOOLONG:
//         return "File name too long"
//       case os.ENOLCK:
//         return "No record locks available"
//       case os.ENOSYS:
//         return "Function not implemented"
//       case os.ENOTEMPTY:
//         return "Directory not empty"
//       case os.ELOOP:
//         return "Too many symbolic links encountered"
//       case os.ENOMSG:
//         return "No message of desired type"
//       case os.EIDRM:
//         return "Identifier removed"
//       case os.ECHRNG:
//         return "Channel number out of range"
//       case os.EL2NSYNC:
//         return "Level 2 not synchronized"
//       case os.EL3HLT:
//         return "Level 3 halted"
//       case os.EL3RST:
//         return "Level 3 reset"
//       case os.ELNRNG:
//         return "Link number out of range"
//       case os.EUNATCH:
//         return "Protocol driver not attached"
//       case os.ENOCSI:
//         return "No CSI structure available"
//       case os.EL2HLT:
//         return "Level 2 halted"
//       case os.EBADE:
//         return "Invalid exchange"
//       case os.EBADR:
//         return "Invalid request descriptor"
//       case os.EXFULL:
//         return "Exchange full"
//       case os.ENOANO:
//         return "No anode"
//       case os.EBADRQC:
//         return "Invalid request code"
//       case os.EBADSLT:
//         return "Invalid slot"
//       case os.EBFONT:
//         return "Bad font file format"
//       case os.ENOSTR:
//         return "Device not a stream"
//       case os.ENODATA:
//         return "No data available"
//       case os.ETIME:
//         return "Timer expired"
//       case os.ENOSR:
//         return "Out of streams resources"
//       case os.ENONET:
//         return "Machine is not on the network"
//       case os.ENOPKG:
//         return "Package not installed"
//       case os.EREMOTE:
//         return "Object is remote"
//       case os.ENOLINK:
//         return "Link has been severed"
//       case os.EADV:
//         return "Advertise error"
//       case os.ESRMNT:
//         return "Srmount error"
//       case os.ECOMM:
//         return "Communication error on send"
//       case os.EPROTO:
//         return "Protocol error"
//       case os.EMULTIHOP:
//         return "Multihop attempted"
//       case os.EDOTDOT:
//         return "RFS specific error"
//       case os.EBADMSG:
//         return "Not a data message"
//       case os.EOVERFLOW:
//         return "Value too large for defined data type"
//       case os.ENOTUNIQ:
//         return "Name not unique on network"
//       case os.EBADFD:
//         return "File descriptor in bad state"
//       case os.EREMCHG:
//         return "Remote address changed"
//       case os.ELIBACC:
//         return "Cannot access a needed shared library"
//       case os.ELIBBAD:
//         return "Accessing a corrupted shared library"
//       case os.ELIBSCN:
//         return ".lib section in a.out corrupted"
//       case os.ELIBMAX:
//         return "Attempting to link in too many shared libraries"
//       case os.ELIBEXEC:
//         return "Cannot exec a shared library directly"
//       case os.EILSEQ:
//         return "Illegal byte sequence"
//       case os.ERESTART:
//         return "Interrupted system call should be restarted"
//       case os.ESTRPIPE:
//         return "Streams pipe error"
//       case os.EUSERS:
//         return "Too many users"
//       case os.ENOTSOCK:
//         return "Socket operation on non-socket"
//       case os.EDESTADDRREQ:
//         return "Destination address required"
//       case os.EMSGSIZE:
//         return "Message too long"
//       case os.EPROTOTYPE:
//         return "Protocol wrong type for socket"
//       case os.ENOPROTOOPT:
//         return "Protocol not available"
//       // case os.EPROTONOSUPPORT:
//       //   return "Protocol not supported"
//       // case os.ESOCKTNOSUPPORT:
//       //   return "Socket type not supported"
//       case os.EOPNOTSUPP:
//         return "Operation not supported on transport endpoint"
//       case os.EPFNOSUPPORT:
//         return "Protocol family not supported"
//       case os.EAFNOSUPPORT:
//         return "Address family not supported by protocol"
//       case os.EADDRINUSE:
//         return "Address already in use"
//       case os.EADDRNOTAVAIL:
//         return "Cannot assign requested address"
//       case os.ENETDOWN:
//         return "Network is down"
//       case os.ENETUNREACH:
//         return "Network is unreachable"
//       case os.ENETRESET:
//         return "Network dropped connection because of reset"
//       case os.ECONNABORTED:
//         return "Software caused connection abort"
//       case os.ECONNRESET:
//         return "Connection reset by peer"
//       case os.ENOBUFS:
//         return "No buffer space available"
//       case os.EISCONN:
//         return "Transport endpoint is already connected"
//       case os.ENOTCONN:
//         return "Transport endpoint is not connected"
//       case os.ESHUTDOWN:
//         return "Cannot send after transport endpoint shutdown"
//       case os.ETOOMANYREFS:
//         return "Too many references: cannot splice"
//       case os.ETIMEDOUT:
//         return "Connection timed out"
//       case os.ECONNREFUSED:
//         return "Connection refused"
//       case os.EHOSTDOWN:
//         return "Host is down"
//       case os.EHOSTUNREACH:
//         return "No route to host"
//       case os.EALREADY:
//         return "Operation already in progress"
//       case os.EINPROGRESS:
//         return "Operation now in progress"
//       case os.ESTALE:
//         return "Stale file handle"
//       case os.EUCLEAN:
//         return "Structure needs cleaning"
//       case os.ENOTNAM:
//         return "Not a XENIX named type file"
//       case os.ENAVAIL:
//         return "No XENIX semaphores available"
//       case os.EISNAM:
//         return "Is a named type file"
//       case os.EREMOTEIO:
//         return "Remote I/O error"
//       case os.EDQUOT:
//         return "Quota exceeded"
//       case os.ENOMEDIUM:
//         return "No medium found"
//       case os.EMEDIUMTYPE:
//         return "Wrong medium type"
//       case os.ECANCELED:
//         return "Operation Canceled"
//       case os.ENOKEY:
//         return "Required key not available"
//       case os.EKEYEXPIRED:
//         return "Key has expired"
//       case os.EKEYREVOKED:
//         return "Key was revoked"
//       case os.EKEYREJECTED:
//         return "Key was rejected by service"
//       case os.EOWNERDEAD:
//         return "Owner died"
//       case os.ENOTRECOVERABLE:
//         return "State not recoverable"
//       case os.ERFKILL:
//         return "Operation not possible due to RF-kill"
//       case os.EHWPOISON:
//         return "Memory page has hardware error"
//       case:
//         return "Unknown Linux error"
//     }
//   } else when ODIN_OS == .Windows {
//     // Windows specific error codes
//     switch errno {
//       case os.ERROR_NONE:
//         return "No error"
//       case os.ERROR_FILE_NOT_FOUND:
//         return "File not found"
//       case os.ERROR_PATH_NOT_FOUND:
//         return "Path not found"
//       case os.ERROR_ACCESS_DENIED:
//         return "Access denied"
//       case os.ERROR_INVALID_HANDLE:
//         return "Invalid handle"
//       case os.ERROR_NOT_ENOUGH_MEMORY:
//         return "Not enough memory"
//       case os.ERROR_NO_MORE_FILES:
//         return "No more files"
//       case os.ERROR_HANDLE_EOF:
//         return "Handle EOF"
//       case os.ERROR_NETNAME_DELETED:
//         return "Network name deleted"
//       case os.ERROR_FILE_EXISTS:
//         return "File exists"
//       case os.ERROR_INVALID_PARAMETER:
//         return "Invalid parameter"
//       case os.ERROR_BROKEN_PIPE:
//         return "Broken pipe"
//       case os.ERROR_BUFFER_OVERFLOW:
//         return "Buffer overflow"
//       case os.ERROR_INSUFFICIENT_BUFFER:
//         return "Insufficient buffer"
//       case os.ERROR_MOD_NOT_FOUND:
//         return "Module not found"
//       case os.ERROR_PROC_NOT_FOUND:
//         return "Procedure not found"
//       case os.ERROR_DIR_NOT_EMPTY:
//         return "Directory not empty"
//       case os.ERROR_ALREADY_EXISTS:
//         return "Already exists"
//       case os.ERROR_ENVVAR_NOT_FOUND:
//         return "Environment variable not found"
//       case os.ERROR_MORE_DATA:
//         return "More data available"
//       case os.ERROR_OPERATION_ABORTED:
//         return "Operation aborted"
//       case os.ERROR_IO_PENDING:
//         return "I/O pending"
//       case os.ERROR_NOT_FOUND:
//         return "Not found"
//       case os.ERROR_PRIVILEGE_NOT_HELD:
//         return "Privilege not held"
//       case os.WSAEACCES:
//         return "Socket access error"
//       case os.WSAECONNRESET:
//         return "Connection reset by peer"
//       case os.ERROR_FILE_IS_PIPE:
//         return "File is a pipe"
//       case os.ERROR_FILE_IS_NOT_DIR:
//         return "File is not a directory"
//       case:
//         return "Unknown Windows error"
//     }
//   }

//   return "Unknown"
// }