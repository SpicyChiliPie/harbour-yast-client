//@ SPDX-FileCopyrightText: 2026-present roundedrectangle
//@ SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick 2.6
import Sailfish.Silica 1.0

RichBlockBase {
    id: root

    property var block

    readonly property var buttons: block && block.buttons ? block.buttons : []

    width: parent ? parent.width : 0
    height: buttonsRow.height

    function activate(button) {
        if (!button || !button.type) return
        var message = messageListItem ? messageListItem.myMessage : null
        if (!message) return

        switch (button.type['@type']) {
        case 'inlineKeyboardButtonTypeCallback':
            tdLibWrapper.getCallbackQueryAnswer(message.chat_id, message.id, { 'data': button.type.data, '@type': 'callbackQueryPayloadData' })
            break
        case 'inlineKeyboardButtonTypeCallbackGame':
            tdLibWrapper.getCallbackQueryAnswer(message.chat_id, message.id, {
                                                    'game_short_name': message.content && message.content.game ? message.content.game.short_name : '',
                                                    '@type': 'callbackQueryPayloadGame'
                                                })
            break
        case 'inlineKeyboardButtonTypeUrl':
            messagesView.getInternalLinkType(button.type.url)
            break
        case 'inlineKeyboardButtonTypeLoginUrl':
            tdLibWrapper.getLoginUrlInfo(message.chat_id, message.id, button.type.id, button.type.url)
            break
        case 'inlineKeyboardButtonTypeSwitchInline':
            if (button.type.in_current_chat)
                chatPage.setMessageText('@' + userInformation.usernames.editable_username + ' ' + (button.type.query || ''))
            else
                pageStack.push(Qt.resolvedUrl('../../../pages/ChatSelectionPage.qml'), {
                                   payload: {
                                       neededPermissions: ['can_send_other_messages'],
                                       text: '@' + userInformation.usernames.editable_username + ' ' + (button.type.query || '')
                                   },
                                   state: 'fillTextArea'
                               })
            break
        case 'inlineKeyboardButtonTypeUser':
            tdLibWrapper.createPrivateChat(button.type.user_id, 'openDirectly')
            break
        case 'inlineKeyboardButtonTypeCopyText':
            Clipboard.text = button.type.text
            break
        }
    }

    Row {
        id: buttonsRow
        width: parent.width
        spacing: Theme.paddingSmall

        Repeater {
            model: root.buttons

            delegate: Rectangle {
                id: buttonRectangle

                readonly property int buttonCount: Math.max(1, root.buttons.length)
                readonly property bool isPrimary: modelData.style && modelData.style['@type'] === 'buttonStylePrimary'

                width: (buttonsRow.width - buttonsRow.spacing * (buttonCount - 1)) / buttonCount
                height: Theme.itemSizeSmall
                radius: Theme.paddingSmall
                color: isPrimary ? Theme.rgba(Theme.highlightColor, 0.25) : Theme.rgba(Theme.primaryColor, 0.1)
                border.width: 1
                border.color: Theme.rgba(Theme.highlightColor, 0.5)

                Label {
                    anchors.centerIn: parent
                    width: parent.width - Theme.paddingMedium
                    text: utilities.getRichTextPlain(modelData.text)
                    font.pixelSize: Theme.fontSizeExtraSmall
                    color: Theme.highlightColor
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    maximumLineCount: 1
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: root.activate(modelData)
                }
            }
        }
    }
}
