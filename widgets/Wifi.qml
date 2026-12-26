import QtQuick
import QtQuick.Controls
import Quickshell
import qs.theme
import qs.singletons

ThemedRect {
	id: root

	width: 300

	property var selectedNetwork

	Text {
		id: wifiIcon
		color: Theme.textBrightColor
		text: ""
		font.pointSize: 30
		anchors {
			top: root.top
			topMargin: 10
			left: root.left
			leftMargin: 20
		}
	}

	ThemedText {
		id: wifiText
		text: "Wi-Fi"
		color: Theme.textBrightColor
		font.pointSize: 18
		font.weight: 500
		anchors {
			left: wifiIcon.right
			leftMargin: 10
			verticalCenter: wifiIcon.verticalCenter
		}
	}

	Toggle {
		id: wifiToggle
		checked: Network.wifiEnabled
		implicitHeight: 30
		padding: 3
		inactiveColor: Theme.secondaryBackgroundColor
		thumbColor: Theme.foregroundColor

		anchors {
			verticalCenter: wifiIcon.verticalCenter
			right: root.right
			rightMargin: 20
		}
		MouseArea {
			id: toggleMouseArea

			anchors.fill: parent
			cursorShape: Qt.PointingHandCursor

			onClicked: Network.wifitoggle()
		}
	}

	ListView {
		id: wifiList

		anchors {
			top: wifiIcon.bottom
			topMargin: 10
			bottom: scanContainer.top
			bottomMargin: 10
			left: root.left
			leftMargin: 10
			right: root.right
			rightMargin: 10 + scrollBar.implicitWidth
		}

		clip: true


		model: ScriptModel {
			values: Network.wifiNetworks
			? [...Network.wifiNetworks.values]
			.sort((a, b) =>
			Number(b.known) - Number(a.known)
			|| b.signalStrength - a.signalStrength
			)
			: []
		}

		ScrollBar.vertical: ScrollBar {
			id: scrollBar

			parent: wifiList.parent
			anchors {
				top: wifiList.top
				bottom: wifiList.bottom
				left: wifiList.right
			}

			policy: ScrollBar.AlwaysOn
		}

		delegate: ItemDelegate {
			id: wifiNetwork

			required property var modelData
			required property int index

			width: wifiList.width

			contentItem: Item {
				id: wifiListing

				anchors.fill: parent

				property bool notDisconnected: Network.notDisconnected(modelData.state)

				implicitHeight: listingIcon.implicitHeight - 5
				Text {
					id: listingIcon
					text: ""

					font.pointSize: 16
					color: Theme.secondaryTextColor

					anchors {
						left: wifiListing.left
						verticalCenter: wifiListing.verticalCenter
					}
				}
				ThemedText {
					id: listingName
					text: modelData.name
					font.pointSize: Theme.fontHeaderSize
					color: Theme.textBrightColor
					verticalAlignment: Text.AlignVCenter

					elide: Text.ElideRight

					anchors {
						left: wifiListing.left
						leftMargin: 30
						verticalCenter: listingIcon.verticalCenter
						verticalCenterOffset: wifiListing.notDisconnected ? -8 : 0
						right: listingSecurity.left
						rightMargin: 10
					}
				}
				ThemedText {
					text: Network.stringConnectionState(modelData.state)
					font.pointSize: Theme.fontTextSize
					color: Theme.secondaryTextColor
					verticalAlignment: Text.AlignVCenter

					visible: wifiListing.notDisconnected

					elide: Text.ElideRight

					anchors {
						left: listingName.left
						top: listingName.bottom
						topMargin: -3
					}
				}
				Text {
					id: listingSecurity
					text: Network.securityIcon(modelData.security)

					font.pointSize: 12
					color: Theme.secondaryTextColor

					anchors {
						right: listingStrength.left
						rightMargin: 10
						verticalCenter: wifiListing.verticalCenter
					}
				}
				Text {
					id: listingStrength
					text: Network.strengthIcon(modelData.signalStrength)

					font.pointSize: 20
					// color: Theme.textBrightColor
					color: Theme.secondaryTextColor

					anchors {
						right: wifiListing.right
						rightMargin: 10
						verticalCenter: wifiListing.verticalCenter
					}
				}
			}

			background: Rectangle {
				color: "transparent"
			}
		}
	}

	Rectangle {
		id: scanContainer

		implicitHeight: scanIcon.implicitHeight
		color: "transparent"

		anchors {
			left: root.left
			leftMargin: 10
			right: root.right
			rightMargin: 10
			bottom: root.bottom
			bottomMargin: 10
		}
		Text {
			id: scanIcon
			text: ""
			font.pointSize: 20
			color: Theme.textBrightColor

			anchors {
				bottom: parent.bottom
				left: parent.left
				leftMargin: 10
			}
		}

		ThemedText {
			id: scanText
			text: Network.wifiDevice.scannerEnabled ? "Scanning" : "Refresh networks"
			font.pointSize: Theme.fontHeaderSize
			color: Theme.textBrightColor

			anchors {
				left: scanIcon.right
				leftMargin: 10
				verticalCenter: scanIcon.verticalCenter
			}
		}
		MouseArea {
			id: scanMouseArea

			anchors.fill: parent
			cursorShape: Network.wifiDevice.scannerEnabled ? Qt.ForbiddenCursor : Qt.PointingHandCursor

			onClicked: Network.wifiScanToggle()
		}
	}
}
