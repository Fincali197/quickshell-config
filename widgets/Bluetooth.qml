import QtQuick
import qs.theme

ThemedRect {
	id: root

	width: 300

	Text {
		id: bluetoothIcon
		color: Theme.textBrightColor
		text: ""
		font.pointSize: 30
		anchors {
			top: root.top
			topMargin: 10
			left: root.left
			leftMargin: 20
		}
	}

	ThemedText {
		id: bluetoothText
		text: "Bluetooth"
		color: Theme.textBrightColor
		font.pointSize: 18
		font.weight: 500
		anchors {
			left: bluetoothIcon.right
			leftMargin: 10
			verticalCenter: bluetoothIcon.verticalCenter
		}
	}

	Toggle {
		id: bluetoothToggle
		checked: true
		implicitHeight: 30
		padding: 3
		inactiveColor: Theme.secondaryBackgroundColor
		thumbColor: Theme.foregroundColor

		anchors {
			verticalCenter: bluetoothIcon.verticalCenter
			right: root.right
			rightMargin: 20
		}
		MouseArea {
			id: mouseArea

			anchors.fill: parent
			cursorShape: Qt.PointingHandCursor

			onClicked: bluetoothToggle.checked = !bluetoothToggle.checked
		}
	}
}
