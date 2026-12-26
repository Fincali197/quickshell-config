
pragma Singleton

import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property string device: "intel_backlight"

    property real currentBrightness: 50
    property int pendingBrightness: -1
    property int lastSentBrightness: -1

    Process {
        id: getBrightness
        running: true
        command: ["brightnessctl", "-d", root.device, "-e", "-m"]

        stdout: StdioCollector {
            onStreamFinished: {
                const fields = this.text.trim().split(",");
                const value = parseInt(fields[3], 10);

                if (isNaN(value))
                    return;

                root.currentBrightness = value;
                root.pendingBrightness = value;
                root.lastSentBrightness = value;
            }
        }
    }

    Process {
        id: setBrightness

        onRunningChanged: {
            if (!running)
                root.apply_brightness();
        }
    }

    function apply_brightness() {
        if (setBrightness.running ||
            pendingBrightness === lastSentBrightness ||
            pendingBrightness < 0)
            return;

        const value = pendingBrightness;
        lastSentBrightness = value;

        setBrightness.exec([
            "brightnessctl", "-q", "-e",
            "-d", root.device,
            "s", `${value}%`
        ]);
    }

    function change_brightness(value) {
        const brightness = Math.max(20,
            Math.min(100, Math.round(value / 5) * 5));

        if (brightness === pendingBrightness)
            return;

        currentBrightness = brightness;
        pendingBrightness = brightness;
        apply_brightness();
    }

    function update_brightness() {
        if (!getBrightness.running)
            getBrightness.running = true;
    }

	function increase_brightness() {
		change_brightness(Math.min(Math.max(currentBrightness + 5, lastSentBrightness + 5), 100))
	}
	function decrease_brightness() {
		change_brightness(Math.max(lastSentBrightness > 0 ? lastSentBrightness - 5 : currentBrightness - 5, 20))
	}
}
