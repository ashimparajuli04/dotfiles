import QtQuick
import QtQuick.Layouts
import "GtasksUtil.js" as GtasksUtil
import "CalUtil.js" as CalUtil

// Content of the clock pill's Tasks tab: a quick-add field followed by the
// open tasks grouped into due-date buckets (Overdue / Today / Tomorrow /
// Upcoming / No date). Checking a task emits taskToggled; the owning
// CalendarPanel runs `gtasks complete` and reloads. Styling mirrors
// CalendarAgenda / EventRow so the two tabs feel like one popup.
ColumnLayout {
    id: root

    property var sections: []
    property bool loading: false
    property string errorText: ""

    property string fontFamily: "JetBrainsMono Nerd Font"
    property color textPrimary: "#FFFFFF"
    property color textSecondary: "#98989F"
    property color todayColor: "#FF453A"
    property color taskColor: "#0A84FF"
    property color pillBg: "#2C2C2E"
    property color pillHover: "#3A3A3C"

    signal taskToggled(string listId, string taskId)
    signal taskAdded(string title)

    spacing: 12

    // Which secondary line to show under a task title (notes first, then the
    // list name — suppressed for the default list so it isn't pure noise).
    function subLabel(t) {
        if (t.notes !== "")
            return t.notes
        if (t.list !== "" && t.list !== "My Tasks")
            return t.list
        return ""
    }

    function submitAdd() {
        var t = ("" + addInput.text).replace(/^\s+|\s+$/g, "")
        if (t === "")
            return
        root.taskAdded(t)
        addInput.text = ""
    }

    // ---------------- quick add ----------------
    Rectangle {
        id: addBox
        Layout.fillWidth: true
        implicitHeight: 34
        radius: 10
        color: addInput.activeFocus ? root.pillHover : root.pillBg

        MouseArea {
            anchors.fill: parent
            onClicked: addInput.forceActiveFocus()
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            spacing: 8

            Text {
                text: "\uF067"
                color: root.textSecondary
                font.family: root.fontFamily
                font.pixelSize: 12
            }

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                implicitHeight: addInput.implicitHeight

                TextInput {
                    id: addInput
                    anchors.fill: parent
                    color: root.textPrimary
                    font.family: root.fontFamily
                    font.pixelSize: 12
                    selectByMouse: true
                    clip: true
                    verticalAlignment: TextInput.AlignVCenter

                    Keys.onReturnPressed: root.submitAdd()
                    Keys.onEnterPressed: root.submitAdd()
                }

                Text {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    visible: addInput.text.length === 0 && !addInput.activeFocus
                    text: "Add a task\u2026"
                    color: root.textSecondary
                    font.family: root.fontFamily
                    font.pixelSize: 12
                }
            }
        }
    }

    // ---------------- status ----------------
    Text {
        Layout.fillWidth: true
        Layout.topMargin: 6
        visible: root.loading && root.sections.length === 0
        text: "Loading tasks\u2026"
        color: root.textSecondary
        font.family: root.fontFamily
        font.pixelSize: 12
        horizontalAlignment: Text.AlignHCenter
    }

    Text {
        Layout.fillWidth: true
        visible: root.errorText !== ""
        text: root.errorText
        color: root.todayColor
        font.family: root.fontFamily
        font.pixelSize: 10
        wrapMode: Text.WordWrap
    }

    Text {
        Layout.fillWidth: true
        Layout.topMargin: 6
        visible: !root.loading && root.errorText === "" && root.sections.length === 0
        text: "No open tasks"
        color: root.textSecondary
        font.family: root.fontFamily
        font.pixelSize: 12
        horizontalAlignment: Text.AlignHCenter
    }

    // ---------------- sections ----------------
    Repeater {
        model: root.sections

        delegate: ColumnLayout {
            required property var modelData

            Layout.fillWidth: true
            spacing: 8

            Text {
                Layout.fillWidth: true
                Layout.topMargin: 2
                text: modelData.label
                color: modelData.accent
                font.family: root.fontFamily
                font.pixelSize: 12
                font.bold: true
                font.letterSpacing: 1.5
            }

            Repeater {
                model: modelData.items

                delegate: Rectangle {
                    id: trow
                    required property var modelData

                    Layout.fillWidth: true
                    implicitHeight: trowRow.implicitHeight + 16
                    radius: 10
                    color: CalUtil.tint(root.taskColor, 0.14)

                    RowLayout {
                        id: trowRow
                        anchors.fill: parent
                        anchors.margins: 8
                        spacing: 10

                        // Checkbox -> complete
                        Rectangle {
                            id: box
                            Layout.alignment: Qt.AlignVCenter
                            Layout.preferredWidth: 18
                            Layout.preferredHeight: 18
                            radius: 5
                            color: "transparent"
                            border.width: 1
                            border.color: boxHover.hovered
                                ? root.taskColor
                                : CalUtil.lighten(root.taskColor, 1.1)

                            HoverHandler {
                                id: boxHover
                                cursorShape: Qt.PointingHandCursor
                            }

                            MouseArea {
                                anchors.fill: parent
                                onClicked: root.taskToggled(trow.modelData.listId, trow.modelData.id)
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1

                            Text {
                                Layout.fillWidth: true
                                text: trow.modelData.title
                                color: root.textPrimary
                                font.family: root.fontFamily
                                font.pixelSize: 13
                                elide: Text.ElideRight
                            }

                            Text {
                                Layout.fillWidth: true
                                visible: text !== ""
                                text: root.subLabel(trow.modelData)
                                color: root.textSecondary
                                font.family: root.fontFamily
                                font.pixelSize: 10
                                elide: Text.ElideRight
                            }
                        }

                        Text {
                            Layout.alignment: Qt.AlignTop
                            visible: trow.modelData.due !== ""
                            text: GtasksUtil.shortDate(trow.modelData.due)
                            color: root.textSecondary
                            font.family: root.fontFamily
                            font.pixelSize: 11
                        }
                    }
                }
            }
        }
    }
}
