//@ SPDX-FileCopyrightText: 2026-present roundedrectangle
//@ SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick 2.6
import Sailfish.Silica 1.0

RichBlockBase {
    id: root

    property var block

    readonly property var items: block && block.items ? block.items : []

    width: parent ? parent.width : 0
    height: column.height

    function romanNumeral(number) {
        if (number <= 0) return ''
        var map = [[1000, 'm'], [900, 'cm'], [500, 'd'], [400, 'cd'], [100, 'c'], [90, 'xc'],
                   [50, 'l'], [40, 'xl'], [10, 'x'], [9, 'ix'], [5, 'v'], [4, 'iv'], [1, 'i']]
        var result = ''
        for (var i = 0; i < map.length; i++) {
            while (number >= map[i][0]) {
                result += map[i][1]
                number -= map[i][0]
            }
        }
        return result
    }

    function letterFor(number) {
        if (number <= 0) return '?'
        if (number > 26) return String(number)
        return String.fromCharCode(96 + number)
    }

    function markerFor(item, index) {
        if (!item) return ''
        if (item.has_checkbox) return item.is_checked ? '\u2611' : '\u2610'
        if (item.label) return item.label // label as a string.

        var value = item.value && item.value > 0 ? item.value : index + 1
        switch (item.type) {
        case 'a': return letterFor(value) + '.'
        case 'A': return letterFor(value).toUpperCase() + '.'
        case 'i': return romanNumeral(value) + '.'
        case 'I': return romanNumeral(value).toUpperCase() + '.'
        case '1': return value + '.'
        default: return '\u2022'
        }
    }

    Column {
        id: column
        width: parent.width
        spacing: Theme.paddingSmall

        Repeater {
            model: root.items
            delegate: Row {
                id: listItemRow
                width: column.width
                spacing: Theme.paddingSmall

                Label {
                    id: markerLabel
                    width: Theme.itemSizeExtraSmall
                    text: root.markerFor(modelData, index)
                    font.pixelSize: Theme.fontSizeSmall
                    color: root.textColor
                    horizontalAlignment: Text.AlignRight
                    wrapMode: Text.NoWrap
                }

                Column {
                    id: itemColumn
                    width: listItemRow.width - markerLabel.width - listItemRow.spacing
                    spacing: Theme.paddingSmall

                    Repeater {
                        model: modelData.blocks ? modelData.blocks : []
                        delegate: RichBlock {
                            width: itemColumn.width
                            block: modelData
                            messageListItem: root.messageListItem
                            isRtl: root.isRtl
                        }
                    }
                }
            }
        }
    }
}
