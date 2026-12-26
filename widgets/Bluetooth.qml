pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth as BT
import Quickshell.Io
import qs.theme

ThemedRect {
	id: root

	width: 300

	readonly property BT.BluetoothAdapter adapter: BT.Bluetooth.defaultAdapter
	readonly property bool powered: adapter?.enabled ?? false
	readonly property bool discovering: adapter?.discovering ?? false
	readonly property bool showing: visible && (Window.window?.visible ?? false)
	readonly property var devices: powered
		? [...adapter.devices.values].sort((a, b) => deviceName(a).localeCompare(deviceName(b)))
		: []
	property BT.BluetoothDevice selectedDevice: null

	onDevicesChanged: {
		if (selectedDevice && !devices.includes(selectedDevice))
			selectedDevice = null
	}

	// Only stop scans we started. Allow time for BlueZ to acknowledge discovery.
	Timer {
		id: scan

		property BT.BluetoothAdapter target: null
		readonly property bool canStart: !running && !root.discovering
		readonly property bool canStop: running && root.discovering
		interval: root.discovering ? 15000 : 3000
		onTriggered: finish()

		function begin() {
			target = root.adapter
			target.discovering = true
			restart()
		}

		function finish() {
			stop()
			if (target?.discovering)
				target.discovering = false
			target = null
		}
	}

	onShowingChanged: {
		if (!showing) {
			selectedDevice = null
			if (discovering) scan.finish()
		}
	}
	onAdapterChanged: scan.finish()
	onPoweredChanged: if (!powered) scan.finish()
	onDiscoveringChanged: if (!showing || !discovering) scan.finish()
	Component.onDestruction: scan.finish()

	function deviceName(device) {
		return device ? device.name || device.deviceName || device.address : ""
	}

	function batteryLevel(device) {
		return device?.connected && device.batteryAvailable ? Math.round(device.battery * 100) + "%" : ""
	}

	function pairingStatus(device) {
		if (device.bonded) return "Paired"
		return device.paired ? "Temporary pairing" : "Not paired"
	}

	readonly property var deviceIcons: ({
		"audio-headphones": "",
		"audio-headset": "󰋎",
		"audio-speakers": "󰓃",
		"computer": "",
		"input-gaming": "",
		"input-keyboard": "",
		"input-mouse": "󰍽",
		"phone": ""
	})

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
		checked: root.powered
		enabled: root.adapter?.state === BT.BluetoothAdapterState.Enabled
			|| root.adapter?.state === BT.BluetoothAdapterState.Disabled
		opacity: enabled ? 1 : 0.5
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
			enabled: bluetoothToggle.enabled
			anchors.fill: parent
			cursorShape: Qt.PointingHandCursor

			onClicked: root.adapter.enabled = !root.powered
		}
	}

	component MenuRow: ItemDelegate {
		id: row

		required property string symbol
		property string detail: ""
		property int symbolSize: 16
		property color symbolColor: Theme.secondaryTextColor

		width: parent.width
		verticalPadding: 6
		horizontalPadding: 10
		hoverEnabled: true
		opacity: enabled ? 1 : 0.55

		HoverHandler {
			cursorShape: Qt.PointingHandCursor
		}

		contentItem: RowLayout {
			spacing: 10

			Text {
				text: row.symbol
				font.pointSize: row.symbolSize
				color: row.symbolColor
				Layout.preferredWidth: 22
				horizontalAlignment: Text.AlignHCenter
			}
			ThemedText {
				text: row.text
				textFormat: Text.PlainText
				font.pointSize: Theme.fontHeaderSize
				color: Theme.textBrightColor
				Layout.fillWidth: true
				elide: Text.ElideRight
			}
			ThemedText {
				visible: text !== ""
				text: row.detail
				font.pointSize: Theme.fontTextSize
				color: Theme.secondaryTextColor
			}
		}

		background: Rectangle {
			radius: 10
			color: row.hovered || row.visualFocus ? Theme.secondaryBackgroundColor : "transparent"
		}
	}

	component DeviceSection: Column {
		id: section

		required property string title
		required property var devices

		width: parent.width
		visible: devices.length > 0

		ThemedText {
			text: section.title
			leftPadding: 10
			topPadding: 5
			font.pointSize: Theme.fontTextSize
			font.weight: 500
			color: Theme.secondaryTextColor
		}
		Repeater {
			model: ScriptModel { values: section.devices }
			delegate: MenuRow {
				required property BT.BluetoothDevice modelData

				symbol: root.deviceIcons[modelData?.icon] ?? ""
				text: root.deviceName(modelData)
				detail: {
					if (!modelData) return ""
					if (modelData.pairing) return "Pairing…"
					if (modelData.paired && !modelData.bonded) return "Temporary  "
					return root.batteryLevel(modelData) + "  "
				}
				onClicked: root.selectedDevice = modelData
			}
		}
	}

	component DevicePane: Flickable {
		id: pane

		default property alias rows: column.data

		anchors {
			top: bluetoothIcon.bottom
			bottom: footer.top
			left: root.left
			right: root.right
			margins: 10
		}
		clip: true
		boundsBehavior: Flickable.StopAtBounds
		contentHeight: column.height
		ScrollBar.vertical: ScrollBar { id: scrollBar }

		Column {
			id: column
			width: pane.width - scrollBar.implicitWidth
		}
	}

	DevicePane {
		id: deviceList
		visible: !root.selectedDevice

		DeviceSection {
			title: "Connected"
			devices: root.devices.filter(device => device.connected)
		}
		DeviceSection {
			title: "Paired"
			// BlueZ clears a temporary pairing when its connection closes.
			devices: root.devices.filter(device => !device.connected && device.bonded)
		}
		DeviceSection {
			title: "Other devices"
			devices: root.devices.filter(device => !device.connected && !device.bonded)
		}
	}

	DevicePane {
		id: deviceMenu

		readonly property BT.BluetoothDevice device: root.selectedDevice
		readonly property bool connected: device?.connected ?? false
		readonly property bool bonded: device?.bonded ?? false
		readonly property bool temporary: !bonded && (device?.paired ?? false)
		readonly property bool pairing: device?.pairing ?? false
		readonly property bool busy: device?.state === BT.BluetoothDeviceState.Connecting
			|| device?.state === BT.BluetoothDeviceState.Disconnecting
		readonly property bool canAct: !busy && !waitForScan.running && !checkPairing.running && !pairingMode.stage
		property bool requestedPair: false
		property bool connectedBeforePair: false
		property bool pairAfterConnect: false
		property bool pairFailed: false
		property string modeError: ""

		visible: device !== null
		onDeviceChanged: {
			pairingMode.finish()
			unpairConfirmation.stop()
			waitForScan.stop()
			checkPairing.stop()
			connectAfterPair.stop()
			requestedPair = false
			pairAfterConnect = false
			pairFailed = false
			modeError = ""
			contentY = 0
		}

		function startPairing() {
			if (!device || !canAct || pairing || bonded || device.blocked) return
			modeError = ""
			// A second press of Pair can recover headsets that need a link first.
			pairAfterConnect = !connected && (pairFailed || temporary)
			pairFailed = false
			// Only the explicit button press may change adapter settings.
			if (!root.adapter.pairable) pairingMode.begin()
			else requestPair()
		}

		function requestPair() {
			if (!device || bonded || pairing || busy || device.blocked) {
				pairAfterConnect = false
				pairingMode.finish()
				return
			}
			if (scan.canStop) {
				waitForScan.start()
				scan.finish()
				return
			}
			if (pairAfterConnect && !device.connected) {
				device.connect()
				return
			}
			pairAfterConnect = false
			if (temporary) {
				pairingMode.finish()
				return
			}
			connectedBeforePair = device.connected
			requestedPair = true
			device.pair()
		}

		function toggleConnection() {
			if (!device || pairing || busy) return
			connectAfterPair.stop()
			if (device.connected) {
				device.disconnect()
			} else if (bonded) {
				if (scan.canStop) scan.finish()
				modeError = ""
				device.connect()
			}
		}

		// The Pair reply and the Bonded property can arrive in either order.
		function finishPairing() {
			if (!requestedPair || pairing || !device) return
			if (!bonded) {
				checkPairing.restart()
				return
			}
			requestedPair = false
			if (!device.connected) connectAfterPair.connectDevice()
			else if (!connectedBeforePair) connectAfterPair.start()
		}

		onPairingChanged: finishPairing()
		onBusyChanged: {
			if (!busy && pairAfterConnect) checkPairing.restart()
		}
		onBondedChanged: {
			if (bonded) {
				pairingMode.finish()
				waitForScan.stop()
				checkPairing.stop()
				pairAfterConnect = false
				pairFailed = false
				finishPairing()
			} else {
				connectAfterPair.stop()
			}
		}

		// Pairing can briefly leave a link open without connecting audio.
		// Let it settle before deciding how to connect the device's profiles.
		Timer {
			id: connectAfterPair
			interval: 500
			onTriggered: connectDevice()

			function connectDevice() {
				const device = deviceMenu.device
				if (!device || !root.powered || !device.bonded || device.blocked
						|| device.pairing || deviceMenu.busy) return
				if (!device.connected) {
					device.connect()
					return
				}
				// Quickshell skips connect() on an open link. BlueZ Connect
				// can still start any missing profiles on that link.
				connectProfiles.exec(["gdbus", "call", "--system", "--dest", "org.bluez",
					"--object-path", device.dbusPath, "--method", "org.bluez.Device1.Connect"])
			}
		}

		Process { id: connectProfiles }

		// Quickshell sets adapter.pairable locally before BlueZ acknowledges
		// the write. Wait for D-Bus replies and bound the window in BlueZ
		// itself so that even an unexpected shell exit can't leave it open.
		Process {
			id: pairingMode

			property BT.BluetoothAdapter target: null
			property string stage: ""
			property bool closing: false
			property real oldTimeout: 0
			readonly property bool adjustTimeout: oldTimeout === 0 || oldTimeout > 30
			onTargetChanged: if (!target && !running) stage = ""

			function writeProperty(step, name, value) {
				stage = step
				exec(["gdbus", "call", "--system", "--timeout", "4", "--dest", "org.bluez",
					"--object-path", target.dbusPath, "--method", "org.freedesktop.DBus.Properties.Set",
					"org.bluez.Adapter1", name, "<" + value + ">"])
			}

			function begin() {
				target = root.adapter
				closing = false
				oldTimeout = target.pairableTimeout
				if (adjustTimeout) writeProperty("limit", "PairableTimeout", "uint32 30")
				else writeProperty("enable", "Pairable", "true")
			}

			function finish() {
				closing = true
				if (stage === "active" && target)
					writeProperty("disable", "Pairable", "false")
			}

			function complete(ok) {
				if (target && !ok && !closing) {
					deviceMenu.modeError = "Couldn’t enable pairing. Check BlueZ and gdbus."
					deviceMenu.pairAfterConnect = false
				}
				if (target && stage === "limit" && ok && !closing) {
					writeProperty("enable", "Pairable", "true")
					return
				}
				if (target && stage === "enable") {
					stage = "active"
					// Even a timed-out write may have reached BlueZ.
					if (closing || !ok) finish()
					else deviceMenu.requestPair()
					return
				}
				// Never remove the time limit if switching pairing off failed.
				if (target && stage !== "restore" && adjustTimeout && target.pairableTimeout === 30
						&& (stage === "disable" ? ok : !target.pairable)) {
					writeProperty("restore", "PairableTimeout", "uint32 " + oldTimeout)
					return
				}
				if (!ok && closing && target && deviceMenu.device?.adapter === target)
					deviceMenu.modeError = "Couldn’t restore Bluetooth settings. Check the adapter."
				target = null
				stage = ""
			}

			Component.onCompleted: exited.connect((code, status) => complete(code === 0 && status === 0))
			// A missing gdbus executable emits runningChanged but no exited.
			onRunningChanged: if (!running && stage && stage !== "active") complete(false)
		}

		// StopDiscovery is asynchronous. Another app can keep discovery
		// active, so don't wait indefinitely for the adapter to go idle.
		Timer {
			id: waitForScan
			readonly property bool scanning: root.discovering
			interval: 1000
			onScanningChanged: {
				if (!running || scanning) return
				stop()
				deviceMenu.requestPair()
			}
			onTriggered: deviceMenu.requestPair()
		}

		// A successful Pair reply and Paired=true can both precede Bonded.
		// Only a bond confirms success, including after the timer expires.
		Timer {
			id: checkPairing
			interval: 800
			onTriggered: {
				const viaConnection = deviceMenu.pairAfterConnect
				deviceMenu.pairAfterConnect = false
				if (!deviceMenu.device || deviceMenu.bonded || deviceMenu.pairing) return
				// Retry Pair even if the device refused the initial connection.
				if (viaConnection && !deviceMenu.temporary)
					deviceMenu.requestPair()
				else {
					pairingMode.finish()
					deviceMenu.requestedPair = false
					deviceMenu.pairFailed = true
				}
			}
		}

		Timer {
			id: unpairConfirmation
			interval: 4000
		}

		ThemedText {
			width: parent.width
			leftPadding: 10
			text: root.deviceName(deviceMenu.device)
			textFormat: Text.PlainText
			elide: Text.ElideRight
			font.pointSize: Theme.fontHeaderSize
			font.weight: 500
			color: Theme.textBrightColor
		}
		ThemedText {
			text: deviceMenu.device?.address ?? ""
			leftPadding: 10
			font.pointSize: Theme.fontTextSize
			color: Theme.secondaryTextColor
		}
		ThemedText {
			width: parent.width
			wrapMode: Text.WordWrap
			text: {
				const device = deviceMenu.device
				if (!device) return ""
				if (device.pairing) return "Pairing…"
				if (device.blocked) return "Blocked"
				if (waitForScan.running) return "Preparing to pair…"
				if (pairingMode.stage === "limit" || pairingMode.stage === "enable") return "Enabling pairing…"
				if (deviceMenu.busy) return BT.BluetoothDeviceState.toString(device.state) + "…"
				if (checkPairing.running) return "Checking pairing…"
				if (deviceMenu.temporary && device.connected) return "Connected · Temporary"
				const pairing = root.pairingStatus(device)
				if (!device.connected) return pairing
				const battery = root.batteryLevel(device)
				return "Connected · " + pairing + (battery ? " · " + battery : "")
			}
			leftPadding: 10
			bottomPadding: 6
			font.pointSize: Theme.fontTextSize
			color: Theme.secondaryTextColor
		}
		ThemedText {
			visible: text !== ""
			width: parent.width
			leftPadding: 10
			rightPadding: 10
			bottomPadding: 6
			wrapMode: Text.WordWrap
			font.pointSize: Theme.fontTextSize
			color: Theme.textBrightColor
			text: {
				if (deviceMenu.modeError) return deviceMenu.modeError
				if (deviceMenu.pairFailed) return deviceMenu.temporary
					? "Pairing was not saved for future connections."
					: "Pairing wasn’t saved. Check pairing mode and try again."
				return ""
			}
		}
		MenuRow {
			visible: !deviceMenu.pairing && !deviceMenu.device?.blocked
				&& (deviceMenu.connected || deviceMenu.bonded)
			enabled: deviceMenu.canAct
			text: deviceMenu.connected ? "Disconnect" : "Connect"
			symbol: deviceMenu.connected ? "" : ""
			onClicked: deviceMenu.toggleConnection()
		}
		MenuRow {
			visible: deviceMenu.device?.blocked ?? false
			text: "Unblock"
			symbol: ""
			onClicked: deviceMenu.device.blocked = false
		}
		MenuRow {
			visible: deviceMenu.bonded && !deviceMenu.pairing
			text: deviceMenu.device?.trusted ? "Untrust" : "Trust"
			symbol: ""
			onClicked: deviceMenu.device.trusted = !deviceMenu.device.trusted
		}
		MenuRow {
			visible: deviceMenu.pairing || (!deviceMenu.bonded && !deviceMenu.device?.blocked
				&& !(deviceMenu.temporary && deviceMenu.connected))
			enabled: deviceMenu.pairing || deviceMenu.canAct
			text: deviceMenu.pairing ? "Cancel pairing" : "Pair"
			symbol: deviceMenu.pairing ? "" : "+"
			onClicked: {
				if (deviceMenu.pairing) {
					deviceMenu.requestedPair = false
					deviceMenu.device.cancelPair()
					pairingMode.finish()
				} else {
					deviceMenu.startPairing()
				}
			}
		}
		MenuRow {
			visible: deviceMenu.bonded && !deviceMenu.pairing
			enabled: !deviceMenu.busy
			text: unpairConfirmation.running ? "Confirm unpair" : "Unpair"
			symbol: ""
			onClicked: {
				connectAfterPair.stop()
				if (unpairConfirmation.running) deviceMenu.device.forget()
				else unpairConfirmation.start()
			}
		}
	}

	ThemedText {
		anchors.centerIn: deviceList
		visible: root.devices.length === 0
		font.pointSize: Theme.fontTextSize
		color: Theme.secondaryTextColor
		text: {
			if (!root.adapter) return "No Bluetooth adapter"
			if (root.adapter.state === BT.BluetoothAdapterState.Blocked) return "Bluetooth is blocked"
			if (!root.powered) return "Bluetooth is off"
			return root.discovering ? "Searching for devices…" : "No devices found"
		}
	}

	MenuRow {
		id: footer

		anchors {
			left: root.left
			right: root.right
			bottom: root.bottom
			margins: 10
		}
		symbol: root.selectedDevice ? "" : ""
		symbolSize: 20
		symbolColor: Theme.textBrightColor
		verticalPadding: 0
		enabled: root.powered && (root.selectedDevice !== null || scan.canStart || scan.canStop)
		text: {
			if (root.selectedDevice) return "Back to devices"
			if (scan.canStart) return "Scan for devices"
			if (scan.canStop) return "Stop scanning"
			return root.discovering ? "Scanning…" : "Starting scan…"
		}
		onClicked: {
			if (root.selectedDevice) root.selectedDevice = null
			else if (scan.canStop) scan.finish()
			else scan.begin()
		}
	}
}
