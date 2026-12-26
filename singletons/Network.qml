pragma Singleton
import Quickshell
import Quickshell.Networking

Singleton {
	id: root

	property bool wifiEnabled: Networking.wifiEnabled
	property var devices: Networking.devices
	readonly property var wifiDevice: devices.values.find(
		device => device.type === DeviceType.Wifi
	) ?? null
	property var wifiNetworks: wifiDevice ? wifiDevice.networks : null

	// onWifiDeviceChanged: {
	// 	if (wifiDevice)
	// 		root.wifiScan()
	// }

	function wifiOn() {
		Networking.wifiEnabled = true
	}
	function wifiOff() {
		Networking.wifiEnabled = false
	}
	function wifiToggle() {
		Networking.wifiEnabled = !Networking.wifiEnabled
	}

	function wifiScan() {
		if (!wifiDevice.scannerEnabled)
			wifiDevice.scannerEnabled = true
	}
	function wifiScanToggle() {
		wifiDevice.scannerEnabled = !wifiDevice.scannerEnabled
	}

	function stringConnectionState(state) {
		switch (state) {
			case ConnectionState.Disconnecting:
				return "Disconnecting";
			case ConnectionState.Connected:
				return "Connected";
			case ConnectionState.Disconnected:
				return "Disconnected";
			case ConnectionState.Unknown:
				return "Unknown";
			case ConnectionState.Connecting:
				return "Connecting";
		}
	}
	function notDisconnected(state): bool {
		if (state === ConnectionState.Disconnected || state === ConnectionState.Unknown) {
			return false
		} else {
			return true
		}
	}

	function strengthIcon(strength) {
		if (strength < 0.25) {
			return "󰢿"
		} else if (strength < 0.5) {
			return "󰢼"
		} else if (strength < 0.75) {
			return "󰢽"
		} else {
			return "󰢾"
		}
	}

	function securityIcon(security) {
		if (security === WifiSecurityType.Open) {
			return ""
		} else {
			return ""
		}
	}
}
