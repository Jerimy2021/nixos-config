pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property string openPanel: ""

    readonly property bool dashboardOpen: openPanel === "dashboard"
    readonly property bool notifCenterOpen: openPanel === "notifCenter"
    readonly property bool powerMenuOpen: openPanel === "powerMenu"
    readonly property bool wallpaperPickerOpen: openPanel === "wallpaperPicker"
    readonly property bool hdmiMenuOpen: openPanel === "hdmiMenu"
    readonly property bool networkMenuOpen: openPanel === "networkMenu"
    readonly property bool bluetoothMenuOpen: openPanel === "bluetoothMenu"
    readonly property bool batteryMenuOpen: openPanel === "batteryMenu"
    readonly property bool discordMenuOpen: openPanel === "discordMenu"
    readonly property bool googleChatMenuOpen: openPanel === "googleChatMenu"
    readonly property bool mediaMenuOpen: openPanel === "mediaMenu"
    readonly property bool cloudMenuOpen: openPanel === "cloudMenu"

    property int dashboardTab: 0
    property bool barHovered: false
    property bool dashboardCardHovered: false

    function openOnly(name) {
        root.openPanel = name;
    }

    function toggle(name) {
        root.openPanel = (root.openPanel === name) ? "" : name;
    }

    function toggleDashboard() { toggle("dashboard"); }

    function openDashboard() { openOnly("dashboard"); }

    function setDashboardTab(index) {
        root.dashboardTab = index;
    }

    function openDashboardTab(index) {
        openOnly("dashboard");
        root.dashboardTab = index;
    }

    function toggleNotifCenter() { toggle("notifCenter"); }
    function togglePowerMenu() { toggle("powerMenu"); }
    function toggleWallpaperPicker() { toggle("wallpaperPicker"); }
    function toggleHdmiMenu() { toggle("hdmiMenu"); }
    function toggleNetworkMenu() { toggle("networkMenu"); }
    function toggleBluetoothMenu() { toggle("bluetoothMenu"); }
    function toggleBatteryMenu() { toggle("batteryMenu"); }
    function toggleDiscordMenu() { toggle("discordMenu"); }
    function toggleGoogleChatMenu() { toggle("googleChatMenu"); }
    function toggleMediaMenu() { toggle("mediaMenu"); }
    function toggleCloudMenu() { toggle("cloudMenu"); }

    function closeAll() {
        root.openPanel = "";
    }

    IpcHandler {
        target: "uiState"

        function toggleDashboard(): void { root.toggleDashboard(); }
        function toggleNotifCenter(): void { root.toggleNotifCenter(); }
        function togglePowerMenu(): void { root.togglePowerMenu(); }
        function toggleWallpaperPicker(): void { root.toggleWallpaperPicker(); }
        function toggleHdmiMenu(): void { root.toggleHdmiMenu(); }
        function toggleNetworkMenu(): void { root.toggleNetworkMenu(); }
        function toggleBluetoothMenu(): void { root.toggleBluetoothMenu(); }
        function toggleBatteryMenu(): void { root.toggleBatteryMenu(); }
        function toggleDiscordMenu(): void { root.toggleDiscordMenu(); }
        function toggleGoogleChatMenu(): void { root.toggleGoogleChatMenu(); }
        function toggleMediaMenu(): void { root.toggleMediaMenu(); }
        function toggleCloudMenu(): void { root.toggleCloudMenu(); }
        function setDashboardTab(index: int): void { root.setDashboardTab(index); }
        function openDashboardTab(index: int): void { root.openDashboardTab(index); }
        function closeAll(): void { root.closeAll(); }
    }
}
