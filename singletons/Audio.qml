pragma Singleton
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
	id: root

    property PwNode defaultSink: Pipewire.defaultAudioSink
    property PwNode defaultSource: Pipewire.defaultAudioSource
	property var nodes: Pipewire.nodes
	property alias sinks: filteredSinks
	property alias sources: filteredSources
    property real defaultSinkVolume: defaultSink?.audio.volume ?? 0
    property real defaultSourceVolume: defaultSource?.audio.volume ?? 0

	ScriptModel {
		id: filteredSinks

		values: root.nodes.values.filter(
			node => !node.isStream && node.isSink && node.audio
		)
	}
	ScriptModel {
		id: filteredSources

		values: root.nodes.values.filter(
			node => !node.isStream && !node.isSink && node.audio
		)
	}

    function setSinkVolume(volume) {
        defaultSink.audio.volume = volume;
    }
    function setSourceVolume(volume) {
        defaultSource.audio.volume = volume;
    }
	function setDefaultSink(sink) {
		Pipewire.preferredDefaultAudioSink = sink;
	}
	function setDefaultSource(source) {
		Pipewire.preferredDefaultAudioSource = source;
	}

    PwObjectTracker {
        objects: [root.defaultSink, root.defaultSource]
    }
}
