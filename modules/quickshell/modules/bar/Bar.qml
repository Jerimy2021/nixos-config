import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services

Variants {
    model: Quickshell.screens

    PanelWindow {
        id: bar
        required property var modelData
        screen: modelData

        anchors {
            top: true
            left: true
            bottom: true
        }
        implicitWidth: ShellConfig.barWidth
        exclusiveZone: 0
        color: "transparent"
        WlrLayershell.exclusionMode: ExclusionMode.Ignore

        Rectangle {
            anchors.fill: parent
            color: Theme.surface
            Behavior on color { ColorAnimation { duration: Theme.durSlow } }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.topMargin: 14
            anchors.bottomMargin: 12
            spacing: ShellConfig.moduleGap

            Repeater {
                model: ShellConfig.barEntries

                delegate: Loader {
                    id: entryLoader
                    required property string modelData

                    Layout.alignment: Qt.AlignHCenter
                    Layout.fillWidth: true
                    Layout.fillHeight: modelData === "Clock"

                    source: "entries/" + modelData + ".qml"
                }
            }
        }
    }
}
