import QtQuick
import QtQuick.Particles

Item {
    id: k
    required property string clima
    required property var escena
    required property string estado
    property bool ahorro: false
    property real u: 1
    readonly property bool lluvia: clima === "lluvia"
    readonly property bool nieve: clima === "nieve"
    readonly property bool estrellas: clima === "estrellas"
    readonly property real ritmo: estado === "verificando" ? 1.9 : 1
    property bool listo: false
    Component.onCompleted: Qt.callLater(() => listo = true)
    readonly property real densidad: Math.max(0.6, u * u)

    opacity: estado === "entrada" || (ahorro && lluvia) ? 0 : 1
    visible: opacity > 0
    Behavior on opacity { NumberAnimation { duration: 420; easing.type: Easing.OutCubic } }

    ParticleSystem {
        id: sis
        running: k.visible && k.listo
        paused: k.ahorro && congela.hecho
    }
    Timer {
        id: congela
        property bool hecho: false
        interval: 400
        running: k.ahorro
        onTriggered: hecho = true
        onRunningChanged: if (!k.ahorro) hecho = false
    }
    Connections { target: k; function onClimaChanged() { congela.hecho = false; sis.reset(); if (k.ahorro) congela.restart() } }

    ImageParticle { system: sis; groups: ["gota"]; source: "../recursos/gota.png"; color: k.escena.gota; alpha: 0.5; alphaVariation: 0.3; rotation: 6; entryEffect: ImageParticle.None }
    Emitter {
        system: sis; group: "gota"; enabled: k.lluvia
        x: 0; y: -80 * k.u; width: k.width * 1.12; height: 40 * k.u
        emitRate: 210 * k.densidad * k.ritmo
        startTime: 1200
        lifeSpan: 620; lifeSpanVariation: 240
        velocity: PointDirection { x: -165 * k.u; xVariation: 35 * k.u; y: 1500 * k.u; yVariation: 520 * k.u }
        size: 40 * k.u; sizeVariation: 20 * k.u
    }
    ImageParticle { system: sis; groups: ["onda"]; source: "../recursos/onda.png"; color: "#ffffff"; alpha: 0.75; alphaVariation: 0.2; entryEffect: ImageParticle.Fade }
    Emitter {
        system: sis; group: "onda"; enabled: k.lluvia && k.escena.agua > 0
        x: 0; y: k.height * k.escena.agua; width: k.width; height: k.height - y
        emitRate: 60 * k.densidad * k.ritmo
        startTime: 700
        lifeSpan: 700; lifeSpanVariation: 160
        size: 12 * k.u; endSize: 84 * k.u; sizeVariation: 10 * k.u
    }

    ImageParticle { system: sis; groups: ["copo"]; source: "../recursos/copo.png"; color: k.escena.copo; alpha: k.escena.claro && k.escena.tam < 1 ? 0.62 : 0.88; alphaVariation: 0.3; entryEffect: ImageParticle.Fade }
    Emitter {
        system: sis; group: "copo"; enabled: k.nieve
        x: -k.width * 0.04; y: -k.height * 0.12; width: k.width * 1.12; height: k.height * 0.9
        emitRate: 13 * k.densidad * k.ritmo
        startTime: 14000
        lifeSpan: 13000; lifeSpanVariation: 4000
        velocity: PointDirection { x: -14 * k.u; xVariation: 12 * k.u; y: 74 * k.u; yVariation: 46 * k.u }
        size: 15 * k.u * k.escena.tam; sizeVariation: 11 * k.u * k.escena.tam
    }
    Wander { system: sis; groups: ["copo"]; anchors.fill: parent; xVariance: 46 * k.u; pace: 30 * k.u; affectedParameter: Wander.Velocity; enabled: k.nieve && !k.ahorro }

    ImageParticle { system: sis; groups: ["astro"]; source: "../recursos/copo.png"; color: "#f1e6ff"; alpha: 0.8; alphaVariation: 0.4; entryEffect: ImageParticle.Fade }
    ImageParticle { system: sis; groups: ["brillo"]; source: "../recursos/destello.png"; color: "#f1e6ff"; alpha: 0.95; entryEffect: ImageParticle.Fade }
    Emitter {
        system: sis; group: "astro"; enabled: k.estrellas
        width: k.width; height: k.height * 0.62
        emitRate: 46 * k.densidad * k.ritmo; startTime: 6000
        lifeSpan: 5200; lifeSpanVariation: 2600
        size: 4.5 * Math.max(0.8, k.u); sizeVariation: 3
    }
    Emitter {
        system: sis; group: "brillo"; enabled: k.estrellas
        width: k.width; height: k.height * 0.5
        emitRate: 6 * k.densidad * k.ritmo; startTime: 6000
        lifeSpan: 4600; lifeSpanVariation: 1800
        size: 26 * k.u; sizeVariation: 12 * k.u
    }
    Rectangle {
        id: fugaz
        visible: k.estrellas && !k.ahorro
        opacity: 0
        width: 200 * k.u; height: 2.5; radius: 1
        rotation: -18
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: "#ffffff" }
            GradientStop { position: 1; color: "transparent" }
        }
        SequentialAnimation {
            running: fugaz.visible && k.visible
            loops: Animation.Infinite
            PauseAnimation { duration: 6200 }
            ParallelAnimation {
                NumberAnimation { target: fugaz; property: "x"; from: k.width * 0.84; to: k.width * 0.52; duration: 840 }
                NumberAnimation { target: fugaz; property: "y"; from: k.height * 0.08; to: k.height * 0.26; duration: 840 }
                SequentialAnimation {
                    NumberAnimation { target: fugaz; property: "opacity"; to: 1; duration: 240 }
                    NumberAnimation { target: fugaz; property: "opacity"; to: 0; duration: 600 }
                }
            }
        }
    }

    ImageParticle { system: sis; groups: ["rojo"]; source: k.lluvia ? "../recursos/gota.png" : "../recursos/copo.png"; color: "#ff6b8b"; alpha: 0.85; rotation: k.lluvia ? 24 : 0; entryEffect: ImageParticle.Fade }
    Emitter {
        id: rafaga
        system: sis; group: "rojo"; enabled: false
        width: k.width * 1.3; height: k.height * 0.7
        lifeSpan: 700; lifeSpanVariation: 200
        velocity: PointDirection { x: -560 * k.u; xVariation: 160 * k.u; y: k.lluvia ? 1200 * k.u : 120 * k.u; yVariation: 90 * k.u }
        size: (k.lluvia ? 46 : 12) * k.u; sizeVariation: 6 * k.u
    }
    onEstadoChanged: if (estado === "error" && !ahorro) rafaga.burst(90)
}
