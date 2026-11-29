//@ pragma UseQApplication
import QtQml
import Quickshell
import qs.services
import qs.modules.frame
import qs.modules.dashboard
import qs.modules.notifications
import qs.modules.powermenu
import qs.modules.hdmi
import qs.modules.network

// Punto de entrada de QuickShell (Hito 004, reestructurado Hito 006).
// Estructura modular: cada pieza vive en su propio módulo bajo modules/,
// para que agregar widgets nuevos después no implique tocar este archivo
// salvo para una línea de instanciación.
//
// Hito 006 Fase 3: se retira `Bar` (la barra horizontal de arriba, Hito
// 004) de la instanciación — reemplazada por `Frame`/`FrameExclusions`.
// Los archivos de `modules/bar/` (Workspaces.qml, SystemCapsules.qml,
// AppLaunchers.qml, Capsule.qml) NO se borran todavía: su lógica se migra
// a `modules/bar/entries/` recién en la Fase 4 — hasta entonces quedan
// como código muerto de referencia, no instanciado, ver
// NIXOS_ARCHITECTURE_HITO_006.md §2/§13.
ShellRoot {
    // Recarga en caliente al guardar cualquier .qml del árbol — sin esto
    // cada cambio de estilo/lógica requeriría matar y relanzar `qs` a mano.
    settings.watchFiles: true

    FrameExclusions {}
    Frame {}
    Dashboard {}
    WallpaperPickerPopup {}
    NotificationPopups {}
    NotificationCenter {}
    PowerMenu {}
    HdmiMenu {}
    NetworkMenu {}

    // Los singletons pragma Singleton de QML se crean perezosamente en el
    // primer acceso — este QtObject fuerza a WorkspaceSync a existir desde
    // el arranque, para que el hook de wallpaper+acento por workspace
    // quede activo sin depender de que algún widget lo use.
    QtObject {
        Component.onCompleted: WorkspaceSync.syncTo(Hypr.activeId)
    }
}
