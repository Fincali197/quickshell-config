import qs.theme
import qs.singletons
import QtQuick

ThemedRect {
	width: 350
	implicitHeight: Theme.row1Height
	ThemedText {
		id: timeText

		anchors {
			horizontalCenter: parent.horizontalCenter
			top: parent.top
			topMargin: 15
		}
		text: Time.time
		color: Theme.textBrightColor
    	font.pointSize: 82
		font.weight: 500
	}
	ThemedText {
		id: dateText

		anchors {
			left: timeText.left
			top: timeText.bottom
			topMargin: -20
		}
		text: Time.date
		font.pointSize: 18
		color: Theme.textBrightColor
	}

	ThemedText {
		id: splashText

		anchors {
			bottom: parent.bottom
			left: timeText.left
			right: timeText.right
			rightMargin: 40
			bottomMargin: 30
		}

		text: Splash.text

		elide: Text.ElideRight
		wrapMode: Text.Wrap
		maximumLineCount: 3

		font.pointSize: 14

		color: Theme.textColor
		width: parent.width - splashText.anchors.leftMargin * 3
	}
}
