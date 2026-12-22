import QtQuick

Item {
    id: root

    property int pixelSize: 12
    property color pixelColor: "#d8c7ff"
    property color shadowColor: "#49366b"
    property color lineColor: "#ad91df"

    property int lineWidth: 110
    property bool showSeconds: false

    property date currentTime: new Date()

    function pad(n) {
        return n < 10 ? "0" + n : "" + n
    }

    readonly property string clockText:
        pad(currentTime.getHours()) + ":" +
        pad(currentTime.getMinutes()) +
        (showSeconds ? ":" + pad(currentTime.getSeconds()) : "")

    readonly property var digits: ({
        "0": ["01110","11011","11011","11011","11011","11011","01110"],
        "1": ["00100","01100","00100","00100","00100","00100","01110"],
        "2": ["01110","10001","00001","00010","00100","01000","11111"],
        "3": ["11110","00001","00001","01110","00001","00001","11110"],
        "4": ["00010","00110","01010","10010","11111","00010","00010"],
        "5": ["11111","10000","10000","11110","00001","00001","11110"],
        "6": ["01110","10000","10000","11110","10001","10001","01110"],
        "7": ["11111","00001","00010","00100","01000","01000","01000"],
        "8": ["01110","10001","10001","01110","10001","10001","01110"],
        "9": ["01110","10001","10001","01111","00001","00001","01110"],
        ":": ["0","0","1","0","1","0","0"]
    })

    implicitWidth: clockRow.implicitWidth + 2 * (lineWidth + 24)
    implicitHeight: pixelSize * 7 + 8

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.currentTime = new Date()
    }

    // ================= CLOCK =================

    Row {
        id: clockRow
        anchors.centerIn: parent
        spacing: root.pixelSize * 0.65

        Repeater {
            model: root.clockText.length

            delegate: Item {
                id: digit

                required property int index

                property string character:
                    root.clockText.charAt(index)

                property var pattern:
                    root.digits[character]

                width: character === ":"
                    ? root.pixelSize
                    : root.pixelSize * 5

                height: root.pixelSize * 7

                Repeater {
                    model: digit.character === ":" ? 7 : 35

                    delegate: Item {
                        required property int index

                        property int columns:
                            digit.character === ":" ? 1 : 5

                        property int px: index % columns
                        property int py: Math.floor(index / columns)

                        x: px * root.pixelSize
                        y: py * root.pixelSize

                        width: root.pixelSize
                        height: root.pixelSize

                        visible: digit.pattern[py][px] === "1"

                        // Pixel shadow
                        Rectangle {
                            x: 3
                            y: 4
                            width: parent.width
                            height: parent.height
                            color: root.shadowColor
                        }

                        // Main pixel
                        Rectangle {
                            anchors.fill: parent
                            color: root.pixelColor
                        }
                    }
                }
            }
        }
    }

    // ================= LEFT DECORATION =================

    Item {
        anchors.right: clockRow.left
        anchors.rightMargin: 24
        anchors.verticalCenter: clockRow.verticalCenter

        width: root.lineWidth
        height: 28

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.rightMargin: 14
            anchors.verticalCenter: parent.verticalCenter

            height: 2
            color: root.lineColor
            opacity: 0.65
        }

        Rectangle {
            width: 8
            height: 8
            rotation: 45

            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter

            color: root.pixelColor
        }

        Rectangle {
            width: 30
            height: 2

            anchors.right: parent.right
            anchors.rightMargin: 18
            anchors.top: parent.top

            color: root.lineColor
            opacity: 0.35
        }

        Rectangle {
            width: 30
            height: 2

            anchors.right: parent.right
            anchors.rightMargin: 18
            anchors.bottom: parent.bottom

            color: root.lineColor
            opacity: 0.35
        }
    }

    // ================= RIGHT DECORATION =================

    Item {
        anchors.left: clockRow.right
        anchors.leftMargin: 24
        anchors.verticalCenter: clockRow.verticalCenter

        width: root.lineWidth
        height: 28

        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 14
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter

            height: 2
            color: root.lineColor
            opacity: 0.65
        }

        Rectangle {
            width: 8
            height: 8
            rotation: 45

            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter

            color: root.pixelColor
        }

        Rectangle {
            width: 30
            height: 2

            anchors.left: parent.left
            anchors.leftMargin: 18
            anchors.top: parent.top

            color: root.lineColor
            opacity: 0.35
        }

        Rectangle {
            width: 30
            height: 2

            anchors.left: parent.left
            anchors.leftMargin: 18
            anchors.bottom: parent.bottom

            color: root.lineColor
            opacity: 0.35
        }
    }
}