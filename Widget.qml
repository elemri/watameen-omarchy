import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons as Commons
import qs.Ui

// Shows "Set up Watameen" until ~/.local/bin/watameen is executable, then whether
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
  // The plugin manifest version and the installed app version are tracked separately
  // so updating the plugin before the app still shows the update dot, and a newer
  // GitHub release updates the plugin first before running setup.
  property var pluginVersion: null
  property var installedAppVersion: null
  property var latestVersion: null
  // The exact commit latestVersion was published from. Set whenever latestVersion is.
  property string releaseCommit: ""
  // When GitHub's latest published release is known, target that release rather
  // than an unpublished newer plugin pin from the default branch. Defer the
  // offline plugin fallback while the GitHub check is still in flight.
  readonly property var targetVersion: latestVersion !== null ? latestVersion
    : (releaseProbe.pending ? null : pluginVersion)
  readonly property bool remoteNewerThanPlugin: pluginVersion !== null && latestVersion !== null
    && compareVersions(latestVersion, pluginVersion) > 0
  readonly property bool updateAvailable: installed && installedAppVersion !== null && targetVersion !== null
    && compareVersions(targetVersion, installedAppVersion) > 0
  readonly property string homeDir: Quickshell.env("HOME") || ""
  // Start true so the bar does not flash "Set up Watameen" before the first probe finishes.
  property bool installed: true
  readonly property bool needsSetup: !installed
  readonly property string setupScript: decodeURIComponent(Qt.resolvedUrl("setup").toString().replace(/^file:\/\//, ""))
  // SHA-256 of the setup script shipped with this widget. Change both together;
  // tests/run fails when they differ.
  readonly property string setupSha256: "63960d680f1baedb6f32a637b557f34246997eb2c3ad223f5f3ab7fc7169851c"
  // Runs in the terminal after any plugin update. It travels inside the command
  // itself, so an update cannot replace it. It reads the script once, compares
  // those bytes and runs the same bytes, so a later change to the file is never
  // used. A 40-digit value is a release commit, whose own copy of the script git
  // holds; otherwise it is the script's SHA-256. Each read takes at most 64 KiB and
  // one byte more to detect overflow, and one two-second deadline covers both.
  readonly property string launcher: `
import hashlib, os, signal, stat, subprocess, sys

path, expected, *args = sys.argv[1:]
limit = 64 * 1024
released = len(expected) == 40
problem = 'is not the one expected'

def late(*_):
    raise TimeoutError

signal.signal(signal.SIGALRM, late)
signal.setitimer(signal.ITIMER_REAL, 2)
try:
    fd = os.open(path, os.O_PATH | os.O_NOFOLLOW)
    source = f'/proc/self/fd/{fd}'
    script = None
    if stat.S_ISREG(os.fstat(fd).st_mode) and os.access(source, os.X_OK):
        with open(source, 'rb') as stream:
            script = stream.read(limit + 1)
    if script is None or len(script) > limit:
        problem = 'is not an executable file of at most 64 KiB'
    elif released:
        repository = os.path.join(os.path.dirname(path), '.git')
        with subprocess.Popen(['/usr/bin/git', '--no-replace-objects', '--git-dir', repository, 'cat-file', 'blob',
                               expected + ':setup'], stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, env={}) as git:
            try:
                if script == git.stdout.read(limit + 1) and git.wait() == 0:
                    problem = ''
            finally:
                git.kill()
    elif hashlib.sha256(script).hexdigest() == expected:
        problem = ''
    # A timer left running would end the script: it survives execv.
    signal.setitimer(signal.ITIMER_REAL, 0)
except TimeoutError:
    problem = 'could not be checked in two seconds'
except OSError:
    problem = 'is missing or cannot be read'
if problem:
    # Omarchy also reports success for an update the user skipped.
    retry = 'If you skipped the update, nothing more is needed.\\nOtherwise, press' if released else 'Press'
    sys.exit(f'Watameen was not set up: its setup script {problem}, so nothing from it ran.\\n{retry} Watameen '
             'in the bar to try again. If that does not help, remove the plugin and add it again.')
# Python ignores SIGPIPE, and a program it starts this way would inherit that.
signal.signal(signal.SIGPIPE, signal.SIG_DFL)
os.execv('/bin/bash', ['/bin/bash', '-c', script, path, *args])
`
  // "checking", "running", "missing" or "unknown" (the check failed or ran past its deadline).
  property string status: "checking"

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
      installProbe.start()
      stateProbe.start()
    }
    if (uid === "") status = "unknown"
    else probe.start()
  }

  function refreshInstalledAppVersion(raw) {
    try {
      var st = JSON.parse(raw || "")
      if (st && typeof st === "object") {
        var explicit = st.version ? parseVersion(st.version) : null
        if (explicit !== null) {
          installedAppVersion = explicit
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
    if (pluginVersion !== null) releaseProbe.start()
  }

  function startSetup(update) {
    var updatePlugin = update && remoteNewerThanPlugin
    var args = ["/usr/bin/python3", "-I", "-S", "-B", "-c", launcher, setupScript,
      updatePlugin ? releaseCommit : setupSha256]
    if (update && latestVersion !== null) args.push("--require-version", latestVersion.join("."))
    var cmd = args.map(arg => "'" + arg.replace(/'/g, "'\\''") + "'").join(" ")
    if (updatePlugin) cmd = "omarchy plugin update io.github.elemri.watameen && " + cmd
    Quickshell.execDetached(["/usr/bin/omarchy-launch-floating-terminal-with-presentation", cmd])
  }

  function openReleasePage() {
    Qt.openUrlExternally(releasePage)
  }

  implicitWidth: needsSetup ? setupButton.implicitWidth : button.implicitWidth
  implicitHeight: needsSetup ? setupButton.implicitHeight : button.implicitHeight

  Probe {
    id: probe
    // No output parser: the daemon check uses only pgrep's exit status.
    command: ["/usr/bin/pgrep", "-x", "-c", "-u", root.uid, "watameend"]
    onResult: code => root.status = code === 0 ? "running" : code === 1 ? "missing" : "unknown"
  }

  FileProbe {
    id: installProbe
    path: root.homeDir + "/.local/bin/watameen"
    maxBytes: 64 * 1024 * 1024
    executableOnly: true
    onResult: code => {
      if (code === 0 || code === 1) root.installed = code === 0
    }
  }

  FileProbe {
    id: manifestProbe
    path: decodeURIComponent(Qt.resolvedUrl("manifest.json").toString().replace(/^file:\/\//, ""))
    maxBytes: 16 * 1024
    stdout: StdioCollector { id: manifestJson; waitForEnd: true }
    Component.onCompleted: start()
    onResult: code => {
      try {
        root.pluginVersion = code === 0 ? root.parseVersion(JSON.parse(manifestJson.text).version) : null
      } catch (e) {
        root.pluginVersion = null
      }
      root.checkRelease()
    }
  }

  FileProbe {
    id: stateProbe
    path: root.installedStateFile
    maxBytes: 16 * 1024
    stdout: StdioCollector { id: stateJson; waitForEnd: true }
    onResult: code => root.refreshInstalledAppVersion(code === 0 ? stateJson.text : "")
  }

  Probe {
    id: releaseProbe
    timeoutMs: 12000
    // Absolute path, empty environment and -q (no .curlrc) so nothing in the
    // session can change what runs or where it connects. HTTPS only, no
    // redirects, a size cap and a time cap; the request carries no cookie,
    // token or identifier beyond a fixed User-Agent.
    command: ["/usr/bin/curl", "-q", "-sS", "-f", "--proto", "=https", "--max-time", "10",
      "--max-filesize", "262144", "-H", "Accept: application/vnd.github+json",
      "-H", "User-Agent: watameen-omarchy-widget", root.releaseApi]
    stdout: StdioCollector { id: releaseJson; waitForEnd: true }
    // Offer only a release whose tag GitHub has locked and which names its exact
    // commit: without one, an updated setup script could not be checked.
    onResult: code => {
      var version = null, commit = ""
      try {
        var release = code === 0 ? JSON.parse(releaseJson.text) : {}
        if (release.immutable === true && /^[0-9a-f]{40}$/.test(release.target_commitish)) {
          version = root.parseVersion(release.tag_name)
          commit = String(release.target_commitish)
        }
      } catch (e) {}
      root.releaseCommit = commit
      root.latestVersion = version
    }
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
      if (b === Qt.LeftButton) root.startSetup(false)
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
        if (root.updateAvailable) root.startSetup(true)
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
