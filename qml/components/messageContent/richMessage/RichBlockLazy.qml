//@ SPDX-FileCopyrightText: 2026-present roundedrectangle
//@ SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick 2.6

// Loads a block type that contains nested RichBlock items by file name instead of by type.
// This is needed to avoid a circular type dependency (RichBlock -> RichBlockQuote -> RichBlock),
// which makes asynchronous component loading hang forever.
Loader {
    property var block
    property var messageListItem
    property bool isRtl: false

    height: item ? item.height : 0

    onLoaded: {
        item.width = Qt.binding(function() { return width })
        item.block = Qt.binding(function() { return block })
        item.messageListItem = Qt.binding(function() { return messageListItem })
        item.isRtl = Qt.binding(function() { return isRtl })
    }
}
