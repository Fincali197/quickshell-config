import QtQuick
import qs.theme
import qs.singletons

ThemedRect {
	id: root

	width: 200
	height: (Theme.row1Height - Theme.overlayMargin)/2

	Text {
		id: microphoneIcon
		text: ""
		anchors {
			top: root.top
			left: root.left
			topMargin: 10
			leftMargin: 20
		}
		font.pointSize: 20
		color: Theme.textBrightColor
	}

	ThemedText {
		text: "Microphone"
		anchors {
			verticalCenter: microphoneIcon.verticalCenter
			left: microphoneIcon.right
			leftMargin: 10
		}
		font.pointSize: Theme.fontHeaderSize
		font.weight: 500
		color: Theme.textBrightColor
	}

	ThemedSlider {
		id: microphoneSlider

		sliderWidth: root.width - 50
		sliderThickness: 4
		handleHeight: 20
		roundedHandle: true
		backgroundColor: Theme.secondaryBackgroundColor
		handleColor: Theme.foregroundColor
		foregroundColor: Theme.foregroundColor
		leftPadding: 20
		rightPadding: 0
		value: Audio.defaultSourceVolume
		onMoved: Audio.setSourceVolume(value)

		anchors {
			top: microphoneIcon.bottom
			left: root.left
			topMargin: 0
		}
	}

	ThemedText {
		text: Math.round(Audio.defaultSourceVolume * 100) + "%"
		anchors {
			verticalCenter: microphoneSlider.verticalCenter
			right: parent.right
			rightMargin: 10
		}
		font.pointSize: Theme.fontTextSize
	}

	ThemedComboBox {
		id: sourcePicker

		anchors {
			top: microphoneSlider.bottom
			topMargin: 5
			left: root.left
			leftMargin: 10
			right: root.right
			rightMargin: 10
		}
		textRole: "text"
		valueRole: "node"
		model: Audio.sources.values.map(node => ({
			text: node.nickname || node.description || node.name,
			node: node
		}))

		onActivated: function(index) {
			Audio.setDefaultSource(sourcePicker.currentValue)
		}

		currentIndex: {
			const defaultSource = Audio.defaultSource
			return sourcePicker.model.findIndex(
				option => option.node === defaultSource
			)
		}
	}
}
