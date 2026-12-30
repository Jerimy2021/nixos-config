import QtQuick
import qs.services
import qs.components

Rectangle {
    radius: 20
    color: Theme.surfaceHover

    Row {
        anchors.centerIn: parent
        spacing: 16

        ThinRing {
            label: "Procesador"
            text: SystemStats.cpuTempC > 0 ? Math.round(SystemStats.cpuTempC) + "°" : "—"
            value: SystemStats.cpuTempC / 100
            accent: SystemStats.cpuTempC >= 85 ? Theme.danger : Theme.activeAccent
        }

        ThinRing {
            label: "Gráfica"
            text: SystemStats.gpuAvailable ? Math.round(SystemStats.gpuTempC) + "°" : "—"
            value: SystemStats.gpuAvailable ? SystemStats.gpuTempC / 100 : 0
            accent: SystemStats.gpuTempC >= 85 ? Theme.danger : Theme.lavender
        }

        ThinRing {
            label: "Memoria"
            text: Math.round(SystemStats.memUsedPercent) + "%"
            value: SystemStats.memUsedPercent / 100
            accent: SystemStats.memUsedPercent >= 90 ? Theme.danger : Theme.ok
        }
    }
}
