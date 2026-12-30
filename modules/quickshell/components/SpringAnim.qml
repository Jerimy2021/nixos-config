import QtQuick
import qs.services

NumberAnimation {
    duration: Theme.durSpring
    easing.type: Easing.BezierSpline
    easing.bezierCurve: Theme.springCurve
}
