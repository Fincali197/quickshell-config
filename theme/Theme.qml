pragma Singleton

import QtQuick
import Quickshell

Singleton {
	// Cool blue one
	// readonly property color primaryColor: "#7789A3"
	// green #849B76
	// purple #9986B5
	// pink #B4869C
	// yellow #B29376

	readonly property color primaryColor: "#666666"

	readonly property color foregroundColor: Qt.lighter(primaryColor, 1.75)          // #EEEEEE
	readonly property color secondaryForegroundColor: Qt.lighter(primaryColor, 1.1) //999999
	readonly property color backgroundColor: Qt.darker(primaryColor, 2.67)          // #333333
	readonly property color secondaryBackgroundColor: Qt.darker(primaryColor, 1.6)  // #555555
	readonly property color textColor: Qt.darker(primaryColor, 1.14)                // #777777
	readonly property color textBrightColor: Qt.lighter(primaryColor, 2.0)          // #FFFFFF
	readonly property color secondaryTextColor: Qt.lighter(primaryColor, 1.125)     // ~#999999

	readonly property int borderRadius: 20

	readonly property int topMargin: 100
	readonly property int bottomMargin: 100
	readonly property int leftMargin: 100
	readonly property int rightMargin: 100

	readonly property int row1Height: 300
	readonly property int row2Height: 300
	readonly property int row3Height: 200
	readonly property int overlayMargin: 20

    readonly property int fontTextSize: 12
    readonly property int fontHeaderSize: 14

	readonly property string font: "Google Sans"
}
