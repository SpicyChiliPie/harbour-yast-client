//@ SPDX-FileCopyrightText: 2026-present roundedrectangle
//@ SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick 2.6
import Sailfish.Silica 1.0
import '../../tdlib'

RichBlockBase {
    id: root

    property var block

    readonly property bool isSlideshow: !!block && block['@type'] === 'pageBlockSlideshow'
    readonly property var mediaBlocks: block && block.blocks ? block.blocks : []
    readonly property var caption: block ? block.caption : null
    readonly property int tileSpacing: Theme.paddingSmall
    readonly property int gridColumns: mediaBlocks.length > 1 ? 2 : 1

    width: parent ? parent.width : 0
    height: column.height

    Column {
        id: column
        width: parent.width
        spacing: Theme.paddingSmall

        ListView {
            id: slideshowView
            width: parent.width
            height: root.isSlideshow ? width * 0.66666666 : 0
            visible: root.isSlideshow
            orientation: ListView.Horizontal
            snapMode: ListView.SnapOneItem
            boundsBehavior: Flickable.StopAtBounds
            clip: true
            model: root.isSlideshow ? root.mediaBlocks : []

            delegate: Item {
                id: slideshowItem
                width: slideshowView.width
                height: slideshowView.height

                readonly property var mediaBlock: modelData
                readonly property string tileType: mediaBlock ? mediaBlock['@type'] : ''

                TDLibPhoto {
                    anchors.fill: parent
                    visible: slideshowItem.tileType === 'pageBlockPhoto'
                    photo: slideshowItem.tileType === 'pageBlockPhoto' ? slideshowItem.mediaBlock.photo : null
                }

                TDLibVideo {
                    anchors.fill: parent
                    visible: slideshowItem.tileType === 'pageBlockVideo' || slideshowItem.tileType === 'pageBlockAnimation'
                    messageContent: slideshowItem.tileType === 'pageBlockVideo'
                                    ? ({ 'video': slideshowItem.mediaBlock.video })
                                    : ({ '@type': 'messageAnimation', 'animation': slideshowItem.mediaBlock.animation })
                    autoLoad: false
                }
            }
        }

        Label {
            width: parent.width
            height: visible ? implicitHeight : 0
            visible: root.isSlideshow && slideshowView.count > 1
            text: (slideshowView.currentIndex + 1) + ' / ' + slideshowView.count
            font.pixelSize: Theme.fontSizeExtraSmall
            color: Theme.secondaryColor
            horizontalAlignment: root.textHorizontalAlignment
        }

        Grid {
            id: grid
            width: parent.width
            height: root.isSlideshow ? 0 : childrenRect.height
            visible: !root.isSlideshow
            columns: root.gridColumns
            spacing: root.tileSpacing

            Repeater {
                model: !root.isSlideshow ? root.mediaBlocks : []

                delegate: Item {
                    id: collageTile

                    readonly property var mediaBlock: modelData
                    readonly property string tileType: mediaBlock ? mediaBlock['@type'] : ''

                    width: (grid.width - (grid.columns - 1) * root.tileSpacing) / grid.columns
                    height: width * 0.66666666

                    TDLibPhoto {
                        anchors.fill: parent
                        visible: collageTile.tileType === 'pageBlockPhoto'
                        photo: collageTile.tileType === 'pageBlockPhoto' ? collageTile.mediaBlock.photo : null
                    }

                    TDLibVideo {
                        anchors.fill: parent
                        visible: collageTile.tileType === 'pageBlockVideo' || collageTile.tileType === 'pageBlockAnimation'
                        messageContent: collageTile.tileType === 'pageBlockVideo'
                                        ? ({ 'video': collageTile.mediaBlock.video })
                                        : ({ '@type': 'messageAnimation', 'animation': collageTile.mediaBlock.animation })
                        autoLoad: false
                    }
                }
            }
        }

        RichBlockText {
            width: parent.width
            visible: hasText
            messageListItem: root.messageListItem
            isRtl: root.isRtl
            richTextData: root.caption ? root.caption.text : null
        }

        RichBlockText {
            width: parent.width
            visible: !!(root.caption && root.caption.credit && root.caption.credit['@type'])
            messageListItem: root.messageListItem
            isRtl: root.isRtl
            richTextData: root.caption ? root.caption.credit : null
            fontSize: Theme.fontSizeExtraSmall
            italic: true
            color: Theme.secondaryColor
        }
    }
}
