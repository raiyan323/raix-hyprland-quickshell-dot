import QtQuick
import QtQuick.Layouts
import Quickshell

PopupWindow {
    id: calendar

    required property var bar

    // ===== THEME (bar er moto) =====
    readonly property color background: "#cc1a1a1a"
    readonly property color surface: "#14ffffff"
    readonly property color hoverColor: "#26ffffff"
    readonly property color textColor: "#FFFFFF"
    readonly property color mutedColor: "#CCCCCC"
    readonly property color line: "#40FFFFFF"
    readonly property string uiFont: "JetBrainsMono Nerd Font"

    // ===== DATE =====
    property date displayedMonth: new Date()
    property date selectedDate: new Date()
    property date todayDate: new Date()
    readonly property int firstDay: new Date(displayedMonth.getFullYear(), displayedMonth.getMonth(), 1).getDay()

    implicitWidth: 330
    implicitHeight: 410
    visible: false
    color: "transparent"
    grabFocus: true

    anchor.window: bar
    anchor.rect.x: bar.width / 2 - implicitWidth / 2
    anchor.rect.y: bar.height + 6
    anchor.rect.width: 1
    anchor.rect.height: 1

    function changeMonth(amount) {
        displayedMonth = new Date(displayedMonth.getFullYear(), displayedMonth.getMonth() + amount, 1)
    }
    function goToday() {
        todayDate = new Date()
        displayedMonth = todayDate
        selectedDate = todayDate
    }
    function sameDate(a, b) {
        return a.toDateString() === b.toDateString()
    }

    onVisibleChanged: if (visible) goToday()

    Rectangle {
        anchors.fill: parent
        radius: 24
        color: calendar.background
        border.width: 1
        border.color: "#20ffffff"
        focus: true
        Keys.onEscapePressed: calendar.visible = false
        Keys.onLeftPressed: calendar.changeMonth(-1)
        Keys.onRightPressed: calendar.changeMonth(1)

        WheelHandler {
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            onWheel: event => {
                if (event.angleDelta.y !== 0)
                    calendar.changeMonth(event.angleDelta.y > 0 ? -1 : 1)
            }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 18
            spacing: 12

            // ===== HEADER =====
            RowLayout {
                spacing: 8

                Column {
                    Layout.fillWidth: true
                    spacing: 2
                    Text {
                        text: Qt.formatDate(calendar.displayedMonth, "MMMM")
                        color: calendar.textColor
                        font.family: calendar.uiFont
                        font.pixelSize: 20
                        font.weight: Font.DemiBold
                    }
                    Text {
                        text: Qt.formatDate(calendar.displayedMonth, "yyyy")
                        color: calendar.mutedColor
                        font.family: calendar.uiFont
                        font.pixelSize: 12
                    }
                }

                Repeater {
                    model: [-1, 1]
                    delegate: Rectangle {
                        id: navButton
                        required property int modelData
                        Layout.preferredWidth: 32
                        Layout.preferredHeight: 32
                        radius: 16
                        color: navMouse.containsMouse ? calendar.hoverColor : calendar.surface

                        Text {
                            anchors.centerIn: parent
                            text: navButton.modelData < 0 ? "‹" : "›"
                            color: calendar.textColor
                            font.family: calendar.uiFont
                            font.pixelSize: 20
                        }
                        MouseArea {
                            id: navMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: calendar.changeMonth(navButton.modelData)
                        }
                    }
                }
            }

            Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: calendar.line }

            // ===== WEEKDAYS =====
            Row {
                Layout.fillWidth: true
                Repeater {
                    model: ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"]
                    delegate: Text {
                        required property string modelData
                        width: 42
                        text: modelData
                        color: calendar.mutedColor
                        font.family: calendar.uiFont
                        font.pixelSize: 11
                        horizontalAlignment: Text.AlignHCenter
                    }
                }
            }

            // ===== DAYS =====
            Grid {
                Layout.fillWidth: true
                Layout.fillHeight: true
                columns: 7

                Repeater {
                    model: 42
                    delegate: Item {
                        id: dayCell
                        required property int index
                        width: 42
                        height: 37

                        readonly property date dateValue: new Date(calendar.displayedMonth.getFullYear(),
                            calendar.displayedMonth.getMonth(), index - calendar.firstDay + 1)
                        readonly property bool inMonth: dateValue.getMonth() === calendar.displayedMonth.getMonth()
                        readonly property bool today: calendar.sameDate(dateValue, calendar.todayDate)
                        readonly property bool selected: calendar.sameDate(dateValue, calendar.selectedDate)

                        Rectangle {
                            anchors.centerIn: parent
                            width: 32
                            height: 32
                            radius: 16
                            color: dayCell.today ? calendar.textColor
                                : dayCell.selected ? calendar.hoverColor
                                : dayMouse.containsMouse ? calendar.surface : "transparent"
                            border.width: dayCell.selected && !dayCell.today ? 1 : 0
                            border.color: calendar.line

                            Text {
                                anchors.centerIn: parent
                                text: dayCell.dateValue.getDate()
                                color: dayCell.today ? "#1a1a1a" : calendar.textColor
                                opacity: dayCell.inMonth || dayCell.today ? 1 : 0.35
                                font.family: calendar.uiFont
                                font.pixelSize: 12
                                font.bold: dayCell.today
                            }
                        }
                        MouseArea {
                            id: dayMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                const picked = dayCell.dateValue
                                calendar.selectedDate = picked
                                calendar.displayedMonth = picked
                            }
                        }
                    }
                }
            }

            // ===== FOOTER =====
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 42
                radius: 21
                color: calendar.surface

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 7
                    spacing: 10

                    Text { text: "󰃭"; color: calendar.textColor; font.family: calendar.uiFont; font.pixelSize: 16 }
                    Text {
                        Layout.fillWidth: true
                        text: Qt.formatDate(calendar.selectedDate, "ddd, dd MMM yyyy")
                        color: calendar.textColor
                        font.family: calendar.uiFont
                        font.pixelSize: 11
                        elide: Text.ElideRight
                    }
                    Rectangle {
                        Layout.preferredWidth: 60
                        Layout.preferredHeight: 28
                        radius: 14
                        color: todayMouse.containsMouse ? "#40ffffff" : calendar.hoverColor

                        Text { anchors.centerIn: parent; text: "Today"; color: calendar.textColor; font.family: calendar.uiFont; font.pixelSize: 11 }
                        MouseArea {
                            id: todayMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: calendar.goToday()
                        }
                    }
                }
            }
        }
    }
}