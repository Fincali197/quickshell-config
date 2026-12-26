import QtQuick
import qs.theme
import qs.singletons

ThemedRect {
	id: root

	width: 200
	height: (Theme.row1Height - Theme.overlayMargin)/2

	Text {
		id: volumeIcon
		text: ""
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
		text: "Volume"
		anchors {
			verticalCenter: volumeIcon.verticalCenter
			left: volumeIcon.right
			leftMargin: 10
		}
		font.pointSize: Theme.fontHeaderSize
		font.weight: 500
		color: Theme.textBrightColor
	}

	ThemedSlider {
		id: volumeSlider
		
		sliderWidth: root.width - 50
		sliderThickness: 4
		handleHeight: 20
		roundedHandle: true
		backgroundColor: Theme.secondaryBackgroundColor
		handleColor: Theme.foregroundColor
		foregroundColor: Theme.foregroundColor
		leftPadding: 20
		rightPadding: 0
		value: Audio.defaultSinkVolume
        onMoved: Audio.setSinkVolume(value)

		anchors {
			top: volumeIcon.bottom
			left: root.left
			topMargin: 0
		}
	}

	ThemedText {
		text: Math.round(Audio.defaultSinkVolume * 100) + "%"
		anchors {
			verticalCenter: volumeSlider.verticalCenter
			right: parent.right
			rightMargin: 10
		}
		font.pointSize: Theme.fontTextSize
	}

	ThemedComboBox {
		id: sinkPicker

		anchors {
			top: volumeSlider.bottom
			topMargin: 5
			left: root.left
			leftMargin: 10
			right: root.right
			rightMargin: 10
		}
		textRole: "text"
		valueRole: "node"
		model: Audio.sinks.values.map(node => ({
			text: node.nickname || node.description || node.name,
			node: node
		}))

		onActivated: function(index) {
			Audio.setDefaultSink(sinkPicker.currentValue)
		}

		currentIndex: {
			const defaultSink = Audio.defaultSink
			return sinkPicker.model.findIndex(
				option => option.node === defaultSink
			)
		}
	}
}
