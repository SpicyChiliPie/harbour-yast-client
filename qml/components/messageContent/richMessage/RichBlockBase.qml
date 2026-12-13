//@ SPDX-FileCopyrightText: 2026-present roundedrectangle
//@ SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick 2.6
import Sailfish.Silica 1.0

Item {
    id: root

    property var messageListItem
    property bool isRtl: false

    readonly property color textColor: messageListItem ? messageListItem.textColor : Theme.primaryColor
    readonly property int textHorizontalAlignment: isRtl ? Text.AlignRight : Text.AlignLeft
}
