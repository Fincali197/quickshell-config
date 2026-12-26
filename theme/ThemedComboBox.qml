import QtQuick
import QtQuick.Controls

ComboBox {
    id: root

	// model: []
	// onActivated: function() {}
	font.pointSize: Theme.fontHeaderSize

	property bool popupCoverBox: true
	property int popupMargin: 10

	background: Rectangle {
		radius: 10
		color: Theme.secondaryBackgroundColor
		border.width: 0
	}

    contentItem: ThemedText {
        text: root.displayText
		font.pointSize: Theme.fontHeaderSize
		color: Theme.textBrightColor
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
		padding: 10
    }

    indicator: ThemedText {
        x: root.width - width - 12
        y: (root.height - height) / 2

        text: ""
        font.pixelSize: 20
		color: "#FFFFFF"
        // color: control.enabled ? "#475569" : "#9ca3af"
    }

    delegate: ItemDelegate {
        id: option

        required property var model
        required property int index

        width: root.popup.availableWidth

        text: option.model[root.textRole]
        highlighted: root.highlightedIndex === option.index
        hoverEnabled: true

        contentItem: ThemedText {
            text: option.text
			font.pointSize: Theme.fontHeaderSize
            color: option.hovered ? Theme.secondaryTextColor : Theme.textBrightColor
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        background: Rectangle {
			color: "transparent"
        }
    }

	popup: Popup {
		width: root.width
		y: popupCoverBox ? 0 : root.height + root.popupMargin

		padding: 0

        contentItem: ListView {
            id: optionList

            clip: true
            implicitHeight: contentHeight
			width: parent.width

            model: root.popup.visible
                   ? root.delegateModel : null

            currentIndex: root.highlightedIndex
            highlightMoveDuration: 0

            // ScrollIndicator.vertical: ScrollIndicator {}
        }

		background: Rectangle {
			radius: 10
			color: Theme.secondaryBackgroundColor
			border.width: 0
		}
	}
}
