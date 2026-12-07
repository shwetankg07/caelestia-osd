import QtQuick
import QtQuick.Templates
import "../../config"
import "../../components"
import "../../components/effects"
import "../../services"

Slider {
    id: root

    required property string icon
    property real oldValue
    property bool initialized
    // Past 100% (volume boost, when `to` > 1): the fill above the 100% mark becomes a
    // pulsing red-to-amber band, and the handle turns amber and pops as it crosses the mark. Amber is fixed,
    // not a theme role, so the band stands out even when the theme's accent is red.
    readonly property bool boosted: value > 1.005
    readonly property color boostColour: "#ffc24a"
    // Where the handle's centre sits at 1.0, in track coordinates.
    readonly property real markY: (1 - 1 / to) * (availableHeight - handle.height) + handle.height / 2

    orientation: Qt.Vertical

    onBoostedChanged: if (boosted) boostPop.restart()

    background: StyledRect {
        color: Colours.layer(Colours.palette.m3surfaceContainer, 2)
        radius: Tokens.rounding.full

        StyledRect {
            anchors.left: parent.left
            anchors.right: parent.right

            y: root.handle.y
            implicitHeight: parent.height - y

            color: Colours.palette.m3secondary
            radius: parent.radius

            // The boost band: from the top of the fill down to the 100% mark.
            Rectangle {
                id: band

                visible: root.boosted
                anchors.left: parent.left
                anchors.right: parent.right
                implicitHeight: Math.max(0, root.markY - root.handle.y)
                radius: parent.radius
                bottomLeftRadius: 0
                bottomRightRadius: 0
                // Amber (hottest) just below the handle, which hides the band's top, then red at the mark.
                gradient: Gradient {
                    GradientStop { position: 0; color: root.boostColour }
                    GradientStop { position: Math.min(0.99, root.handle.height / Math.max(1, band.height)); color: root.boostColour }
                    GradientStop { position: 1; color: Colours.palette.m3error }
                }

                SequentialAnimation on opacity {
                    running: root.boosted
                    loops: Animation.Infinite
                    alwaysRunToEnd: true // a stopped pulse settles back at full opacity

                    NumberAnimation { to: 0.5; duration: 650; easing.type: Easing.InOutSine }
                    NumberAnimation { to: 1; duration: 650; easing.type: Easing.InOutSine }
                }
            }
        }

        // The 100% mark, only on sliders that go past it.
        StyledRect {
            visible: root.to > 1
            anchors.horizontalCenter: parent.horizontalCenter
            y: root.markY - height / 2
            implicitWidth: parent.width * 0.4
            implicitHeight: 2
            radius: 1
            color: Colours.palette.m3outline
        }
    }

    handle: Item {
        id: handle

        property alias moving: icon.moving

        y: root.visualPosition * (root.availableHeight - height)
        implicitWidth: root.width
        implicitHeight: root.width

        Elevation {
            anchors.fill: parent
            radius: rect.radius
            level: handleInteraction.containsMouse ? 2 : 1
        }

        StyledRect {
            id: rect

            anchors.fill: parent

            // Amber while boosted: the band hides under the handle until ~113%, this shows from 101%.
            color: root.boosted ? root.boostColour : Colours.palette.m3inverseSurface
            radius: Tokens.rounding.full

            SequentialAnimation {
                id: boostPop

                NumberAnimation { target: rect; property: "scale"; to: 1.2; duration: 120; easing.type: Easing.OutCubic }
                NumberAnimation { target: rect; property: "scale"; to: 1; duration: 320; easing.type: Easing.OutBack }
            }

            MouseArea {
                id: handleInteraction

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.NoButton
            }

            MaterialIcon {
                id: icon

                property bool moving

                anchors.centerIn: parent
                anchors.verticalCenterOffset: 1
                text: moving ? Math.round(root.value * 100) : root.icon
                color: Colours.palette.m3inverseOnSurface
                font: moving ? Tokens.font.body.small : Tokens.font.icon.medium

                Behavior on moving {
                    SequentialAnimation {
                        Anim {
                            target: icon
                            property: "scale"
                            to: 0.3
                            duration: Tokens.anim.durations.small / 2
                            easing: Tokens.anim.standardAccel
                        }
                        PropertyAction {}
                        Anim {
                            target: icon
                            property: "scale"
                            to: 1
                            duration: Tokens.anim.durations.normal / 2
                            easing: Tokens.anim.standardDecel
                        }
                    }
                }
            }
        }
    }

    onPressedChanged: handle.moving = pressed

    onValueChanged: {
        if (!initialized) {
            initialized = true;
            return;
        }
        if (Math.abs(value - oldValue) < 0.01)
            return;
        oldValue = value;
        handle.moving = true;
        stateChangeDelay.restart();
    }

    Timer {
        id: stateChangeDelay

        interval: 500
        onTriggered: {
            if (!root.pressed)
                handle.moving = false;
        }
    }

    Behavior on value {
        Anim {
            type: Anim.StandardLarge
        }
    }
}
