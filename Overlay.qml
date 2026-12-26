import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.theme
import qs.widgets
import qs.singletons

PanelWindow {

	visible: IPC.overlayOpen

  	anchors {
    	top: true
		bottom: true
    	left: true
    	right: true
  	}
	exclusionMode: ExclusionMode.Ignore

	WlrLayershell.layer: WlrLayer.Overlay

	color: "#A0000000"

  	implicitHeight: 30

	Clock {
		id: clock
		anchors {
			top: parent.top
			left: parent.left
			topMargin: Theme.topMargin
			leftMargin: Theme.leftMargin
		}
	}
	System {
		id: system
		anchors {
			top: clock.top
			left: clock.right
			leftMargin: Theme.overlayMargin
		}
	}
	Volume {
		id: volume
		anchors {
			top: clock.top
			left: system.right
			leftMargin: Theme.overlayMargin
			right: brightness.left
			rightMargin: Theme.overlayMargin
		}
	}
	Microphone {
		anchors {
			top: volume.bottom
			topMargin: Theme.overlayMargin
			left: system.right
			leftMargin: Theme.overlayMargin
			right: brightness.left
			rightMargin: Theme.overlayMargin
		}
	}
	Brightness {
		id: brightness
		anchors {
			top: notification.top
			right: notification.left
			rightMargin: Theme.overlayMargin
		}
	}

	NotificationPanel {
		id: notification
		anchors {
			top: parent.top
			topMargin: Theme.topMargin
			right: parent.right
			rightMargin: Theme.rightMargin
			bottom: parent.bottom
			bottomMargin: Theme.bottomMargin
		}
	}

	Bluetooth {
		id: bluetooth
		anchors {
			right: notification.left
			rightMargin: Theme.overlayMargin
			top: brightness.bottom
			topMargin: Theme.overlayMargin
			bottom: workspaces.top
			bottomMargin: Theme.overlayMargin
		}
	}

	Wifi {
		id: wifi
		anchors {
			right: bluetooth.left
			rightMargin: Theme.overlayMargin
			top: brightness.bottom
			topMargin: Theme.overlayMargin
			bottom: workspaces.top
			bottomMargin: Theme.overlayMargin
		}
	}

	Calendar {
		id: calendar
		anchors {
			top: brightness.bottom
			topMargin: Theme.overlayMargin
			left: clock.left
			right: wifi.left
			rightMargin: Theme.overlayMargin
			bottom: workspaces.top
			bottomMargin: Theme.overlayMargin
		}
	}

	Workspaces {
		id: workspaces
		anchors {
			bottom: parent.bottom
			bottomMargin: Theme.bottomMargin
			left: parent.left
			leftMargin: Theme.leftMargin
		}
	}
}
