import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.Commons as Commons
import qs.Ui

// Runs the sky as a program of its own: it needs a web engine, which the shell does not have.
// Based on https://github.com/unvalley/ascii-sky by unvalley (MIT).
Item {
  id: root

  property var shell: null

  readonly property string program: decodeURIComponent(
    String(Qt.resolvedUrl("wallpaper/ascii-sky-wallpaper")).replace(/^file:\/\//, ""))
  readonly property int missingLibraries: 3
  readonly property int shortestRetry: 2000
  readonly property int longestRetry: 60000
  property int retryDelay: shortestRetry
  property double startedAt: 0

  // Rebuilt, and sent again, whenever the language changes.
  readonly property string menu: JSON.stringify({
    labels: {
      light: strings.t("day"),
      sunset: strings.t("sunset"),
      dark: strings.t("night"),
      auto: strings.t("auto")
    },
    uninstall: strings.t("uninstall"),
    rtl: Commons.I18n.rightToLeft
  })
  onMenuChanged: sendMenu()

  function sendMenu() {
    if (sky.running) sky.write(menu + "\n")
  }

  // The sky's colours, which the program writes to shell.toml; undefined once it has quit.
  // Some of the shell, like the message shown while an app opens, takes its background
  // from the base palette, which shell.toml cannot set.
  readonly property var paletteRoles: ["background", "foreground", "accent", "urgent", "warning"]
  readonly property var shellValues: Commons.Color.shellValues
  property bool painted: false
  onShellValuesChanged: paint()

  function paint() {
    var ours = shellValues["ascii-sky.background"] !== undefined
    if (!ours) {
      if (painted) unpaint()
      return
    }
    painted = true
    for (var i = 0; i < paletteRoles.length; i++) {
      var colour = shellValues["ascii-sky." + paletteRoles[i]]
      if (colour) Commons.Color[paletteRoles[i]] = colour
    }
  }

  function unpaint() {
    painted = false
    Commons.Color.colorsFile.reload()
  }

  // A change of Omarchy theme loads its palette over ours.
  Connections {
    target: Commons.Color
    function onBackgroundChanged() { if (root.painted) Qt.callLater(root.paint) }
    function onForegroundChanged() { if (root.painted) Qt.callLater(root.paint) }
    function onAccentChanged() { if (root.painted) Qt.callLater(root.paint) }
  }

  Component.onCompleted: paint()
  Component.onDestruction: if (painted) unpaint()

  function askUninstall() {
    confirm.selectedIndex = 0
    question.visible = true
    keepNo.restart()
  }

  function uninstall() {
    question.visible = false
    // Detached: removing the plugin unloads this very file.
    Quickshell.execDetached(["bash", "-c",
      'omarchy-plugin-remove "$1" --yes && rm -rf "${XDG_STATE_HOME:-$HOME/.local/state}/ascii-sky"',
      "ascii-sky", "luciomerlo.ascii-sky"])
  }

  Commons.Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  Process {
    id: sky
    // The system Python, for its GObject bindings. -B: a __pycache__ here would reload the plugin.
    command: ["/usr/bin/python3", "-B", root.program, "--plugin"]
    // The program quits when this closes, so it never outlives the shell.
    stdinEnabled: true
    running: true
    stdout: SplitParser {
      onRead: function(line) { if (line === "uninstall") root.askUninstall() }
    }
    onStarted: {
      root.startedAt = Date.now()
      root.sendMenu()
    }
    onExited: function(exitCode) {
      if (exitCode === root.missingLibraries) {
        Quickshell.execDetached(["omarchy-notification-send", "ASCII Sky", strings.t("missing")])
        return
      }
      if (Date.now() - root.startedAt > root.longestRetry) root.retryDelay = root.shortestRetry
      retry.interval = root.retryDelay
      root.retryDelay = Math.min(root.retryDelay * 2, root.longestRetry)
      retry.start()
    }
  }

  PanelWindow {
    id: question
    visible: false
    color: "transparent"
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "ascii-sky-uninstall"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    ConfirmDialog {
      id: confirm
      anchors.fill: parent
      focus: true
      opened: question.visible
      message: strings.t("uninstallConfirm")
      cancelText: strings.t("no")
      confirmText: strings.t("yes")
      background: Commons.Color.popups.background
      foreground: Commons.Color.popups.text
      selectedText: Commons.Color.popups.border
      Keys.onPressed: function(event) {
        if (event.key === Qt.Key_Up || event.key === Qt.Key_Down) {
          confirm.selectedIndex = 1 - confirm.selectedIndex
          event.accepted = true
        } else {
          event.accepted = confirm.handleKey(event)
        }
      }
      onCanceled: question.visible = false
      onConfirmed: root.uninstall()
    }
  }

  // Opening under a resting pointer counts as hovering a button. No stays the choice anyway.
  Timer {
    id: keepNo
    interval: 200
    onTriggered: confirm.selectedIndex = 0
  }

  Timer {
    id: retry
    onTriggered: sky.running = true
  }
}
