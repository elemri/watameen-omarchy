import QtQuick
import Quickshell

// Loads the plugin the way Omarchy's bar does and presses what it offers.
ShellRoot {
  id: test
  property Item widget

  Component.onCompleted: {
    var component = Qt.createComponent("file://" + Quickshell.env("PLUGIN") + "/Widget.qml")
    if (component.status === Component.Error) console.error(component.errorString())
    widget = component.createObject(null)
  }

  Timer {
    interval: 20
    repeat: true
    running: true
    onTriggered: {
      var bar = test.widget
      if (!bar.needsSetup && (bar.targetVersion === null || bar.installedAppVersion === null)) return
      running = false
      if (!bar.needsSetup && !bar.updateAvailable) {
        console.log("No update offered")
        Qt.quit()
        return
      }
      for (var button of bar.children) {
        if (button.visible && button.triggerPress) button.triggerPress(Qt.LeftButton)
      }
    }
  }
}
