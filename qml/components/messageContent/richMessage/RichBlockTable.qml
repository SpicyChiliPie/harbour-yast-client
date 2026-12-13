//@ SPDX-FileCopyrightText: 2026-present roundedrectangle
//@ SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick 2.6
import QtQuick.Layouts 1.1
import Sailfish.Silica 1.0

RichBlockBase {
    id: root

    property var block

    readonly property var cells: block && block.cells ? block.cells : []
    readonly property var flatCells: buildFlatCells()
    readonly property int cellPadding: block && block.is_compact ? Theme.paddingSmall / 2 : Theme.paddingSmall

    width: parent ? parent.width : 0
    height: contentColumn.height

    function buildFlatCells() {
        var rows = cells || []
        var occupied = ({})
        var result = []

        for (var r = 0; r < rows.length; r++) {
            var c = 0
            for (var i = 0; i < rows[r].length; i++) {
                var cell = rows[r][i]
                if (!cell || !cell.text) continue // invisible cell

                while (occupied[r + ':' + c]) c++

                var colspan = Math.max(1, cell.colspan || 1)
                var rowspan = Math.max(1, cell.rowspan || 1)

                for (var rowOffset = 0; rowOffset < rowspan; rowOffset++) {
                    for (var columnOffset = 0; columnOffset < colspan; columnOffset++)
                        occupied[(r + rowOffset) + ':' + (c + columnOffset)] = true
                }

                result.push({ 'row': r, 'column': c, 'colspan': colspan, 'rowspan': rowspan, 'cell': cell })
                c += colspan
            }
        }

        return result
    }

    function cellHorizontalAlignment(cell) {
        if (!cell || !cell.align)
            return root.textHorizontalAlignment
        switch (cell.align['@type']) {
        case 'pageBlockHorizontalAlignmentCenter': return Text.AlignHCenter
        case 'pageBlockHorizontalAlignmentRight': return Text.AlignRight
        default: return Text.AlignLeft
        }
    }

    function cellVerticalOffset(cell, cellHeight, contentHeight, padding) {
        if (!cell || !cell.valign)
            return padding
        switch (cell.valign['@type']) {
        case 'pageBlockVerticalAlignmentMiddle': return Math.max(padding, (cellHeight - contentHeight) / 2)
        case 'pageBlockVerticalAlignmentBottom': return Math.max(padding, cellHeight - contentHeight - padding)
        default: return padding
        }
    }

    Column {
        id: contentColumn
        width: parent.width
        spacing: Theme.paddingSmall

        GridLayout {
            width: parent.width
            columnSpacing: 0
            rowSpacing: 0

            Repeater {
                model: root.flatCells
                delegate: Rectangle {
                    id: cellRectangle

                    readonly property var cellData: modelData.cell
                    readonly property int rowIndex: modelData.row

                    Layout.row: modelData.row
                    Layout.column: modelData.column
                    Layout.rowSpan: modelData.rowspan
                    Layout.columnSpan: modelData.colspan
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.preferredWidth: 1
                    Layout.preferredHeight: cellText.height + root.cellPadding * 2

                    color: {
                        if (cellData.is_header)
                            return Theme.rgba(Theme.highlightColor, 0.08)
                        if (root.block.is_striped && rowIndex % 2 === 1)
                            return Theme.rgba(Theme.primaryColor, 0.05)
                        return 'transparent'
                    }
                    border.width: root.block.is_bordered ? 1 : 0
                    border.color: Theme.rgba(Theme.primaryColor, 0.2)

                    RichBlockText {
                        id: cellText
                        x: root.cellPadding
                        y: root.cellVerticalOffset(cellRectangle.cellData, cellRectangle.height, height, root.cellPadding)
                        width: cellRectangle.width - root.cellPadding * 2
                        richTextData: cellRectangle.cellData.text
                        messageListItem: root.messageListItem
                        isRtl: root.isRtl
                        horizontalAlignment: root.cellHorizontalAlignment(cellRectangle.cellData)
                        fontSize: Theme.fontSizeExtraSmall
                        fontWeight: cellRectangle.cellData.is_header ? Font.Bold : Font.Normal
                    }
                }
            }
        }

        RichBlockText {
            width: parent.width
            visible: !!(root.block.caption && root.block.caption['@type'])
            messageListItem: root.messageListItem
            isRtl: root.isRtl
            richTextData: root.block.caption
            fontSize: Theme.fontSizeExtraSmall
            color: Theme.secondaryColor
        }
    }
}
