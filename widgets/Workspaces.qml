import QtQuick
import Quickshell.Hyprland
import qs.theme
import qs.singletons

ThemedRect {
	id: root

	width: Theme.row3Height
	height: width

	Text {
		id: workspaceIcon
		text: ""
		color: Theme.textBrightColor
		font.pointSize: 20

		anchors {
			left: root.left
			leftMargin: 20
			top: root.top
			topMargin: 10
		}
	}

	ThemedText {
		id: workspaceText
		text: "Workspaces"
		color: Theme.textBrightColor
		font.pointSize: Theme.fontHeaderSize
		font.weight: 500

		anchors {
			left: workspaceIcon.right
			leftMargin: 10
			verticalCenter: workspaceIcon.verticalCenter
		}
	}

	Grid {
		id: workspaceGrid

		columns: 3
		rows: 2
		spacing: 10

		anchors {
			left: root.left
			leftMargin: 10
			right: root.right
			rightMargin: 10
			bottom: root.bottom
			bottomMargin: 10
		}

		Repeater {
			model: 6

			delegate: ThemedRect {
				id: workspaceContainer
				required property int index
				readonly property int workspaceId: index + 1

				width: (root.width - workspaceGrid.spacing * 2 - workspaceGrid.anchors.leftMargin - workspaceGrid.anchors.rightMargin)/3
				height: width
				radius: 10

				color: focused ? Theme.secondaryBackgroundColor : Theme.backgroundColor

				readonly property var workspace:
					Hyprland.workspaces.values.find(
						ws => ws.id === workspaceId
					)

				readonly property bool occupied:
					(workspace?.toplevels.values.length ?? 0) > 0

				readonly property bool focused:
					Hyprland.focusedWorkspace?.id === workspaceId

				ThemedText {
					anchors.centerIn: parent
					text: workspaceId
					color: (focused || occupied) ? Theme.textBrightColor : Theme.textColor
					font.pointSize: parent.width / 3
				}

				MouseArea {
					anchors.fill: parent
					cursorShape: Qt.PointingHandCursor

					onClicked: {
						Hyprland.dispatch("hl.dsp.focus({workspace = " + String(workspaceContainer.workspaceId + " })"))
						IPC.overlayOpen = false
					}
				}
			}
		}
	}
}
