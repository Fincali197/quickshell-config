pragma Singleton

import Quickshell
import QtQuick

Singleton {
    id: root

	readonly property bool minimal: false

    readonly property string backgroundColor: minimal ? "#FF000000" : "#FF202020"
    readonly property string textColor: minimal ? "#FF909090" : "#FFa0a0a0"
    readonly property string secondaryBackgroundColor: minimal ? "#FF202020" : "#FF404040"
    readonly property string secondaryColor: textColor
    readonly property string borderColor: minimal ? "#FF202020" : "#FF353535"

    readonly property string font: "Google Sans"
    readonly property real fontSize: 12

    readonly property int height: 30

    readonly property int textPadding: 15

    readonly property int bottomMargin: minimal ? 0 : 10
    readonly property int topMargin: minimal ? 0 : 10
    readonly property int rightMargin: minimal ? 0 : 10
    readonly property int leftMargin: minimal ? 0 : 10

	readonly property int barWidgetGap: minimal ? 0 : 10

    readonly property int borderWidth: minimal ? 0 : 1
    readonly property int borderRadius: minimal ? 0 : 10

    readonly property int panelBorderWidth: 3

    property int dockWidth: 500
}
