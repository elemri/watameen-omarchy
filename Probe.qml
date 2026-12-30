import QtQuick
import Quickshell.Io

Process {
  id: probe
  clearEnvironment: true
  property int timeoutMs: 2000
  readonly property bool pending: deadline.running
  signal result(int code)

  function start() {
    if (pending || running) return
    // A failed start may never emit exited. Arm before asking Quickshell to launch.
    deadline.start()
    running = true
  }

  property Timer deadline: Timer {
    interval: probe.timeoutMs
    onTriggered: {
      if (probe.running) probe.signal(9)
      probe.result(-1)
    }
  }

  onExited: function(exitCode, exitStatus) {
    // A late exit after the deadline must not publish a second, stale result.
    if (!pending) return
    deadline.stop()
    result(exitStatus === 0 ? exitCode : -1)
  }
}
