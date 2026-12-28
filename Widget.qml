import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons as Commons
import qs.Ui

// Shows "Set up Watameen" until ~/.local/bin/watameen exists, then whether
// Watameen's daemon runs for this user, and a dot when this plugin or GitHub's
// latest release is newer than the installed Watameen version. Loading the plugin
// starts no daemon, downloads nothing, writes no file and changes no setting.
// Once a day it makes one request to GitHub (api.github.com), which sees the
// network address and nothing about what the user reads.
BarWidget {
  id: root
  moduleName: "io.github.elemri.watameen"

  readonly property string releasePage: "https://github.com/elemri/watameen-omarchy/releases/latest"
  readonly property string releaseApi: "https://api.github.com/repos/elemri/watameen-omarchy/releases/latest"
  readonly property string installedStateFile: homeDir !== "" ? (homeDir + "/.local/share/watameen/omarchy-installed.json") : ""
  // Pinned watameend SHA-256 for this plugin's release, so a manual ./install of
  // this version is recognized even if omarchy-installed.json carries no version field.
  readonly property string pinnedDaemonSha256: "2377ee139a672f26ce95dd5d2b25f94218d9e009326eca877764b6f663c87c35"
  // The plugin manifest version and the installed app version are tracked separately
  // so updating the plugin before the app still shows the update dot, and a newer
  // GitHub release updates the plugin first before running setup.
  property var pluginVersion: null
  property var installedAppVersion: null
  property var latestVersion: null
  // When GitHub's latest published release is known, target that release rather
  // than an unpublished newer plugin pin from the default branch.
  readonly property var targetVersion: latestVersion !== null ? latestVersion : pluginVersion
  readonly property bool remoteNewerThanPlugin: pluginVersion !== null && latestVersion !== null
    && compareVersions(latestVersion, pluginVersion) > 0
  readonly property bool updateAvailable: installed && installedAppVersion !== null && targetVersion !== null
    && compareVersions(targetVersion, installedAppVersion) > 0
  readonly property string homeDir: Quickshell.env("HOME") || ""
  // Start true so the bar does not flash "Set up Watameen" before the first probe finishes.
  property bool installed: true
  readonly property bool needsSetup: !installed
  readonly property string setupScript: decodeURIComponent(Qt.resolvedUrl("setup").toString().replace(/^file:\/\//, ""))
  // "checking", "running", "missing" or "unknown" (the check failed or ran past its deadline).
  property string status: "checking"
  property bool timedOut: false
  // True from a check's start until its result is set, so a probe that never
  // started (and so never exits) still ends as unknown at the deadline.
  property bool pending: false

  // pgrep -u needs the numeric user id; the session's runtime folder carries it
  // without reading the environment the check itself runs without.
  readonly property string uid: {
    var match = /^\/run\/user\/(\d+)\/?$/.exec(Quickshell.env("XDG_RUNTIME_DIR") || "")
    return match ? match[1] : ""
  }

  readonly property int intervalMs: {
    var seconds = Number(setting("refreshIntervalSec", 15))
    if (!isFinite(seconds)) seconds = 15
    return Math.max(5, Math.min(600, Math.round(seconds))) * 1000
  }

  function check() {
    if (homeDir !== "") {
      if (!installProbe.running) installProbe.running = true
      installedStateView.reload()
    }
    if (uid === "") {
      status = "unknown"
      return
    }
    if (probe.running) return
    timedOut = false
    pending = true
    probe.running = true
    deadline.restart()
  }

  function refreshInstalledAppVersion() {
    try {
      var st = JSON.parse(installedStateView.text() || "")
      if (st && typeof st === "object") {
        var explicit = st.version ? parseVersion(st.version) : null
        if (explicit !== null) {
          installedAppVersion = explicit
          return
        }
        if (pluginVersion !== null && st.bins && st.bins.watameend === pinnedDaemonSha256) {
          installedAppVersion = pluginVersion
          return
        }
        installedAppVersion = st.blocks ? [0, 1, 1] : [0, 1, 0]
        return
      }
    } catch (e) {}
    installedAppVersion = null
  }

  // "v1.2.3" or "1.2.3" as [1, 2, 3]; anything else, a hostile tag included, is null.
  function parseVersion(text) {
    var match = /^v?(\d{1,6})\.(\d{1,6})\.(\d{1,6})$/.exec(String(text))
    return match ? [Number(match[1]), Number(match[2]), Number(match[3])] : null
  }

  function compareVersions(a, b) {
    for (var i = 0; i < 3; i++) {
      if (a[i] !== b[i]) return a[i] > b[i] ? 1 : -1
    }
    return 0
  }

  function checkRelease() {
    if (releaseProbe.running || pluginVersion === null) return
    releaseDeadline.restart()
    releaseProbe.running = true
  }

  // Opens Omarchy's own floating terminal so the user sees and answers everything.
  function startSetup() {
    Quickshell.execDetached(["/usr/bin/omarchy-launch-floating-terminal-with-presentation", "'" + setupScript.replace(/'/g, "'\\''") + "'"])
  }

  // Updates the plugin through Omarchy first when GitHub is ahead of this plugin,
  // and passes --require-version on both routes whenever GitHub's latest release
  // is known so a skipped update or an ahead unpublished checkout never installs
  // the wrong release.
  function startUpdate() {
    var quotedSetup = "'" + setupScript.replace(/'/g, "'\\''") + "'"
    var setupCmd = latestVersion !== null
      ? (quotedSetup + " --require-version " + latestVersion.join("."))
      : quotedSetup
    var cmd = remoteNewerThanPlugin
      ? ("omarchy plugin update io.github.elemri.watameen && " + setupCmd)
      : setupCmd
    Quickshell.execDetached(["/usr/bin/omarchy-launch-floating-terminal-with-presentation", cmd])
  }

  function openReleasePage() {
    Qt.openUrlExternally(releasePage)
  }

  implicitWidth: needsSetup ? setupButton.implicitWidth : button.implicitWidth
  implicitHeight: needsSetup ? setupButton.implicitHeight : button.implicitHeight

  Process {
    id: probe
    // Absolute path and an empty environment, so nothing in the session's
    // PATH or variables can change what runs.
    command: ["/usr/bin/pgrep", "-x", "-c", "-u", root.uid, "watameend"]
    clearEnvironment: true
    environment: ({})
    // No stdout or stderr parser: Quickshell discards both streams, and only
    // the exit status is read.
    onExited: function(exitCode, exitStatus) {
      deadline.stop()
      root.pending = false
      if (root.timedOut) root.status = "unknown"
      else if (exitStatus !== 0) root.status = "unknown"
      else if (exitCode === 0) root.status = "running"
      else if (exitCode === 1) root.status = "missing"
      else root.status = "unknown"
    }
  }

  Process {
    id: installProbe
    command: ["/usr/bin/test", "-x", root.homeDir + "/.local/bin/watameen"]
    clearEnvironment: true
    environment: ({})
    onExited: function(exitCode, exitStatus) {
      root.installed = exitStatus !== 0 || exitCode === 0
    }
  }

  Timer {
    id: deadline
    interval: 2000
    onTriggered: {
      if (probe.running) {
        root.timedOut = true
        probe.signal(9)
      } else if (root.pending) {
        root.pending = false
        root.status = "unknown"
      }
    }
  }

  FileView {
    path: Qt.resolvedUrl("manifest.json").toString().replace(/^file:\/\//, "")
    blockLoading: true
    printErrors: false
    onLoaded: {
      try {
        root.pluginVersion = root.parseVersion(JSON.parse(text()).version)
      } catch (e) {
        root.pluginVersion = null
      }
      root.refreshInstalledAppVersion()
      root.checkRelease()
    }
  }

  FileView {
    id: installedStateView
    path: root.installedStateFile
    blockLoading: false
    printErrors: false
    onLoaded: root.refreshInstalledAppVersion()
    onLoadFailed: root.refreshInstalledAppVersion()
  }

  Process {
    id: releaseProbe
    // Absolute path, empty environment and -q (no .curlrc) so nothing in the
    // session can change what runs or where it connects. HTTPS only, no
    // redirects, a size cap and a time cap; the request carries no cookie,
    // token or identifier beyond a fixed User-Agent.
    command: ["/usr/bin/curl", "-q", "-sS", "-f", "--proto", "=https", "--max-time", "10",
      "--max-filesize", "262144", "-H", "Accept: application/vnd.github+json",
      "-H", "User-Agent: watameen-omarchy-widget", root.releaseApi]
    clearEnvironment: true
    environment: ({})
    stdout: StdioCollector {
      onStreamFinished: {
        var tag = null
        try {
          tag = JSON.parse(text.slice(0, 262144)).tag_name
        } catch (e) {
          tag = null
        }
        root.latestVersion = root.parseVersion(tag)
      }
    }
    onExited: function(exitCode, exitStatus) {
      releaseDeadline.stop()
      if (exitStatus !== 0 || exitCode !== 0) root.latestVersion = null
    }
  }

  Timer {
    id: releaseDeadline
    interval: 12000
    onTriggered: if (releaseProbe.running) releaseProbe.signal(9)
  }

  Timer {
    interval: 86400000
    running: root.pluginVersion !== null
    repeat: true
    onTriggered: root.checkRelease()
  }

  Timer {
    interval: root.intervalMs
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: root.check()
  }

  WidgetButton {
    id: setupButton
    visible: root.needsSetup
    anchors.fill: parent
    bar: root.bar
    text: root.vertical ? "\udb84\udf4b" : "Set up Watameen"
    foreground: Commons.Color.accent
    tooltipText: "One step left: press to finish setting up Watameen."
    onPressed: function(b) {
      if (b === Qt.LeftButton) root.startSetup()
      else if (b === Qt.MiddleButton) root.check()
    }
  }

  BarIconButton {
    id: button
    visible: !root.needsSetup
    anchors.fill: parent
    bar: root.bar
    // Head with a question mark (nf-md-head_question_outline, U+F134B): someone
    // asking "what does this mean?". Above U+FFFF, so QML needs the surrogate pair.
    text: "\udb84\udf4b"
    dimmed: root.status !== "running"
    tooltipText: root.updateAvailable
      ? (root.status === "running" ? "Watameen is running."
        : root.status === "missing" ? "Watameen is not running."
        : root.status === "checking" ? "Checking whether Watameen is running."
        : "Could not tell whether Watameen is running.")
        + " A newer version is out. Press to update Watameen."
      : (root.status === "running" ? "Watameen is running. Highlight text and press the shortcut its installer showed."
        : root.status === "missing" ? "Watameen is not running. Press to open its download page."
        : root.status === "checking" ? "Checking whether Watameen is running."
        : "Could not tell whether Watameen is running. Press to open its download page.")

    onPressed: function(b) {
      if (b === Qt.LeftButton) {
        if (root.updateAvailable) root.startUpdate()
        else if (root.status !== "running") root.openReleasePage()
      } else if (b === Qt.MiddleButton) {
        root.check()
      }
    }
  }

  // Shown only while the latest release is newer than the installed version.
  Rectangle {
    visible: root.updateAvailable && !root.needsSetup
    width: 6
    height: 6
    radius: 3
    color: Commons.Color.accent
    anchors.top: parent.top
    anchors.right: parent.right
    anchors.topMargin: 2
    anchors.rightMargin: 2
  }
}
