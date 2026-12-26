pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import qs.theme

ThemedRect {
	id: root

	implicitWidth: 560
	implicitHeight: 340

	SystemClock {
		id: clock
		precision: SystemClock.Hours
	}

	readonly property date today: clock.date
	readonly property int currentMonth: today.getMonth()
	readonly property int highlightedDay: year === today.getFullYear() && month === currentMonth
		? today.getDate() : 0
	readonly property bool showing: visible && (Window.window?.visible ?? false)
	readonly property bool compact: width < 440 || height < 250
	readonly property int inset: compact ? 10 : 20

	property int month: currentMonth
	property int year: today.getFullYear()

	onShowingChanged: {
		if (showing) showToday()
		else yearField.focus = false
	}
	onCurrentMonthChanged: showToday()
	onYearChanged: yearField.text = String(year)

	function showToday() {
		year = today.getFullYear()
		month = currentMonth
	}

	function moveMonth(step) {
		const next = month + step
		if ((next < 0 && year === 1) || (next > 11 && year === 9999)) return
		if (next < 0) year--
		if (next > 11) year++
		month = (next + 12) % 12
	}

	// UTC avoids daylight-saving changes. setUTCFullYear keeps years 1–99 literal.
	function monthDate(offset, day) {
		const date = new Date(0)
		date.setUTCFullYear(year, month + offset, day)
		return date
	}

	readonly property int mondayOffset: (monthDate(0, 1).getUTCDay() + 6) % 7
	readonly property int daysInMonth: monthDate(1, 0).getUTCDate()
	readonly property int weeks: Math.ceil((mondayOffset + daysInMonth) / 7)

	// Let the panel receive the click that begins editing, then release the keyboard.
	Binding {
		target: root.QsWindow.window as PanelWindow
		property: "focusable"
		when: target !== null && root.showing && (yearField.hovered || yearField.focus)
		value: true
	}

	// Commit edits even when the user clicks a non-focusable part of the overlay.
	TapHandler {
		parent: root.Window.window?.contentItem ?? root
		enabled: yearField.focus
		onPressedChanged: {
			if (pressed && !yearField.contains(yearField.mapFromItem(parent, point.position)))
				yearField.focus = false
		}
	}

	component CalendarButton: ToolButton {
		id: button
		implicitWidth: Math.max(header.height, label.implicitWidth + 12)
		implicitHeight: header.height
		hoverEnabled: true
		opacity: enabled ? 1 : 0.35

		HoverHandler {
			cursorShape: Qt.PointingHandCursor
		}

		contentItem: ThemedText {
			id: label
			text: button.text
			horizontalAlignment: Text.AlignHCenter
			verticalAlignment: Text.AlignVCenter
			font.pointSize: root.compact ? 10 : Theme.fontTextSize
			font.weight: 500
			color: button.hovered || button.visualFocus ? Theme.textBrightColor : Theme.foregroundColor
		}
		background: Rectangle {
			radius: 10
			color: button.hovered || button.visualFocus ? Theme.secondaryBackgroundColor : "transparent"
		}
	}

	RowLayout {
		id: header
		anchors {
			top: parent.top
			left: parent.left
			right: parent.right
			margins: root.inset
			topMargin: root.compact ? 6 : 12
		}
		height: root.compact ? 28 : 38
		spacing: root.compact ? 2 : 6

		Text {
			visible: !root.compact
			text: ""
			font.pointSize: 19
			color: Theme.textBrightColor
			Layout.rightMargin: 4
		}
		ThemedText {
			text: Qt.locale().standaloneMonthName(root.month, root.compact ? Locale.ShortFormat : Locale.LongFormat)
			font.pointSize: root.compact ? Theme.fontHeaderSize : 18
			font.weight: 500
			color: Theme.textBrightColor
			elide: Text.ElideRight
			Layout.fillWidth: true
			Layout.maximumWidth: Math.ceil(implicitWidth)
			Layout.minimumWidth: 0
		}
		TextField {
			id: yearField

			Layout.preferredWidth: yearMetrics.width + 16
			Layout.preferredHeight: header.height
			padding: 0
			horizontalAlignment: TextInput.AlignHCenter
			verticalAlignment: TextInput.AlignVCenter
			font.family: Theme.font
			font.pointSize: root.compact ? Theme.fontHeaderSize : 18
			color: Theme.foregroundColor
			selectionColor: Theme.foregroundColor
			selectedTextColor: Theme.backgroundColor
			Accessible.name: "Year"

			maximumLength: 4
			inputMethodHints: Qt.ImhDigitsOnly
			validator: RegularExpressionValidator { regularExpression: /[0-9]{0,4}/ }
			hoverEnabled: true
			selectByMouse: true
			Component.onCompleted: text = String(root.year)
			onFocusChanged: {
				if (focus) {
					selectAll()
				} else {
					if (Number(text) > 0) root.year = Number(text)
					text = String(root.year)
				}
			}
			onAccepted: focus = false
			Keys.onEscapePressed: {
				text = String(root.year)
				focus = false
			}

			TextMetrics {
				id: yearMetrics
				font: yearField.font
				text: "8888"
			}
			background: Rectangle {
				radius: 8
				color: yearField.hovered || yearField.focus ? Theme.secondaryBackgroundColor : "transparent"
				border.color: yearField.focus ? Theme.foregroundColor : "transparent"
			}
		}
		Item { Layout.fillWidth: true }
		CalendarButton {
			text: ""
			Accessible.name: "Previous month"
			enabled: root.year > 1 || root.month > 0
			onClicked: root.moveMonth(-1)
		}
		CalendarButton {
			text: "Today"
			visible: root.width >= 270
			onClicked: root.showToday()
		}
		CalendarButton {
			text: ""
			Accessible.name: "Next month"
			enabled: root.year < 9999 || root.month < 11
			onClicked: root.moveMonth(1)
		}
	}

	Grid {
		id: grid
		anchors {
			top: header.bottom
			bottom: parent.bottom
			left: parent.left
			right: parent.right
			margins: root.inset
			topMargin: root.compact ? 2 : 6
		}

		columns: 7
		layoutDirection: Qt.LeftToRight
		readonly property real cellWidth: Math.max(1, width / 7)
		readonly property real cellHeight: Math.max(1, height / (root.weeks + 1))

		Repeater {
			model: 7
			ThemedText {
				required property int index
				width: grid.cellWidth
				height: grid.cellHeight
				text: Qt.locale().dayName((index + 1) % 7, Locale.ShortFormat)
				color: Theme.foregroundColor
				font.pointSize: Math.max(7, Math.min(Theme.fontTextSize, grid.cellHeight * 0.46, grid.cellWidth * 0.29))
				font.weight: 500
				verticalAlignment: Text.AlignVCenter
				horizontalAlignment: Text.AlignHCenter
			}
		}

		Repeater {
			model: root.weeks * 7
			Item {
				id: cell
				required property int index
				readonly property int day: index - root.mondayOffset + 1
				readonly property bool isToday: day > 0 && day === root.highlightedDay

				width: grid.cellWidth
				height: grid.cellHeight

				Rectangle {
					anchors.centerIn: parent
					visible: cell.isToday
					width: Math.max(0, Math.min(42, cell.width - 2, cell.height - 2))
					height: width
					radius: width / 2
					color: Theme.foregroundColor
				}
				ThemedText {
					anchors.centerIn: parent
					text: cell.day > 0 && cell.day <= root.daysInMonth ? String(cell.day) : ""
					font.pointSize: Math.max(7, Math.min(Theme.fontHeaderSize, grid.cellHeight * 0.45, grid.cellWidth * 0.34))
					font.weight: cell.isToday ? 700 : 400
					color: cell.isToday ? Theme.backgroundColor : Theme.textBrightColor
				}
			}
		}
	}
}
