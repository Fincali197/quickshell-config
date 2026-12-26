import Quickshell
import Quickshell.Services.UPower
import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.singletons

ThemedRect {
	id: root

	height: Theme.row1Height
	width: 500

	Rectangle {
		id: ramContainer
		width: root.width/3
		height: 200
		color: "transparent"
		CircularProgress {
			id: ramProgress
			radius: 50
			centerX: parent.width/2
			centerY: 80
			startAngle: 270
			value: SystemStats.memoryUsage
			strokeWidth: 8
			highlightStrokeWidth: 10
			color: Theme.foregroundColor
			backgroundColor: Theme.secondaryBackgroundColor
		}
		ThemedText {
			id: ramPercentage

			x: ramProgress.centerX - ramPercentage.implicitWidth/2
			y: ramProgress.centerY - ramPercentage.implicitHeight/2
            text: Math.floor(SystemStats.memoryUsage * 100) + "%"
			color: Theme.textBrightColor
			font.weight: 500

			font.pointSize: 18
		}

		ThemedText {
			id: ramText
			text: "RAM"
			anchors {
				horizontalCenter: parent.horizontalCenter
				bottom: parent.bottom
				bottomMargin: 35
			}
			font.pointSize: Theme.fontHeaderSize
			color: Theme.textBrightColor
		}
		ThemedText {
			id: ramNumbers
			text: Math.floor( (SystemStats.memoryTotal - SystemStats.memoryFree) / 1000000 ) + " / " + Math.floor(SystemStats.memoryTotal / 1000000) + " GB"
			anchors {
				horizontalCenter: parent.horizontalCenter
				top: ramText.bottom
			}
			font.pointSize: Theme.fontTextSize
			color: Theme.secondaryTextColor
		}
	}

	Rectangle {
		id: cpuContainer
		width: root.width/3
		height: 200
		color: "transparent"
		anchors {
			left: ramContainer.right
		}
		CircularProgress {
			id: cpuProgress
			radius: 50
			centerX: parent.width/2
			centerY: 80
			startAngle: 270
			value: SystemStats.cpuUsage
			strokeWidth: 8
			highlightStrokeWidth: 10
			color: Theme.foregroundColor
			backgroundColor: Theme.secondaryBackgroundColor
		}
		ThemedText {
			id: cpuPercentage

			x: cpuProgress.centerX - cpuPercentage.implicitWidth/2
			y: cpuProgress.centerY - cpuPercentage.implicitHeight/2
            text: Math.floor(SystemStats.cpuUsage * 100) + "%"
			color: Theme.textBrightColor
			font.weight: 500

			font.pointSize: 18
		}

		ThemedText {
			id: cpuText
			text: "CPU"
			anchors {
				horizontalCenter: parent.horizontalCenter
				bottom: parent.bottom
				bottomMargin: 35
			}
			font.pointSize: Theme.fontHeaderSize
			color: Theme.textBrightColor
		}
		ThemedText {
			id: cpuNumbers
			text: Math.floor(SystemStats.cpuFreq / 100000) / 10 + " GHz"
			anchors {
				horizontalCenter: parent.horizontalCenter
				top: cpuText.bottom
			}
			font.pointSize: Theme.fontTextSize
			color: Theme.secondaryTextColor
		}
	}

	Rectangle {
		id: batteryContainer
		width: root.width/3
		height: 200
		color: "transparent"
		anchors {
			left: cpuContainer.right
		}
		CircularProgress {
			id: batteryProgress
			radius: 50
			centerX: parent.width/2
			centerY: 80
			startAngle: 270
			value: SystemStats.batteryPercentage
			strokeWidth: 8
			highlightStrokeWidth: 10
			color: Theme.foregroundColor
			backgroundColor: Theme.secondaryBackgroundColor
		}
		ThemedText {
			id: batteryPercentage

			x: batteryProgress.centerX - batteryPercentage.implicitWidth/2
			y: batteryProgress.centerY - batteryPercentage.implicitHeight/2
            text: Math.floor(SystemStats.batteryPercentage * 100) + "%"
			color: Theme.textBrightColor
			font.weight: 500

			font.pointSize: 18
		}

		ThemedText {
			id: batteryText
			text: "Battery"
			anchors {
				horizontalCenter: parent.horizontalCenter
				bottom: parent.bottom
				bottomMargin: 35
			}
			font.pointSize: Theme.fontHeaderSize
			color: Theme.textBrightColor
		}
		ThemedText {
			id: batteryNumbers
			text: SystemStats.batteryState
			anchors {
				horizontalCenter: parent.horizontalCenter
				top: batteryText.bottom
			}
			font.pointSize: Theme.fontTextSize
			color: Theme.secondaryTextColor
		}
	}

	ThemedRect {
		id: touchpadContainer
		anchors {
			top: cpuContainer.bottom
			left: parent.left
			bottom: parent.bottom
			leftMargin: 20
			bottomMargin: 20
		}
		width: parent.width/2 - touchpadContainer.anchors.leftMargin * 1.5

		Text {
			id: touchpadIcon
			text: ""
			color: Theme.foregroundColor
			anchors {
				verticalCenter: parent.verticalCenter
				left: parent.left
				leftMargin: 15
			}
			font.pointSize: 22
		}

		ThemedText {
			text: "Touchpad"
			anchors {
				bottom: touchpadIcon.verticalCenter
				left: touchpadIcon.right
				leftMargin: 10
			}

			color: Theme.textBrightColor
			font.pointSize: Theme.fontHeaderSize
			font.weight: 500
		}
		ThemedText {
			text: SystemStats.touchpadOn ? "Enabled" : "Disabled"
			color: SystemStats.touchpadOn ? Theme.secondaryTextColor : Theme.textColor
			Behavior on color {
				ColorAnimation {
					duration: 100
					easing.type: Easing.InOutQuad
				}
			}
			anchors {
				top: touchpadIcon.verticalCenter
				left: touchpadIcon.right
				leftMargin: 10
			}

			font.pointSize: Theme.fontTextSize
		}

		Toggle {
			checked: SystemStats.touchpadOn
			activeColor: Theme.secondaryForegroundColor
			inactiveColor: Theme.secondaryBackgroundColor
			thumbColor: Theme.foregroundColor
			padding: 3
			implicitHeight: 25

			anchors {
				right: parent.right
				verticalCenter: parent.verticalCenter
				rightMargin: 20
			}
		}
	}

	ThemedRect {
		id: profileContainer

		anchors {
			top: touchpadContainer.top
			left: touchpadContainer.right
			right: parent.right
			bottom: parent.bottom
			leftMargin: 10
			rightMargin: 20
			bottomMargin: 20
		}

		Text {
			id: profileIcon
			text: {
				switch (SystemStats.profile) {
					case PowerProfile.Performance:
						return "󰓅"
					case PowerProfile.Balanced:
						return "󰾅"
					case PowerProfile.PowerSaver:
						return "󰾆"
					default:
						return "?"
				}
			}
			verticalAlignment: Text.AlignVCenter
			color: Theme.foregroundColor
			anchors {
				verticalCenter: parent.verticalCenter
				left: parent.left
				leftMargin: 15
			}
			font.pointSize: 28
		}

		ThemedComboBox {
			id: profilePicker

			textRole: "label"
			valueRole: "profile"

			popupCoverBox: false
			popupMargin: - profileCurrent.implicitHeight

			anchors {
				verticalCenter: profileIcon.verticalCenter
				left: profileIcon.right
				right: parent.right
				rightMargin: 10
				leftMargin: 10
			}

			background: Rectangle { color: "transparent" }

			indicator: ThemedText {
				x: profilePicker.width - width - 15
				y: (profileText.height - height) / 2

				text: ""
				font.pixelSize: 20
				color: Theme.textBrightColor
			}

			contentItem: Item {
				implicitHeight: profileText.implicitHeight + profileCurrent.implicitHeight
				implicitWidth: profileText.implicitWidth
				ThemedText {
					id: profileText

					text: "Power profile"

					color: Theme.textBrightColor
					font.pointSize: Theme.fontHeaderSize
					font.weight: 500
				}

				ThemedText {
					id: profileCurrent

					text: profilePicker.popup.visible ? "" : SystemStats.performanceProfile
					color: Theme.secondaryTextColor

					anchors {
						top: profileText.bottom
					}

					font.pointSize: Theme.fontTextSize
				}
			}

			model: [
				{ label: "Balanced", profile: PowerProfile.Balanced },
				{ label: "Performance", profile: PowerProfile.Performance },
				{ label: "Power Saver", profile: PowerProfile.PowerSaver }
			]

			onActivated: function(index) {
				PowerProfiles.profile = profilePicker.currentValue
			}
		}
		// ThemedText {
		//
		// 	text: SystemStats.performanceProfile
		//
		// 	anchors {
		// 		verticalCenter: profileIcon.verticalCenter
		// 		left: profileIcon.right
		// 		leftMargin: 10
		// 	}
		//
		// 	color: Theme.textBrightColor
		// 	font.pointSize: 16
		// 	font.weight: 500
		// }

	}
}
