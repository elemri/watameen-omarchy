import QtQuick

Probe {
  required property string path
  required property int maxBytes
  property bool executableOnly: false

  // O_PATH pins the target without opening a device or waiting for a pipe.
  // Reopen only that descriptor, not a possibly replaced path. Check the actual
  // bytes too: a file can grow after fstat or report a misleading size.
  command: ["/usr/bin/python3", "-I", "-S", "-B", "-c", `
import os, signal, stat, sys

path, limit, mode, timeout_ms = sys.argv[1:]
limit = int(limit)
signal.setitimer(signal.ITIMER_REAL, int(timeout_ms) / 1000)
try:
    fd = os.open(path, os.O_PATH | os.O_NOFOLLOW)
    info = os.fstat(fd)
    if not stat.S_ISREG(info.st_mode) or info.st_size > limit:
        sys.exit(1)
    source = f'/proc/self/fd/{fd}'
    if mode == 'executable':
        sys.exit(0 if os.access(source, os.X_OK) else 1)
    with open(source, 'rb', buffering=0) as stream:
        data = stream.read(limit)
        if stream.read(1):
            sys.exit(1)
    sys.stdout.buffer.write(data)
except OSError:
    sys.exit(1)
`, path, String(maxBytes), executableOnly ? "executable" : "read", String(timeoutMs)]
}
