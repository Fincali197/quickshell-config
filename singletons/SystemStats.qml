pragma Singleton

import Quickshell.Io
import Quickshell
import QtQuick
import Quickshell.Services.UPower

Singleton {
    id: root

	readonly property var battery: UPower.displayDevice
	readonly property var profile: PowerProfiles.profile


	property bool touchpadOn: IPC.touchpadOn
    property real memoryTotal: 1
    property real memoryFree: 0
    property real memoryUsage: 0
    property real cpuUsage: 0
    property real cpuMaxFreq: Number(fileCpuFreqMax.text()) ?? 0
    property real cpuFreq: 0
	property string performanceProfile: {
		switch (profile) {
			case PowerProfile.Balanced:
				return "Balanced";
			case PowerProfile.Performance:
				return "Performance";
			case PowerProfile.PowerSaver:
				return "Power Saver"
			default:
				return "What";
		}
	}
	property real batteryPercentage: battery.percentage
	property string batteryState: {
		switch (battery.state) {
			case UPowerDeviceState.Charging:
				return `Charging, ${formatTime(battery.timeToFull)}`;
			case UPowerDeviceState.Discharging:
				return `Discharging, ${formatTime(battery.timeToEmpty)}`;
			default:
				return "Not charging";
		}
	}

	function formatTime(seconds) {
		const totalMinutes = Math.ceil(seconds / 60);
		const hours = Math.floor(totalMinutes / 60);
		const minutes = totalMinutes % 60;

		return hours > 0 ? `${hours}h ${minutes}m` : `${minutes}m`;
	}

    property var previousCpuStats: null

    FileView {
        id: fileMemInfo
        path: "/proc/meminfo"
    }
    FileView {
        id: fileStat
        path: "/proc/stat"
    }
    FileView {
        id: fileCpuFreqLive
        path: "/sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq"
    }
    FileView {
        id: fileCpuFreqMax
        path: "/sys/devices/system/cpu/cpu0/cpufreq/cpuinfo_max_freq"
    }

    Timer {
        interval: 1000
        running: true
        repeat: true

        onTriggered: {
            fileMemInfo.reload();
            fileStat.reload();
            fileCpuFreqLive.reload();

            const textMemInfo = fileMemInfo.text();
            root.memoryTotal = Number(textMemInfo.match(/MemTotal: *(\d+)/)?.[1] ?? 1);
            root.memoryFree = Number(textMemInfo.match(/MemAvailable: *(\d+)/)?.[1] ?? 0);
            root.memoryUsage = 1 - root.memoryFree / root.memoryTotal;

            const textCpuFreqLive = fileCpuFreqLive.text();
            root.cpuFreq = Number(textCpuFreqLive);

            const textStat = fileStat.text();
            const cpuLine = textStat.match(/^cpu\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)/);
            if (cpuLine) {
                const stats = cpuLine.slice(1).map(Number);
                const total = stats.reduce((a, b) => a + b, 0);
                const idle = stats[3];

                if (root.previousCpuStats) {
                    const totalDiff = total - root.previousCpuStats.total;
                    const idleDiff = idle - root.previousCpuStats.idle;
                    root.cpuUsage = totalDiff > 0 ? (1 - idleDiff / totalDiff) : 0;
                }

                root.previousCpuStats = {
                    total,
                    idle
                };
            }
        }
    }
}
