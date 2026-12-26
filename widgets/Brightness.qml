import QtQuick
import qs.theme
import qs.singletons

ThemedRect {
	id: root

	width: 50
	height: Theme.row1Height
	Text {
		id: brightnessIcon
		text: ""
		color: Theme.textBrightColor
		font.pointSize: 20
		anchors {
			top: root.top
			topMargin: 5
			horizontalCenter: root.horizontalCenter
		}
	}

	ThemedSlider {
		id: brightnessSlider
		
		sliderWidth: root.height - brightnessIcon.implicitHeight - brightnessIcon.anchors.topMargin - brightnessSlider.anchors.bottomMargin
		sliderThickness: 4
		handleHeight: 20
		roundedHandle: true
		backgroundColor: Theme.secondaryBackgroundColor
		handleColor: Theme.foregroundColor
		foregroundColor: Theme.foregroundColor

		orientation: Qt.Vertical

		from: 20
		to: 100
		value: BrightnessUtil.currentBrightness

		stepSize: 0.05

		onMoved: BrightnessUtil.change_brightness(value)

		anchors {
			horizontalCenter: root.horizontalCenter
			bottom: root.bottom
			bottomMargin: 10
		}
	}
}
