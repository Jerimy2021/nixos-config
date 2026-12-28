import QtQuick
import qs.services
import qs.modules.notifications

PillButton {
    property bool active: false

    implicitHeight: 36
    bg: active ? Theme.activeAccent : Theme.surfaceHover
    fg: active ? Theme.surfaceElevated : Theme.textPrimary
}
