//@ SPDX-FileCopyrightText: 2026-present roundedrectangle
//@ SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick 2.6
import Sailfish.Silica 1.0
import 'richMessage'

MessageContentBase {
    id: contentItem

    width: parent ? parent.width : 0
    height: blocksColumn.height

    readonly property var richMessageContent: rawMessage && rawMessage.content ? rawMessage.content.message : null
    readonly property bool isRtl: !!(richMessage && richMessage.is_rtl)

    property var fullRichMessage

    readonly property var richMessage: richMessageContent && richMessageContent.is_full
                                      ? richMessageContent
                                      : (fullRichMessage || richMessageContent)

    onRichMessageContentChanged: {
        fullRichMessage = undefined
        fetchFullMessage()
    }

    function fullMessageExtra() {
        if (!rawMessage) return ''
        return 'getFullRichMessage:' + rawMessage.chat_id + ':' + rawMessage.id
    }

    function fetchFullMessage() {
        if (!richMessageContent || richMessageContent.is_full || !rawMessage) return
        tdLibWrapper.getFullRichMessage(rawMessage.chat_id, rawMessage.id, fullMessageExtra())
    }

    Connections {
        target: tdLibWrapper

        onRichMessageReceived: {
            if (extra === contentItem.fullMessageExtra())
                contentItem.fullRichMessage = richMessage
        }
    }

    Column {
        id: blocksColumn
        width: parent.width
        spacing: Theme.paddingSmall

        Repeater {
            model: contentItem.richMessage && contentItem.richMessage.blocks ? contentItem.richMessage.blocks : []

            delegate: RichBlock {
                width: blocksColumn.width
                block: modelData
                messageListItem: contentItem.messageListItem
                isRtl: contentItem.isRtl
            }
        }
    }
}
