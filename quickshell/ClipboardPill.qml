import QtQuick
import Quickshell
import Quickshell.Wayland

// The clipboard pill, a Quickshell overlay just like the brightness / sound /
// bluetooth / wifi / battery / CPU-RAM pills. It replaced the old Waybar-drawn
// `custom/clipboard` pill (which lived in the LEFT cluster) so it can ride the
// same hover-push cascade as the right cluster: the brightness pill expands
// LEFTWARD on hover straight through this slot, so a Waybar-drawn pill could
// never get out of the way of the expanding slider.
//
// It sits in the gap between the CPU/RAM (system) pill and the brightness pill,
// standalone and fully rounded (like the CPU/RAM pill), with a 10px gap either
// side:
//   [CPU/RAM] 10px [clipboard] 10px [brightness · sound · bluetooth · wifi ·
//   battery · powermenu]
// Left-click toggles the popover (ClipboardPanel.qml); `qs ipc call clipboard
// toggle` (Mod+Shift+V) does too. It does not expand on hover.
Scope {
    id: root

    readonly property color accent: "#56b6c2"

    // ---------- geometry ----------
    // Icon-only, snug like its neighbours (27px = 13px glyph + 2×7 pad).
    // rightMargin 180 = 170 (the brightness pill's left edge = its 143
    // rightMargin + 27 width) + 10 (the gap to the icon row). The CPU/RAM pill
    // to the left then keeps its own 10px gap (ResourcePill.rightMargin 217).
    readonly property int collapsedWidth: 27
    readonly property int rightMargin: 180
    readonly property int pillHeight: 24

    // Material Design Icons clipboard glyph. Plane-15 codepoints use surrogate
    // pairs (a 5-hex-digit \u escape is invalid in JS and truncates).
    readonly property string glyph: "\udb80\udd4d"

    // Publish our right edge (from the screen's right edge) so ClipboardPanel
    // can anchor its popover under this pill.
    Binding {
        target: PillBus
        property: "clipboardRightInset"
        value: root.rightMargin
    }

    // Holding the pointer here keeps an expanded brightness/battery pill from
    // collapsing and shifting this pill out from under the cursor (see
    // PillBus.hoverAny).
    Binding {
        target: PillBus
        property: "hoverClipboard"
        value: hover.hovered
    }

    PanelWindow {
        screen: BarScreen.screen
        id: win

        // Fullscreen on this output hides the whole bar (see FullscreenWatch).
        visible: !FullscreenWatch.covering

        anchors {
            top: true
            right: true
        }

        margins {
            top: -24
            right: root.rightMargin
        }

        implicitWidth: root.collapsedWidth + PillBus.maxReach
        implicitHeight: root.pillHeight
        color: "transparent"
        exclusiveZone: 0

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "quickshell:clipboard-pill"

        // Only the pill itself takes input; the rest of the surface stays
        // click-through.
        mask: Region {
            x: pill.x
            y: pill.y
            width: pill.width
            height: pill.height
            radius: pill.radius
        }

        Rectangle {
            id: pill
            anchors.top: parent.top
            // Slides left with the icon row while anything to its right
            // expands (PillBus.reach), so it keeps its 10px gaps instead of
            // being overlapped.
            x: win.width - width - PillBus.reach
            height: root.pillHeight
            width: root.collapsedWidth
            // Standalone pill: rounded on every corner (the 10px gaps either
            // side set it apart from the CPU/RAM pill and the icon row).
            radius: 8
            color: "#040404"

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton
                cursorShape: Qt.PointingHandCursor
                // Mirrors the old `qs ipc call clipboard toggle` the Waybar pill
                // ran: drop the pin on close, refresh the history on open.
                onClicked: {
                    if (PillBus.clipboardOpen) {
                        PillBus.clipboardPinned = false
                        PillBus.close("clipboard")
                    } else {
                        PillBus.show("clipboard")
                        ClipboardHistory.refresh()
                    }
                }
            }

            HoverHandler {
                id: hover
            }

            Text {
                anchors.centerIn: parent
                text: root.glyph
                color: root.accent
                font.family: "Material Design Icons"
                font.pixelSize: 13
                font.bold: true
            }
        }
    }
}
