pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import Quickshell.Wayland
import qs.theme

ThemedRect {
	id: root

	width: 500
	implicitHeight: 880

	readonly property bool showing: visible && (Window.window?.visible ?? false)
	property alias doNotDisturb: saved.doNotDisturb
	readonly property bool popupsAllowed: !showing && !doNotDisturb
	readonly property var notifications: [...server.trackedNotifications.values].reverse()
	property var popups: []
	property var receivedTimes: ({})

	onShowingChanged: if (showing) Qt.callLater(list.positionViewAtBeginning)
	onPopupsAllowedChanged: if (!popupsAllowed) popups = []

	// The overlay stays instantiated while closed, so the server can always receive messages.
	NotificationServer {
		id: server
		persistenceSupported: true
		imageSupported: true

		onNotification: notification => {
			// Keep every notification until the user or the sending app closes it.
			notification.tracked = true
			if (!root.receivedTimes[notification.id]) {
				root.receivedTimes[notification.id] = Date.now()
				Qt.callLater(root.saveTimes)
			}

			if (notification.lastGeneration) return
			if (root.popupsAllowed) root.popups = [notification, ...root.popups].slice(0, 3)
			else if (root.showing && list.atYBeginning) Qt.callLater(list.positionViewAtBeginning)
		}
	}

	// Only plain data can cross QML engines on reload. Don't store message contents.
	PersistentProperties {
		id: saved
		reloadableId: "notificationReceiptTimes"
		property bool doNotDisturb: false
		property string times: "{}"
		onReloaded: root.receivedTimes = JSON.parse(times)
	}

	function saveTimes() {
		saved.times = JSON.stringify(receivedTimes)
	}

	SystemClock {
		id: clock
		precision: SystemClock.Hours
	}

	function timeLabel(id) {
		const date = new Date(receivedTimes[id])
		const today = date.toDateString() === clock.date.toDateString()
		return Qt.formatDateTime(date, today ? "HH:mm" : "d MMM, HH:mm")
	}

	Connections {
		target: server.trackedNotifications
		function onObjectRemovedPre(notification) {
			if (root.popups.includes(notification))
				root.popups = root.popups.filter(n => n !== notification)
			delete root.receivedTimes[notification.id]
			Qt.callLater(root.saveTimes)
		}
	}

	function clearAll() {
		// Dismissing a notification removes it from the server's model immediately.
		for (const notification of notifications) notification.dismiss()
	}

	IpcHandler {
		target: "notifications"
		function toggleDnd(): void { root.doNotDisturb = !root.doNotDisturb }
		function dismiss(): void { root.notifications[0]?.dismiss() }
		function clear(): void { root.clearAll() }
	}

	function iconUrl(icon) {
		if (!icon) return ""
		if (icon.startsWith("image://qsimage/") || icon.startsWith("file:")) return icon
		if (icon.startsWith("image://icon/")) icon = icon.slice("image://icon/".length)
		if (icon.startsWith("/")) return "file://" + icon
		return Quickshell.iconPath(icon, true)
	}

	component PanelButton: ToolButton {
		id: button
		property bool filled: false
		implicitHeight: 30
		implicitWidth: Math.max(30, label.implicitWidth + 20)
		hoverEnabled: true
		padding: 0

		HoverHandler { cursorShape: Qt.PointingHandCursor }

		background: Rectangle {
			radius: 9
			color: button.hovered || button.visualFocus ? Theme.secondaryForegroundColor
				: button.filled ? Theme.secondaryBackgroundColor : "transparent"
		}
		contentItem: ThemedText {
			id: label
			text: button.text
			textFormat: Text.PlainText
			font.pointSize: 11
			font.weight: 500
			color: button.hovered || button.visualFocus ? Theme.textBrightColor : Theme.foregroundColor
			verticalAlignment: Text.AlignVCenter
			horizontalAlignment: Text.AlignHCenter
			elide: Text.ElideRight
		}
	}

	component NotificationCard: Rectangle {
		id: card
		required property Notification modelData
		property bool popup: false
		readonly property int verticalPadding: popup ? 10 : 12
		readonly property string summary: modelData?.summary.trim() ?? ""
		readonly property string body: modelData?.body.trim() ?? ""
		readonly property var defaultAction: modelData?.actions.find(a => a.identifier === "default")

		implicitHeight: content.implicitHeight + 2 * verticalPadding
		radius: 14
		color: openArea.containsMouse ? Qt.lighter(Theme.backgroundColor, 1.48)
			: popup ? Theme.backgroundColor : Qt.lighter(Theme.backgroundColor, 1.28)
		border.width: popup ? 2 : 0
		border.color: Theme.secondaryBackgroundColor

		MouseArea {
			id: openArea
			anchors.fill: parent
			enabled: !!card.defaultAction
			hoverEnabled: true
			cursorShape: Qt.PointingHandCursor
			onClicked: card.defaultAction?.invoke()
		}

		RowLayout {
			id: content
			anchors {
				top: parent.top
				left: parent.left
				right: parent.right
				margins: 12
				topMargin: card.verticalPadding
			}
			spacing: 12

			Item {
				Layout.preferredWidth: 38
				Layout.preferredHeight: 38
				Layout.alignment: card.popup ? Qt.AlignVCenter : Qt.AlignTop
				Layout.topMargin: card.popup ? 0 : 4

				Image {
					id: picture
					anchors.fill: parent
					source: root.iconUrl(card.modelData?.image)
					sourceSize: Qt.size(76, 76)
					fillMode: Image.PreserveAspectFit
				}
				Image {
					id: appIcon
					anchors.fill: parent
					source: picture.status === Image.Null || picture.status === Image.Error
						? root.iconUrl(card.modelData?.appIcon) : ""
					sourceSize: Qt.size(76, 76)
					fillMode: Image.PreserveAspectFit
				}
				Text {
					anchors.centerIn: parent
					visible: picture.status !== Image.Ready && appIcon.status !== Image.Ready
					text: ""
					font.pointSize: 17
					color: Theme.foregroundColor
				}
			}

			ColumnLayout {
				Layout.fillWidth: true
				spacing: card.popup ? 0 : 3

				RowLayout {
					Layout.fillWidth: true
					spacing: 8
					ThemedText {
						Layout.fillWidth: true
						Layout.minimumWidth: 0
						text: card.popup
							? (card.summary || card.body || "Notification").replace(/\s+/g, " ")
							: card.modelData?.appName || card.modelData?.desktopEntry || "Notification"
						textFormat: Text.PlainText
						font.pointSize: card.popup ? Theme.fontHeaderSize : 11
						font.weight: 500
						color: card.popup ? Theme.textBrightColor : Theme.foregroundColor
						elide: Text.ElideRight
					}
					ThemedText {
						text: card.modelData ? root.timeLabel(card.modelData.id) : ""
						font.pointSize: 10
						color: Theme.foregroundColor
					}
					PanelButton {
						implicitWidth: 30
						implicitHeight: card.popup ? 24 : 30
						text: ""
						Accessible.name: "Dismiss notification"
						onClicked: card.modelData?.dismiss()
					}
				}

				ThemedText {
					Layout.fillWidth: true
					Layout.minimumWidth: 0
					visible: !card.popup && text !== ""
					text: card.summary
					textFormat: Text.PlainText
					font.pointSize: Theme.fontHeaderSize
					font.weight: 500
					color: Theme.textBrightColor
					wrapMode: Text.Wrap
				}
				ThemedText {
					Layout.fillWidth: true
					Layout.minimumWidth: 0
					visible: text !== "" && (!card.popup || card.summary !== "")
					text: card.popup ? card.body.replace(/\s+/g, " ") : card.body
					textFormat: Text.PlainText
					font.pointSize: Theme.fontTextSize
					color: Theme.foregroundColor
					wrapMode: card.popup ? Text.NoWrap : Text.Wrap
					elide: Text.ElideRight
				}
			}
		}
	}

	RowLayout {
		id: header
		anchors {
			top: parent.top
			left: parent.left
			right: parent.right
			margins: 20
			topMargin: 16
		}
		spacing: 12
		Text {
			text: ""
			font.pointSize: 19
			color: Theme.textBrightColor
		}
		ThemedText {
			Layout.fillWidth: true
			text: "Notifications"
			font.pointSize: 18
			font.weight: 500
			color: Theme.textBrightColor
		}
		AbstractButton {
			id: dnd
			text: "Do not disturb"
			Accessible.name: text
			checkable: true
			checked: root.doNotDisturb
			onToggled: root.doNotDisturb = checked
			hoverEnabled: true
			implicitHeight: 30

			HoverHandler { cursorShape: Qt.PointingHandCursor }
			contentItem: RowLayout {
				spacing: 8
				ThemedText {
					text: dnd.text
					font.pointSize: 11
					font.weight: 500
					color: dnd.hovered || dnd.visualFocus ? Theme.textBrightColor : Theme.foregroundColor
				}
				Toggle { checked: dnd.checked }
			}
		}
		PanelButton {
			text: "Clear all"
			visible: list.count > 0
			filled: true
			onClicked: root.clearAll()
		}
	}

	ListView {
		id: list
		anchors {
			top: header.bottom
			bottom: parent.bottom
			left: parent.left
			right: parent.right
			margins: 16
		}
		clip: true
		spacing: 10
		boundsBehavior: Flickable.StopAtBounds
		ScrollBar.vertical: ScrollBar {
			parent: root
			anchors {
				top: list.top
				bottom: list.bottom
				left: list.right
			}
		}
		model: ScriptModel { values: root.notifications }
		delegate: NotificationCard { width: list.width }
	}

	ThemedText {
		anchors.centerIn: list
		visible: list.count === 0
		text: "No notifications"
		font.pointSize: Theme.fontTextSize
		color: Theme.foregroundColor
	}

	PanelWindow {
		anchors.top: true
		anchors.right: true
		margins.top: 16
		margins.right: 16
		exclusiveZone: 0
		WlrLayershell.layer: WlrLayer.Overlay
		color: "transparent"
		implicitWidth: 400
		implicitHeight: Math.max(1, Math.ceil(stack.implicitHeight))
		visible: root.popupsAllowed && root.popups.length > 0

		Column {
			id: stack
			width: parent.width
			spacing: 8
			Repeater {
				model: ScriptModel { values: root.popups }
				NotificationCard {
					width: stack.width
					popup: true
				}
			}
		}
	}
}
