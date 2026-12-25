import QtQuick

Row {
    id: pixelClock

    property string time: "00:00"
    property int pixel: 9
    property color tint: "#e8eafa"

    readonly property var glyphs: ({
        "0": ["01110","10001","10011","10101","11001","10001","01110"],
        "1": ["00100","01100","00100","00100","00100","00100","01110"],
        "2": ["01110","10001","00001","00010","00100","01000","11111"],
        "3": ["11110","00001","00001","01110","00001","00001","11110"],
        "4": ["00010","00110","01010","10010","11111","00010","00010"],
        "5": ["11111","10000","11110","00001","00001","10001","01110"],
        "6": ["00110","01000","10000","11110","10001","10001","01110"],
        "7": ["11111","00001","00010","00100","01000","01000","01000"],
        "8": ["01110","10001","10001","01110","10001","10001","01110"],
        "9": ["01110","10001","10001","01111","00001","00010","01100"],
        ":": ["0","0","1","0","1","0","0"]
    })

    spacing: pixel * 1.5

    Repeater {
        model: pixelClock.time.length

        Grid {
            id: digit
            required property int index
            readonly property var rows: pixelClock.glyphs[pixelClock.time.charAt(index)]

            columns: rows[0].length

            Repeater {
                model: digit.columns * 7

                Rectangle {
                    required property int index
                    width: pixelClock.pixel
                    height: pixelClock.pixel
                    color: digit.rows[Math.floor(index / digit.columns)].charAt(index % digit.columns) === "1"
                        ? pixelClock.tint : "transparent"
                }
            }
        }
    }
}