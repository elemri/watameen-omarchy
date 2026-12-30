import QtQuick
import Quickshell
import Quickshell.Io

ShellRoot {
  id: test

  function require(condition, message) {
    if (!condition) {
      console.error(message)
      Qt.exit(1)
    }
  }

  // The marketplace review requires rejecting bad inputs before the desktop
  // buffers them, even if the first 16 KiB alone would be valid JSON.
  Widget { id: widget }
  property var files: []
  property FileProbe stateFile
  property int startup: 0
  property int remaining: 0
  property int step: 0
  readonly property var badPaths: ["/tmp/oversize", "/tmp/pipe", "/tmp/link", "/tmp/missing", "/tmp"]

  Component.onCompleted: {
    for (var child of widget.data) {
      if (!(child instanceof Probe)) continue
      if (child instanceof FileProbe) {
        files.push(child)
        if (child.path === widget.installedStateFile) stateFile = child
        if (child.path === widget.setupScript) continue
      }
      ++startup
      child.result.connect(ready)
    }
  }

  function ready() {
    if (!startup || --startup !== 0) return
    require(widget.status === "missing", "pgrep did not finish")
    require(widget.installed && widget.updateAvailable && String(widget.installedAppVersion) === "0,1,1",
            "offline update check did not recognize the legacy installation")
    require(files.length === 4, "expected state, manifest, app and setup checks")
    for (let file of files) {
      file.result.connect(code => checkFile(file, code))
    }
    next()
  }

  function next() {
    if (step === badPaths.length) {
      stateFile.path = "/tmp/limit"
      widget.check()
      return
    }
    remaining = files.length
    for (var file of files) {
      file.path = badPaths[step]
      file.start()
    }
  }

  function checkFile(file, code) {
    if (step === badPaths.length) {
      if (file === stateFile) {
        require(code === 0 && file.stdout.text.length === 16384, "exact limit failed")
        require(String(widget.installedAppVersion) === "0,1,2", "fresh version did not recover")
        overflow.start()
      }
      return
    }
    require(code === 1, file.path + " was accepted or stalled: " + code)
    require(!file.stdout || file.stdout.text.length === 0, "buffered rejected input: " + file.path)
    if (--remaining !== 0) return
    require(!widget.installed && !widget.updateAvailable && widget.pluginVersion === null
            && widget.installedAppVersion === null, "kept stale state for " + file.path)
    console.log("Rejected", file.path, "on all four paths")
    ++step
    Qt.callLater(next)
  }

  FileProbe {
    id: overflow
    // This regular file reports size zero but produces more than one byte.
    path: "/proc/self/status"
    maxBytes: 1
    stdout: StdioCollector { id: output; waitForEnd: true }
    onResult: code => {
      test.require(code === 1 && !output.text, "trusted the reported size alone")
      blocked.start()
    }
  }

  // A real reader stalled on a pipe must be killed, not just marked failed.
  Probe {
    id: blocked
    command: ["/usr/bin/cat", "/tmp/pipe"]
    timeoutMs: 250
    property int results: 0
    onResult: code => {
      ++results
      test.require(code === -1, "blocked process succeeded")
    }
    onExited: (code, status) => {
      test.require(status !== 0 && results === 1, "expected one timeout and a killed reader")
      console.log("Passed byte limits, version recovery and blocked-reader deadline")
      Qt.quit()
    }
  }
}
