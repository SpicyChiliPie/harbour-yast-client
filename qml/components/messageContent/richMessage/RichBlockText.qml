//@ SPDX-FileCopyrightText: 2026-present roundedrectangle
//@ SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick 2.6
import Sailfish.Silica 1.0
import '../../tdlib'

RichBlockBase {
    id: root

    property var richTextData
    property real fontSize: Theme.fontSizeSmall
    property int fontWeight: Font.Normal
    property bool italic: false
    property bool monospace: false
    property color color: textColor
    property int horizontalAlignment: textHorizontalAlignment

    width: parent ? parent.width : 0
    height: label.height

    readonly property bool hasText: label.text.length > 0

    Text {
        id: label
        width: parent.width

        TDLibRichText {
            id: richText
            richText: root.richTextData
            emojiSize: label.font.pixelSize
            linkColor: Theme.highlightColor
            spoilerColor: Theme.highlightBackgroundColor
        }

        text: richText.text
        font.pixelSize: root.fontSize
        font.weight: root.fontWeight
        font.italic: root.italic
        font.family: root.monospace ? "monospace" : Theme.fontFamily
        color: root.color
        wrapMode: Text.Wrap
        textFormat: richText.textFormat
        linkColor: Theme.highlightColor
        horizontalAlignment: root.horizontalAlignment
        height: label.text.length > 0 ? implicitHeight : 0
        onLinkActivated: if (!richText.openTextUrl(link)) messagesView.handleLink(link)
    }
}
