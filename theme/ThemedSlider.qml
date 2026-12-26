import QtQuick
import QtQuick.Controls.Basic

Slider {
    id: control

    property int sliderWidth
	property int sliderThickness
	property int handleHeight: 20
    property bool roundedHandle: false
	property color backgroundColor
	property color handleColor
	property color foregroundColor
	topPadding: 3
	bottomPadding: 3
    leftPadding: 3
    rightPadding: 3

    background: Rectangle {
		x: control.horizontal ? control.leftPadding : (control.leftPadding + control.availableWidth / 2 - width / 2)
        y: control.horizontal ? control.topPadding + control.availableHeight / 2 - height / 2 : control.topPadding
        implicitWidth: control.horizontal ? control.sliderWidth : control.sliderThickness
        implicitHeight: control.horizontal ? control.sliderThickness : control.sliderWidth
        width: control.horizontal ? control.availableWidth : implicitWidth
        height: control.horizontal ? implicitHeight : control.availableHeight
        radius: 2
		color: control.backgroundColor

        Rectangle {
			y: control.horizontal ? 0 : control.visualPosition * parent.height
			width: control.horizontal ? control.visualPosition * parent.width : parent.width
            height: control.horizontal ? parent.height : (parent.height - control.visualPosition * parent.height)
            color: control.foregroundColor
            radius: 2
        }
    }

    handle: Rectangle {
		x: control.horizontal ? (control.leftPadding + control.visualPosition * (control.availableWidth - width)) : (control.leftPadding + control.availableWidth / 2 - width / 2)
        y: control.horizontal ? (control.topPadding + control.availableHeight / 2 - height / 2) : (control.topPadding + control.visualPosition * (control.availableHeight - height))
        implicitWidth: control.horizontal ? (control.roundedHandle ? control.handleHeight : 5) : control.handleHeight
        implicitHeight: control.horizontal ? control.handleHeight : (control.roundedHandle ? control.handleHeight : 5)
        radius: control.roundedHandle ? control.handleHeight : 2
		color: control.handleColor
		border.width: 0
    }
}
