pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property string openPanel: ""

    readonly property bool notifCenterOpen: openPanel === "notifCenter"
    readonly property bool powerMenuOpen: openPanel === "powerMenu"
    readonly property bool launcherOpen: openPanel === "launcher"
    readonly property bool agendaOpen: openPanel === "agenda"
    readonly property bool hdmiMenuOpen: openPanel === "hdmiMenu"
    readonly property bool networkMenuOpen: openPanel === "networkMenu"
    readonly property bool bluetoothMenuOpen: openPanel === "bluetoothMenu"
    readonly property bool batteryMenuOpen: openPanel === "batteryMenu"
    readonly property bool discordMenuOpen: openPanel === "discordMenu"
    readonly property bool googleChatMenuOpen: openPanel === "googleChatMenu"
    readonly property bool mediaMenuOpen: openPanel === "mediaMenu"
    readonly property bool cloudMenuOpen: openPanel === "cloudMenu"
    readonly property bool audioMenuOpen: openPanel === "audioMenu"

    function openOnly(name) {
        root.openPanel = name;
    }

    function toggle(name) {
        root.openPanel = (root.openPanel === name) ? "" : name;
    }

    function toggleNotifCenter() { toggle("notifCenter"); }
    function togglePowerMenu() { toggle("powerMenu"); }
    function toggleAgenda() { toggle("agenda"); }
    function toggleLauncher(mode) {
        if (root.launcherOpen && Launcher.mode === mode) {
            root.closeAll();
            return;
        }
        Launcher.open(mode);
        openOnly("launcher");
    }
    function toggleHdmiMenu() { toggle("hdmiMenu"); }
    function toggleNetworkMenu() { toggle("networkMenu"); }
    function toggleBluetoothMenu() { toggle("bluetoothMenu"); }
    function toggleBatteryMenu() { toggle("batteryMenu"); }
    function toggleDiscordMenu() { toggle("discordMenu"); }
    function toggleGoogleChatMenu() { toggle("googleChatMenu"); }
    function toggleMediaMenu() { toggle("mediaMenu"); }
    function toggleCloudMenu() { toggle("cloudMenu"); }
    function toggleAudioMenu() { toggle("audioMenu"); }

    function closeAll() {
        root.openPanel = "";
    }

    IpcHandler {
        target: "uiState"

        function toggleNotifCenter(): void { root.toggleNotifCenter(); }
        function togglePowerMenu(): void { root.togglePowerMenu(); }
        function toggleLauncher(mode: string): void { root.toggleLauncher(mode); }
        function toggleAgenda(): void { root.toggleAgenda(); }
        function toggleNightLight(): void {
            NightLight.toggle();
            Osd.notice("\u{e51c}", NightLight.active ? "Luz nocturna activada" : "Luz nocturna apagada", NightLight.active);
        }
        function toggleCaffeine(): void {
            Caffeine.toggle();
            Osd.notice("\u{efef}", Caffeine.active ? "La pantalla no se apagará" : "Suspensión normal", Caffeine.active);
        }
        function toggleDnd(): void {
            NotifServer.toggleDnd();
            Osd.notice(NotifServer.dndEnabled ? "\u{e7f6}" : "\u{e7f5}", NotifServer.dndEnabled ? "No molestar activado" : "Avisos activados", NotifServer.dndEnabled);
        }
        function randomWallpaper(): void { Launcher.randomWallpaper(); }
        function toggleHdmiMenu(): void { root.toggleHdmiMenu(); }
        function toggleNetworkMenu(): void { root.toggleNetworkMenu(); }
        function toggleBluetoothMenu(): void { root.toggleBluetoothMenu(); }
        function toggleBatteryMenu(): void { root.toggleBatteryMenu(); }
        function toggleDiscordMenu(): void { root.toggleDiscordMenu(); }
        function toggleGoogleChatMenu(): void { root.toggleGoogleChatMenu(); }
        function toggleMediaMenu(): void { root.toggleMediaMenu(); }
        function toggleCloudMenu(): void { root.toggleCloudMenu(); }
        function toggleAudioMenu(): void { root.toggleAudioMenu(); }
        function closeAll(): void { root.closeAll(); }
    }
}
