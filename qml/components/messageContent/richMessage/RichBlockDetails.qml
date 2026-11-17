//@ SPDX-FileCopyrightText: 2026-present roundedrectangle
//@ SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick 2.6
import Sailfish.Silica 1.0

RichBlockBase {
    id: root

    property var block
    property bool expanded: false

    width: parent ? parent.width : 0
    height: column.height

    Component.onCompleted: {
        if (block && block.is_open)
            expanded = true
    }

    Column {
        id: column
        width: parent.width
        spacing: Theme.paddingSmall

        MouseArea {
            width: parent.width
            height: headerRow.height
            onClicked: root.expanded = !root.expanded

            Row {
                id: headerRow
                width: parent.width
                spacing: Theme.paddingSmall

                Label {
                    id: toggleLabel
                    width: Theme.fontSizeSmall
                    text: root.expanded ? '\u25be' : '\u25b8'
                    font.pixelSize: Theme.fontSizeSmall
                    color: Theme.highlightColor
                    anchors.verticalCenter: parent.verticalCenter
                }

                RichBlockText {
                    width: headerRow.width - toggleLabel.width - headerRow.spacing
                    messageListItem: root.messageListItem
                    isRtl: root.isRtl
                    richTextData: root.block.header
                    fontWeight: Font.Bold
                }
            }
        }

        Column {
            id: detailsColumn
            width: parent.width
            spacing: Theme.paddingSmall
            visible: root.expanded

            Repeater {
                model: root.expanded && root.block.blocks ? root.block.blocks : []
                delegate: RichBlock {
                    width: detailsColumn.width
                    block: modelData
                    messageListItem: root.messageListItem
                    isRtl: root.isRtl
                }
            }
        }
    }
}
