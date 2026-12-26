pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick
import qs.singletons

Singleton {
    id: root

    property alias overlayOpen: persist.overlayOpen
	property alias touchpadOn: persist.touchpadOn

    PersistentProperties {
        id: persist
        reloadableId: "overlayOpenHandler"
        property bool overlayOpen: false
		property bool touchpadOn: true
    }

    IpcHandler {
        target: "overlay"

        function toggleOverlay(): void {
            root.overlayOpen = !root.overlayOpen;
        }
    }
    IpcHandler {
        target: "touchpad"

        function toggleTouchpad(): void {
            root.touchpadOn = !root.touchpadOn;
        }
		function touchpadOn(): void {
			root.touchpadOn = true
		}
		function touchpadOff(): void {
			root.touchpadOn = false
		}
    }
	IpcHandler {
		target: "brightness"

		function update(): void {
			BrightnessUtil.update_brightness()
		}

		function increase(): void {
			BrightnessUtil.increase_brightness()
		}
		function decrease(): void {
			BrightnessUtil.decrease_brightness()
		}
	}
}
