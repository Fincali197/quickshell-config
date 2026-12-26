pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Networking as NM
import qs.theme
import qs.singletons

ThemedRect {
	id: root

	width: 300

	readonly property NM.WifiDevice device: Network.wifiDevice
	readonly property bool available: device !== null && NM.Networking.wifiHardwareEnabled
	readonly property bool powered: available && Network.wifiEnabled
	readonly property bool showing: visible && (Window.window?.visible ?? false)
	readonly property var networks: device && powered ? [...device.networks.values].sort((a, b) =>
		Number(b.connected) - Number(a.connected)
		|| Number(b.known) - Number(a.known)
		|| b.signalStrength - a.signalStrength
		|| a.name.localeCompare(b.name)
	) : []

	property NM.WifiNetwork selectedNetwork: null
	property NM.WifiDevice scanDevice: null
	readonly property bool scanning: device?.scannerEnabled ?? false

	// Unsaved networks stay in Quickshell's model only while the scanner is enabled.
	function stopScan() {
		if (scanDevice) scanDevice.scannerEnabled = false
		scanDevice = null
	}

	onDeviceChanged: stopScan()
	onScanningChanged: if (!scanning) scanDevice = null
	onPoweredChanged: if (!powered) stopScan()
	onShowingChanged: {
		if (!showing) {
			selectedNetwork = null
			stopScan()
		}
	}
	onNetworksChanged: {
		if (selectedNetwork && !networks.includes(selectedNetwork))
			selectedNetwork = null
	}
	Component.onDestruction: stopScan()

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
		checked: root.powered
		enabled: root.available
		opacity: enabled ? 1 : 0.5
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
			enabled: wifiToggle.enabled
			anchors.fill: parent
			cursorShape: Qt.PointingHandCursor
			onClicked: Network.wifiToggle()
		}
	}

	component MenuRow: ItemDelegate {
		id: row

		required property string symbol
		property NM.WifiNetwork network: null
		property bool isFooter: false

		width: parent.width
		verticalPadding: row.isFooter ? 0 : 6
		horizontalPadding: 10
		hoverEnabled: true
		opacity: enabled ? 1 : 0.55

		HoverHandler {
			cursorShape: Qt.PointingHandCursor
		}

		background: Rectangle {
			radius: 10
			color: row.hovered || row.visualFocus ? Theme.secondaryBackgroundColor : "transparent"
		}

		contentItem: RowLayout {
			spacing: 10
			Text {
				text: row.symbol
				font.pointSize: row.isFooter ? 20 : 16
				color: row.isFooter ? Theme.textBrightColor : Theme.secondaryTextColor
				Layout.preferredWidth: 22
				horizontalAlignment: Text.AlignHCenter
			}
			ColumnLayout {
				Layout.fillWidth: true
				spacing: 0
				ThemedText {
					Layout.fillWidth: true
					text: row.text
					textFormat: Text.PlainText
					font.pointSize: Theme.fontHeaderSize
					color: Theme.textBrightColor
					elide: Text.ElideRight
				}
				ThemedText {
					visible: text !== ""
					text: row.network && Network.notDisconnected(row.network.state)
						? Network.stringConnectionState(row.network.state) : ""
					font.pointSize: Theme.fontTextSize
					color: Theme.secondaryTextColor
				}
			}
			Text {
				visible: row.network !== null
				text: row.network ? Network.securityIcon(row.network.security) : ""
				font.pointSize: Theme.fontTextSize
				color: Theme.secondaryTextColor
			}
			Text {
				visible: row.network !== null
				text: row.network ? Network.strengthIcon(row.network.signalStrength) : ""
				font.pointSize: 20
				color: Theme.secondaryTextColor
			}
		}
	}

	Item {
		anchors {
			top: wifiIcon.bottom
			bottom: footer.top
			left: root.left
			right: root.right
			margins: 10
		}

		ListView {
			id: wifiList

			anchors.fill: parent
			visible: !root.selectedNetwork
			clip: true
			boundsBehavior: Flickable.StopAtBounds
			ScrollBar.vertical: ScrollBar { id: listScroll }
			model: ScriptModel { values: root.networks }

			delegate: MenuRow {
				required property NM.WifiNetwork modelData

				width: wifiList.width - listScroll.implicitWidth
				network: modelData
				text: modelData?.name ?? ""
				symbol: "  "
				onClicked: root.selectedNetwork = modelData
			}
		}

		ThemedText {
			anchors.centerIn: parent
			visible: root.networks.length === 0
			font.pointSize: Theme.fontTextSize
			color: Theme.secondaryTextColor
			text: {
				if (!root.device) return "No Wi-Fi adapter"
				if (!root.available) return "Wi-Fi is blocked"
				if (!root.powered) return "Wi-Fi is off"
				return root.scanning ? "Searching for networks…" : "No networks found"
			}
		}

		Flickable {
			id: menu
			anchors.fill: parent
			visible: network !== null
			clip: true
			boundsBehavior: Flickable.StopAtBounds
			contentHeight: actions.height
			ScrollBar.vertical: ScrollBar { id: menuScroll }

			readonly property NM.WifiNetwork network: root.selectedNetwork
			readonly property bool personal: network?.security === NM.WifiSecurityType.WpaPsk
				|| network?.security === NM.WifiSecurityType.Wpa2Psk
				|| network?.security === NM.WifiSecurityType.Sae
			readonly property bool busy: request.running || (network?.stateChanging ?? false)
			readonly property bool needsPassword: network !== null && personal && !network.connected
				&& (!network.known || editPassword)
			property bool editPassword: false
			property string error: ""

			onNetworkChanged: {
				request.stop()
				confirmForget.stop()
				password.clear()
				editPassword = false
				error = ""
				contentY = 0
			}

			function toggleConnection() {
				if (!network || busy) return
				confirmForget.stop()
				error = ""
				if (needsPassword && !password.valid) {
					error = "Use 8–63 characters or 64 hex digits."
					password.forceActiveFocus()
					return
				}

				request.start()
				if (network.connected) {
					network.disconnect()
				} else if (needsPassword) {
					network.connectWithPsk(password.text)
					password.clear()
				} else {
					network.connect()
				}
			}

			// Cover the time before NetworkManager publishes a state change.
			Timer {
				id: request
				interval: 10000
				onTriggered: menu.error = "No response. Try again."
			}
			Timer {
				id: confirmForget
				interval: 4000
			}

			Connections {
				target: menu.network

				function onStateChanged() {
					request.stop()
					if (menu.network?.connected) {
						menu.editPassword = false
						menu.error = ""
					}
				}

				function onKnownChanged() {
					if (!menu.network?.known)
						root.selectedNetwork = null
				}

				function onConnectionFailed(reason) {
					request.stop()
					if (reason === NM.ConnectionFailReason.NoSecrets) {
						menu.editPassword = menu.personal
						menu.error = menu.personal ? "Check the password and try again."
							: "Set up this network in NetworkManager."
					} else if (reason === NM.ConnectionFailReason.WifiNetworkLost) {
						menu.error = "Network out of range."
					} else if (reason === NM.ConnectionFailReason.WifiAuthTimeout) {
						menu.error = "Authentication timed out."
					} else {
						menu.error = "Connection failed. Try again."
					}
				}
			}

			Column {
				id: actions
				width: menu.width - menuScroll.implicitWidth

				ThemedText {
					width: parent.width
					leftPadding: 10
					text: menu.network?.name ?? ""
					textFormat: Text.PlainText
					elide: Text.ElideRight
					font.pointSize: Theme.fontHeaderSize
					font.weight: 500
					color: Theme.textBrightColor
				}
				ThemedText {
					width: parent.width
					leftPadding: 10
					elide: Text.ElideRight
					text: menu.network ? NM.WifiSecurityType.toString(menu.network.security)
						+ " · " + Math.round(menu.network.signalStrength * 100) + "% signal" : ""
					font.pointSize: Theme.fontTextSize
					color: Theme.secondaryTextColor
				}
				ThemedText {
					width: parent.width
					leftPadding: 10
					bottomPadding: 6
					wrapMode: Text.WordWrap
					font.pointSize: Theme.fontTextSize
					color: menu.error ? Theme.textBrightColor : Theme.secondaryTextColor
					text: {
						const network = menu.network
						if (!network) return ""
						if (menu.error) return menu.error
						if (request.running) return network.connected ? "Disconnecting…" : "Connecting…"
						if (network.stateChanging || network.connected)
							return Network.stringConnectionState(network.state)
						return network.known ? "Saved" : "Not connected"
					}
				}
				TextField {
					id: password

					readonly property bool valid: menu.network?.security === NM.WifiSecurityType.Sae
						? text.length > 0 : (text.length >= 8 && text.length <= 63) || /^[0-9a-fA-F]{64}$/.test(text)

					visible: menu.needsPassword
					enabled: !menu.busy
					width: parent.width
					padding: 10
					font.family: Theme.font
					font.pointSize: Theme.fontTextSize
					color: Theme.textBrightColor
					placeholderText: "Password"
					placeholderTextColor: Theme.foregroundColor
					echoMode: TextInput.Password
					passwordMaskDelay: 0
					inputMethodHints: Qt.ImhHiddenText | Qt.ImhSensitiveData | Qt.ImhNoPredictiveText
					background: Rectangle {
						radius: 10
						color: Theme.secondaryBackgroundColor
						border.color: password.activeFocus ? Theme.foregroundColor : "transparent"
					}
					onVisibleChanged: {
						if (visible) forceActiveFocus()
						else clear()
					}
					onTextEdited: menu.error = ""
					onAccepted: if (text.length) menu.toggleConnection()
					Keys.onEscapePressed: root.selectedNetwork = null
				}

				MenuRow {
					text: menu.network?.connected ? "Disconnect" : "Connect"
					symbol: menu.network?.connected ? "" : ""
					enabled: !menu.busy && (!menu.needsPassword || password.text.length > 0)
					onClicked: menu.toggleConnection()
				}
				MenuRow {
					visible: menu.network !== null && menu.personal && menu.network.known
						&& !menu.network.connected && !menu.editPassword
					enabled: !menu.busy
					text: "Enter password"
					symbol: ""
					onClicked: {
						confirmForget.stop()
						menu.editPassword = true
					}
				}
				MenuRow {
					visible: menu.network?.known ?? false
					enabled: !menu.busy
					text: confirmForget.running ? "Confirm forget" : "Forget network"
					symbol: ""
					onClicked: {
						if (confirmForget.running) menu.network.forget()
						else confirmForget.start()
					}
				}
			}
		}
	}

	// The overlay normally ignores keyboard input. Restore that policy on exit.
	Binding {
		target: root.QsWindow.window as PanelWindow
		property: "focusable"
		when: target !== null && root.showing && password.visible
		value: true
	}

	MenuRow {
		id: footer
		anchors {
			left: root.left
			right: root.right
			bottom: root.bottom
			margins: 10
		}
		isFooter: true
		symbol: root.selectedNetwork ? "" : ""
		enabled: root.powered && (root.selectedNetwork !== null || !root.scanning || root.scanDevice !== null)
		text: {
			if (root.selectedNetwork) return "Back to networks"
			if (root.scanning) return root.scanDevice ? "Stop scanning" : "Scanning…"
			return "Refresh networks"
		}
		onClicked: {
			if (root.selectedNetwork) {
				root.selectedNetwork = null
			} else if (root.scanDevice) {
				root.stopScan()
			} else {
				root.scanDevice = root.device
				Network.wifiScan()
			}
		}
	}
}
