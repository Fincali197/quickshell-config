import QtQuick

Rectangle {
    id: root

    property bool checked
    property color activeColor: Theme.secondaryForegroundColor
    property color inactiveColor: Theme.secondaryBackgroundColor
    property color thumbColor: Theme.foregroundColor
    property int padding: 3
    implicitHeight: 26
    implicitWidth: implicitHeight * 2 - padding*2

    radius: height / 2
    color: checked ? activeColor : inactiveColor
    clip: true

    Behavior on color {
        ColorAnimation {
            duration: 100
            easing.type: Easing.InOutQuad
        }
    }

    Rectangle {
        id: thumb

        width: root.height - root.padding * 2
        height: width
        radius: width / 2

        x: root.checked
            ? root.width - width - root.padding
            : root.padding

        anchors.verticalCenter: parent.verticalCenter
        color: root.thumbColor

        Behavior on x {
            NumberAnimation {
                duration: 100
                easing.type: Easing.OutQuad
            }
        }
    }

	// MouseArea {
	// 	id: mouseArea
	//
	// 	anchors.fill: parent
	// 	cursorShape: Qt.PointingHandCursor
	//
	// 	onClicked: root.checked = !root.checked
	// }
}
