//@ SPDX-FileCopyrightText: 2026-present roundedrectangle
//@ SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick 2.6
import Sailfish.Silica 1.0
import '../../tdlib'

RichBlockBase {
    id: root

    property var block

    readonly property var locationData: block ? block.location : null
    readonly property var caption: block ? block.caption : null

    width: parent ? parent.width : 0
    height: column.height

    Column {
        id: column
        width: parent.width
        spacing: Theme.paddingSmall

        Item {
            id: mapItem
            width: parent.width
            height: width * 0.66666666

            property string fileExtra

            onWidthChanged: updatePicture()
            onLocationDataChanged: updatePicture()

            function updatePicture() {
                if (!root.locationData) return
                fileExtra = 'richLocation:' + root.locationData.latitude + ':' + root.locationData.longitude
                            + ':' + Math.round(width) + ':' + Math.round(height)
                tdLibWrapper.getMapThumbnailFile(root.messageListItem ? root.messageListItem.myMessage.chat_id : 0,
                                                 root.locationData.latitude, root.locationData.longitude,
                                                 Math.round(width), Math.round(height), fileExtra)
            }

            Connections {
                target: tdLibWrapper
                onFileUpdated: {
                    if (fileInformation['@extra'] === mapItem.fileExtra) {
                        if (fileInformation.id !== image.file.fileId)
                            image.fileInformation = fileInformation
                    }
                }
            }

            TDLibImage {
                id: image
                anchors.fill: parent
                cache: false
                highlighted: root.messageListItem ? root.messageListItem.highlighted : false
            }

            MouseArea {
                anchors.fill: parent
                onClicked: if (root.locationData)
                               Qt.openUrlExternally('geo:' + root.locationData.latitude + ',' + root.locationData.longitude)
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
