import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.config
import qs.services as Services
import qs.components

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: win
        required property var modelData
        screen: modelData

        readonly property var monitor: Hyprland.focusedMonitor
        readonly property bool here: monitor ? monitor.name === modelData.name : modelData === Quickshell.screens[0]
        readonly property bool shown: Services.UiState.launcherOpen && here
        readonly property int b: ShellConfig.borderThickness
        readonly property int pr: Math.min(ShellConfig.borderRounding, ShellConfig.popoutRounding)
        readonly property string mode: Services.Launcher.mode
        readonly property int count: Services.Launcher.results.length
        readonly property bool isList: ["wallpaper", "emoji", "calc"].indexOf(mode) === -1

        anchors {
            top: true
            left: true
            right: true
            bottom: true
        }
        color: "transparent"
        visible: shown || hideDelay.running
        exclusiveZone: 0
        WlrLayershell.exclusionMode: ExclusionMode.Ignore
        WlrLayershell.keyboardFocus: shown ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        onShownChanged: {
            if (shown) input.forceActiveFocus();
            else hideDelay.restart();
        }

        Timer {
            id: hideDelay
            interval: Services.Theme.durMed + 30
        }

        MouseArea {
            anchors.fill: parent
            enabled: win.shown
            onClicked: Services.UiState.closeAll()
        }

        Item {
            id: panel
            width: ShellConfig.launcherWidth
            height: content.implicitHeight + 26
            x: ShellConfig.barWidth + (win.width - ShellConfig.barWidth - win.b - width) / 2
            y: win.height - win.b - height
            opacity: win.shown ? 1 : 0
            transform: Translate {
                y: win.shown ? 0 : 18
                Behavior on y { NumberAnimation { duration: Services.Theme.durMed; easing.type: Services.Theme.easeOutCubic } }
            }

            Behavior on opacity { NumberAnimation { duration: Services.Theme.durMed; easing.type: Services.Theme.easeOutCubic } }

            Rectangle {
                anchors.fill: parent
                topLeftRadius: ShellConfig.borderRounding
                topRightRadius: ShellConfig.borderRounding
                color: Services.Theme.surfaceElevated

                MouseArea { anchors.fill: parent }
            }

            ConcaveCorner {
                x: -win.pr
                y: panel.height - win.pr
                size: win.pr
                fillColor: Services.Theme.surfaceElevated
                corner: "tl"
            }

            ConcaveCorner {
                x: panel.width
                y: panel.height - win.pr
                size: win.pr
                fillColor: Services.Theme.surfaceElevated
                corner: "tr"
            }

            Column {
                id: content
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 14

                Item {
                    width: parent.width
                    height: 22

                    Text {
                        x: 6
                        text: Services.Launcher.sectionLabel
                        color: Services.Theme.textMuted
                        font.family: Services.Theme.fontUI
                        font.pixelSize: 11
                    }

                    Text {
                        anchors.right: parent.right
                        anchors.rightMargin: 6
                        visible: win.mode !== "calc"
                        text: {
                            if (win.mode === "emoji" && win.count > 0) return Services.Launcher.results[Services.Launcher.selected].title;
                            return win.count + (win.count === 1 ? " resultado" : " resultados");
                        }
                        color: Services.Theme.textMuted
                        font.family: Services.Theme.fontUI
                        font.pixelSize: 11
                    }
                }

                Item {
                    width: parent.width
                    height: {
                        if (win.mode === "calc") return 82;
                        if (win.count === 0) return 76;
                        if (win.mode === "wallpaper") return 112;
                        if (win.mode === "emoji") return Math.min(4, Math.ceil(win.count / emojis.columns)) * 52;
                        return Math.min(ShellConfig.launcherRows, win.count) * 52 - 2;
                    }
                    clip: true

                    Behavior on height { NumberAnimation { duration: Services.Theme.durFast; easing.type: Services.Theme.easeOutCubic } }

                    LauncherList {
                        anchors.fill: parent
                        visible: win.isList
                        model: win.isList ? Services.Launcher.results : []
                    }

                    LauncherWallpapers {
                        anchors.fill: parent
                        visible: win.mode === "wallpaper"
                        model: visible ? Services.Launcher.results : []
                    }

                    LauncherEmojis {
                        id: emojis
                        anchors.fill: parent
                        visible: win.mode === "emoji"
                        model: win.mode === "emoji" ? Services.Launcher.results : []
                    }

                    LauncherCalc {
                        anchors.fill: parent
                        visible: win.mode === "calc"
                    }

                    Text {
                        anchors.centerIn: parent
                        visible: win.count === 0 && win.mode !== "calc"
                        text: Services.Launcher.arg.length > 0 ? "Sin resultados para “" + Services.Launcher.arg + "”" : "Nada por aquí"
                        textFormat: Text.PlainText
                        color: Services.Theme.textMuted
                        font.family: Services.Theme.fontUI
                        font.pixelSize: 12
                    }
                }

                Item {
                    width: parent.width
                    height: 56

                    Rectangle {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        height: 46
                        radius: height / 2
                        color: Services.Theme.surfaceHover

                        Text {
                            id: modeIcon
                            anchors.left: parent.left
                            anchors.leftMargin: 14
                            anchors.verticalCenter: parent.verticalCenter
                            text: Services.Launcher.modeIcon
                            color: Services.Launcher.accent
                            font.family: Services.Theme.fontIcons
                            font.pixelSize: 20
                        }

                        TextInput {
                            id: input
                            anchors.left: modeIcon.right
                            anchors.leftMargin: 10
                            anchors.right: modeChip.left
                            anchors.rightMargin: 10
                            anchors.verticalCenter: parent.verticalCenter
                            color: Services.Theme.textPrimary
                            selectionColor: Services.Launcher.accent
                            font.family: Services.Theme.fontUI
                            font.pixelSize: 14
                            clip: true
                            focus: true

                            onTextEdited: Services.Launcher.query = text

                            Connections {
                                target: Services.Launcher
                                function onQueryChanged() {
                                    if (input.text !== Services.Launcher.query) input.text = Services.Launcher.query;
                                }
                            }

                            Keys.onPressed: event => {
                                var L = Services.Launcher;
                                var ctrl = event.modifiers & Qt.ControlModifier;
                                var row = win.mode === "emoji" ? emojis.columns : 1;
                                var sideways = win.mode === "emoji" || win.mode === "wallpaper";
                                event.accepted = true;
                                if (event.key === Qt.Key_Escape) Services.UiState.closeAll();
                                else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) L.activate(L.selected);
                                else if (event.key === Qt.Key_Down || (ctrl && event.key === Qt.Key_J)) L.move(row);
                                else if (event.key === Qt.Key_Up || (ctrl && event.key === Qt.Key_K)) L.move(-row);
                                else if (event.key === Qt.Key_Tab) L.move(1);
                                else if (event.key === Qt.Key_Backtab) L.move(-1);
                                else if (sideways && event.key === Qt.Key_Right) L.move(1);
                                else if (sideways && event.key === Qt.Key_Left) L.move(-1);
                                else event.accepted = false;
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                visible: input.text.length === 0
                                text: "Busca apps, o escribe > para comandos y = para calcular"
                                color: Services.Theme.textMuted
                                font: input.font
                            }
                        }

                        Rectangle {
                            id: modeChip
                            anchors.right: parent.right
                            anchors.rightMargin: 8
                            anchors.verticalCenter: parent.verticalCenter
                            width: chipText.implicitWidth + 20
                            height: 26
                            radius: height / 2
                            color: Services.Theme.withAlpha(Services.Launcher.accent, 0.18)

                            Text {
                                id: chipText
                                anchors.centerIn: parent
                                text: win.mode === "calc" ? "=" : win.mode
                                color: Services.Launcher.accent
                                font.family: Services.Theme.fontUI
                                font.pixelSize: 11
                            }
                        }
                    }
                }

                Row {
                    x: 4
                    height: 34
                    spacing: 6

                    Repeater {
                        model: Services.Launcher.commands.map(c => c.key).concat(["calc"])

                        delegate: Rectangle {
                            id: chip
                            required property string modelData
                            readonly property bool current: win.mode === modelData

                            anchors.bottom: parent.bottom
                            width: label.implicitWidth + 18
                            height: 26
                            radius: height / 2
                            color: area.containsMouse || current ? Services.Theme.surfaceHover : "transparent"

                            Text {
                                id: label
                                anchors.centerIn: parent
                                text: chip.modelData === "calc" ? "=" : ">" + chip.modelData
                                color: chip.current ? Services.Launcher.accent : Services.Theme.textMuted
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 11
                            }

                            MouseArea {
                                id: area
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    Services.Launcher.open(chip.current ? "apps" : chip.modelData);
                                    input.forceActiveFocus();
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
