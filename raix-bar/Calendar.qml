
import QtQuick
import QtQuick.Layouts
import Quickshell

PopupWindow {
    id: calendar

    required property var bar

    property var displayedMonth: new Date()
    property var selectedDate: new Date()

    implicitWidth: 310
    implicitHeight: 365

    visible: false
    color: "transparent"
    grabFocus: true

    anchor.window: bar
    anchor.rect.x: bar.width / 2 - implicitWidth / 2
    anchor.rect.y: bar.height

    readonly property int firstDay:
        new Date(
            displayedMonth.getFullYear(),
            displayedMonth.getMonth(),
            1
        ).getDay()

    readonly property int daysInMonth:
        new Date(
            displayedMonth.getFullYear(),
            displayedMonth.getMonth() + 1,
            0
        ).getDate()

    Rectangle {
        anchors.fill: parent
        radius: 22
        color: "#ed141923"
        border.width: 1
        border.color: "#25FFFFFF"

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 18
            spacing: 14

            // MONTH HEADER

            RowLayout {
                Layout.fillWidth: true

                ColumnLayout {
                    spacing: 2

                    Text {
                        text: Qt.formatDate(
                            calendar.displayedMonth,
                            "MMMM"
                        )
                        color: "white"
                        font.pixelSize: 21
                        font.bold: true
                        font.family: "JetBrainsMono Nerd Font"
                    }

                    Text {
                        text: Qt.formatDate(
                            calendar.displayedMonth,
                            "yyyy"
                        )
                        color: "#999EAB"
                        font.pixelSize: 13
                    }
                }

                Item {
                    Layout.fillWidth: true
                }

                Rectangle {
                    width: 32
                    height: 32
                    radius: 10
                    color: "#252D3A"

                    Text {
                        anchors.centerIn: parent
                        text: "‹"
                        color: "white"
                        font.pixelSize: 23
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor

                        onClicked: {
                            calendar.displayedMonth = new Date(
                                calendar.displayedMonth.getFullYear(),
                                calendar.displayedMonth.getMonth() - 1,
                                1
                            )
                        }
                    }
                }

                Rectangle {
                    width: 32
                    height: 32
                    radius: 10
                    color: "#252D3A"

                    Text {
                        anchors.centerIn: parent
                        text: "›"
                        color: "white"
                        font.pixelSize: 23
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor

                        onClicked: {
                            calendar.displayedMonth = new Date(
                                calendar.displayedMonth.getFullYear(),
                                calendar.displayedMonth.getMonth() + 1,
                                1
                            )
                        }
                    }
                }
            }

            // WEEKDAYS

            GridLayout {
                Layout.fillWidth: true
                columns: 7
                columnSpacing: 0

                Repeater {
                    model: [
                        "Sun", "Mon", "Tue", "Wed",
                        "Thu", "Fri", "Sat"
                    ]

                    delegate: Text {
                        required property string modelData

                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter

                        text: modelData
                        color: "#929BAA"
                        font.pixelSize: 11
                        font.bold: true
                    }
                }
            }

            // CALENDAR DAYS

            GridLayout {
                Layout.fillWidth: true
                columns: 7
                rowSpacing: 5
                columnSpacing: 0

                Repeater {
                    model: 42

                    delegate: Item {
                        id: dayCell

                        required property int index

                        Layout.fillWidth: true
                        Layout.preferredHeight: 34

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
                            dateValue.getFullYear() === new Date().getFullYear() &&
                            dateValue.getMonth() === new Date().getMonth() &&
                            dateValue.getDate() === new Date().getDate()

                        readonly property bool selected:
                            validDay &&
                            dateValue.getFullYear() === calendar.selectedDate.getFullYear() &&
                            dateValue.getMonth() === calendar.selectedDate.getMonth() &&
                            dateValue.getDate() === calendar.selectedDate.getDate()

                        Rectangle {
                            anchors.centerIn: parent
                            width: 32
                            height: 32
                            radius: 11
                            visible: dayCell.validDay

                            color: dayCell.selected
                                ? "#A78BFA"
                                : dayCell.today
                                    ? "#394052"
                                    : dayMouse.containsMouse
                                        ? "#30394A"
                                        : "transparent"

                            Text {
                                anchors.centerIn: parent

                                text: dayCell.validDay
                                    ? dayCell.day
                                    : ""

                                color: dayCell.selected
                                    ? "#141923"
                                    : "#FFFFFF"

                                font.pixelSize: 12
                                font.bold:
                                    dayCell.today || dayCell.selected
                            }
                        }

                        MouseArea {
                            id: dayMouse

                            anchors.fill: parent
                            hoverEnabled: true
                            enabled: dayCell.validDay
                            cursorShape: Qt.PointingHandCursor

                            onClicked: {
                                calendar.selectedDate =
                                    dayCell.dateValue
                            }
                        }
                    }
                }
            }

            Item {
                Layout.fillHeight: true
            }

            // FOOTER

            Rectangle {
                Layout.fillWidth: true
                height: 42
                radius: 12
                color: "#202938"

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12

                    Text {
                        text: "󰃭"
                        color: "#A78BFA"
                        font.pixelSize: 17
                    }

                    Text {
                        Layout.fillWidth: true

                        text: Qt.formatDate(
                            calendar.selectedDate,
                            "ddd, dd MMM yyyy"
                        )

                        color: "#D8DCE5"
                        font.pixelSize: 11
                    }

                    Text {
                        text: "Today"
                        color: "#A78BFA"
                        font.pixelSize: 11

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor

                            onClicked: {
                                calendar.displayedMonth = new Date()
                                calendar.selectedDate = new Date()
                            }
                        }
                    }
                }
            }
        }
    }
}
