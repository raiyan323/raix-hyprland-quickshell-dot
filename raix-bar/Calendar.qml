import QtQuick
import QtQuick.Layouts
import Quickshell

PopupWindow {
    id: calendar

    required property var bar

    // ================= THEME =================

    readonly property color background: "#f0141923"
    readonly property color surface: "#202938"
    readonly property color hoverColor: "#30394a"
    readonly property color accent: "#b59aff"
    readonly property color textColor: "#f0f1fa"
    readonly property color mutedColor: "#999eab"
    readonly property color borderColor: "#394254"

    readonly property string uiFont: "Inter"
    readonly property string iconFont: "JetBrainsMono Nerd Font"

    // ================= DATE =================

    property var displayedMonth: new Date()
    property var selectedDate: new Date()

    property var todayDate: new Date()

    implicitWidth: 340
    implicitHeight: 410

    visible: false
    color: "transparent"
    grabFocus: true

    anchor.window: bar
    anchor.rect.x: bar.width / 2 - implicitWidth / 2
    anchor.rect.y: bar.height

    readonly property int firstDay: new Date(
        displayedMonth.getFullYear(),
        displayedMonth.getMonth(),
        1
    ).getDay()

    readonly property int daysInMonth: new Date(
        displayedMonth.getFullYear(),
        displayedMonth.getMonth() + 1,
        0
    ).getDate()

    // ================= FUNCTIONS =================

    function changeMonth(amount) {
        displayedMonth = new Date(
            displayedMonth.getFullYear(),
            displayedMonth.getMonth() + amount,
            1
        )
    }

    function goToday() {
        let now = new Date()

        todayDate = now
        displayedMonth = now
        selectedDate = now
    }

    function sameDate(a, b) {
        return a.getFullYear() === b.getFullYear()
            && a.getMonth() === b.getMonth()
            && a.getDate() === b.getDate()
    }

    onVisibleChanged: {
        if (visible)
            goToday()
    }

    // ================= MAIN PANEL =================

    Rectangle {
        anchors.fill: parent

        radius: 22
        color: calendar.background

        border.width: 1
        border.color: calendar.borderColor

        clip: true

        // ================= TOP HIGHLIGHT =================

        Rectangle {
            anchors.top: parent.top
            anchors.horizontalCenter: parent.horizontalCenter

            width: parent.width - 40
            height: 1

            color: "#607c8aaf"
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 18

            spacing: 12

            // ================= MONTH HEADER =================

            RowLayout {
                Layout.fillWidth: true
                Layout.preferredHeight: 48

                spacing: 8

                Rectangle {
                    Layout.preferredWidth: 4
                    Layout.preferredHeight: 34

                    radius: 2
                    color: calendar.accent
                }

                ColumnLayout {
                    spacing: 0

                    Text {
                        text: Qt.formatDate(
                            calendar.displayedMonth,
                            "MMMM"
                        )

                        color: calendar.textColor

                        font.family: calendar.uiFont
                        font.pixelSize: 22
                        font.weight: Font.DemiBold
                    }

                    Text {
                        text: Qt.formatDate(
                            calendar.displayedMonth,
                            "yyyy"
                        )

                        color: calendar.mutedColor

                        font.family: calendar.uiFont
                        font.pixelSize: 13
                    }
                }

                Item {
                    Layout.fillWidth: true
                }

                // ================= PREVIOUS MONTH =================

                Rectangle {
                    id: previousButton

                    Layout.preferredWidth: 34
                    Layout.preferredHeight: 34

                    radius: 11

                    color: previousMouse.containsMouse
                        ? calendar.hoverColor
                        : calendar.surface

                    Text {
                        anchors.centerIn: parent

                        text: "‹"
                        color: calendar.textColor
                        font.pixelSize: 25
                    }

                    MouseArea {
                        id: previousMouse

                        anchors.fill: parent

                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor

                        onClicked: calendar.changeMonth(-1)
                    }
                }

                // ================= NEXT MONTH =================

                Rectangle {
                    id: nextButton

                    Layout.preferredWidth: 34
                    Layout.preferredHeight: 34

                    radius: 11

                    color: nextMouse.containsMouse
                        ? calendar.hoverColor
                        : calendar.surface

                    Text {
                        anchors.centerIn: parent

                        text: "›"
                        color: calendar.textColor
                        font.pixelSize: 25
                    }

                    MouseArea {
                        id: nextMouse

                        anchors.fill: parent

                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor

                        onClicked: calendar.changeMonth(1)
                    }
                }
            }

            // ================= SEPARATOR =================

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 1

                color: calendar.borderColor
            }

            // ================= WEEKDAYS =================

            GridLayout {
                Layout.fillWidth: true

                columns: 7
                columnSpacing: 0
                rowSpacing: 0

                Repeater {
                    model: [
                        "Sun", "Mon", "Tue",
                        "Wed", "Thu", "Fri", "Sat"
                    ]

                    delegate: Text {
                        required property string modelData

                        Layout.fillWidth: true
                        Layout.preferredHeight: 24

                        text: modelData

                        color: calendar.mutedColor

                        font.family: calendar.uiFont
                        font.pixelSize: 11
                        font.weight: Font.Medium

                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }

            // ================= DAYS GRID =================

            GridLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true

                columns: 7

                columnSpacing: 0
                rowSpacing: 3

                Repeater {
                    model: 42

                    delegate: Item {
                        id: dayCell

                        required property int index

                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        readonly property int day:
                            index - calendar.firstDay + 1

                        readonly property bool validDay:
                            day >= 1 &&
                            day <= calendar.daysInMonth

                        readonly property var dateValue:
                            new Date(
                                calendar.displayedMonth.getFullYear(),
                                calendar.displayedMonth.getMonth(),
                                day
                            )

                        readonly property bool today:
                            validDay &&
                            calendar.sameDate(
                                dateValue,
                                calendar.todayDate
                            )

                        readonly property bool selected:
                            validDay &&
                            calendar.sameDate(
                                dateValue,
                                calendar.selectedDate
                            )

                        Rectangle {
                            anchors.centerIn: parent

                            width: 34
                            height: 34

                            radius: 12
                            visible: dayCell.validDay

                            color: dayCell.selected
                                ? calendar.accent
                                : dayMouse.containsMouse
                                    ? calendar.hoverColor
                                    : dayCell.today
                                        ? calendar.surface
                                        : "transparent"

                            border.width:
                                dayCell.today && !dayCell.selected
                                    ? 1 : 0

                            border.color: calendar.accent

                            Behavior on color {
                                ColorAnimation {
                                    duration: 120
                                }
                            }

                            Text {
                                anchors.centerIn: parent

                                text: dayCell.validDay
                                    ? dayCell.day
                                    : ""

                                color: dayCell.selected
                                    ? "#141923"
                                    : calendar.textColor

                                font.family: calendar.uiFont
                                font.pixelSize: 13

                                font.weight: dayCell.today
                                    || dayCell.selected
                                    ? Font.DemiBold
                                    : Font.Normal
                            }
                        }

                        MouseArea {
                            id: dayMouse

                            anchors.fill: parent

                            enabled: dayCell.validDay
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor

                            onClicked: {
                                calendar.selectedDate =
                                    dayCell.dateValue
                            }
                        }
                    }
                }
            }

            // ================= FOOTER =================

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 44

                radius: 13
                color: calendar.surface

                RowLayout {
                    anchors.fill: parent

                    anchors.leftMargin: 12
                    anchors.rightMargin: 8

                    spacing: 10

                    Text {
                        text: "󰃭"

                        color: calendar.accent

                        font.family: calendar.iconFont
                        font.pixelSize: 19
                    }

                    Text {
                        Layout.fillWidth: true

                        text: Qt.formatDate(
                            calendar.selectedDate,
                            "ddd, dd MMM yyyy"
                        )

                        color: calendar.textColor

                        font.family: calendar.uiFont
                        font.pixelSize: 12

                        elide: Text.ElideRight
                    }

                    Rectangle {
                        Layout.preferredWidth: 55
                        Layout.preferredHeight: 28

                        radius: 9

                        color: todayMouse.containsMouse
                            ? calendar.accent
                            : calendar.hoverColor

                        Text {
                            anchors.centerIn: parent

                            text: "Today"

                            color: todayMouse.containsMouse
                                ? "#141923"
                                : calendar.accent

                            font.family: calendar.uiFont
                            font.pixelSize: 11
                            font.weight: Font.Medium
                        }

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