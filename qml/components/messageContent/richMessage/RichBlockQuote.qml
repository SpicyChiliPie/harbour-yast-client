//@ SPDX-FileCopyrightText: 2026-present roundedrectangle
//@ SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick 2.6
import Sailfish.Silica 1.0
import '../../tdlib'

RichBlockBase {
    id: root

    property var block
    property bool expanded: false

    readonly property string quoteType: block ? block['@type'] : ''
    readonly property bool isBlockQuote: quoteType === 'pageBlockBlockQuote'
    readonly property bool isPullQuote: quoteType === 'pageBlockPullQuote'
    readonly property bool isExpandable: quoteType === 'pageBlockExpandableBlockQuote'

    width: parent ? parent.width : 0
    height: column.height

    Column {
        id: column
        width: parent.width
        spacing: Theme.paddingSmall

        // Regular block quote with nested blocks
        Row {
            id: blockQuoteRow
            width: parent.width
            spacing: Theme.paddingSmall
            visible: root.isBlockQuote

            Rectangle {
                width: 3
                height: blockQuoteBlocks.height
                color: Theme.rgba(Theme.highlightColor, 0.6)
            }

            Column {
                id: blockQuoteBlocks
                width: blockQuoteRow.width - 3 - blockQuoteRow.spacing
                spacing: Theme.paddingSmall

                Repeater {
                    model: root.isBlockQuote && root.block.blocks ? root.block.blocks : []
                    delegate: RichBlock {
                        width: blockQuoteBlocks.width
                        block: modelData
                        messageListItem: root.messageListItem
                        isRtl: root.isRtl
                    }
                }
            }
        }

        // Pull quote
        RichBlockText {
            width: parent.width
            visible: root.isPullQuote
            messageListItem: root.messageListItem
            isRtl: root.isRtl
            richTextData: root.block.text
            italic: true
            fontWeight: Font.Bold
        }

        // Expandable block quote
        Item {
            width: parent.width
            height: root.isExpandable ? expandableColumn.height : 0
            visible: root.isExpandable

            Column {
                id: expandableColumn
                width: parent.width
                spacing: Theme.paddingSmall

                Text {
                    id: expandableText
                    width: parent.width

                    TDLibRichText {
                        id: expandableRichText
                        richText: root.block.text
                        emojiSize: expandableText.font.pixelSize
                        linkColor: Theme.highlightColor
                        spoilerColor: Theme.highlightBackgroundColor
                    }

                    text: expandableRichText.text
                    font.pixelSize: Theme.fontSizeSmall
                    color: root.textColor
                    wrapMode: Text.Wrap
                    textFormat: expandableRichText.textFormat
                    linkColor: Theme.highlightColor
                    horizontalAlignment: root.textHorizontalAlignment
                    maximumLineCount: root.expanded ? 100000 : 6
                    elide: root.expanded ? Text.ElideNone : Text.ElideRight
                    onLinkActivated: if (!expandableRichText.openTextUrl(link)) messagesView.handleLink(link)
                }

                Label {
                    width: parent.width
                    text: root.expanded ? qsTr("Show less") : qsTr("Show more")
                    font.pixelSize: Theme.fontSizeExtraSmall
                    color: Theme.highlightColor
                    horizontalAlignment: root.textHorizontalAlignment

                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.expanded = !root.expanded
                    }
                }
            }
        }

        // Credit
        RichBlockText {
            width: parent.width
            visible: !!(root.block.credit && root.block.credit['@type'])
            messageListItem: root.messageListItem
            isRtl: root.isRtl
            richTextData: root.block.credit
            fontSize: Theme.fontSizeExtraSmall
            italic: true
            color: Theme.secondaryColor
        }
    }
}
