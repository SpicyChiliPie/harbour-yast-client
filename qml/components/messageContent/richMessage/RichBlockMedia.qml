//@ SPDX-FileCopyrightText: 2026-present roundedrectangle
//@ SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick 2.6
import Sailfish.Silica 1.0
import QtMultimedia 5.6
import '../../tdlib'
import '../../../js/functions.js' as Functions

RichBlockBase {
    id: root

    property var block

    readonly property string mediaType: block ? block['@type'] : ''
    readonly property var caption: block ? block.caption : null

    width: parent ? parent.width : 0
    height: column.height

    function photoAspectRatio(photo) {
        var sizes = photo && photo.sizes ? photo.sizes : []
        if (!sizes.length) return 1.5
        var size = sizes[sizes.length - 1]
        if (!size || !size.height) return 1.5
        return size.width / size.height
    }

    Column {
        id: column
        width: parent.width
        spacing: Theme.paddingSmall

        Loader {
            id: mediaLoader
            width: parent.width
            height: item ? item.height : 0
            active: {
                switch (root.mediaType) {
                case 'pageBlockPhoto': return !!root.block.photo
                case 'pageBlockVideo': return !!root.block.video
                case 'pageBlockAnimation': return !!root.block.animation
                case 'pageBlockAudio': return !!root.block.audio
                case 'pageBlockVoiceNote': return !!root.block.voice_note
                case 'pageBlockDocument': return !!root.block.document
                default: return false
                }
            }
            sourceComponent: {
                switch (root.mediaType) {
                case 'pageBlockPhoto': return photoComponent
                case 'pageBlockVideo': return videoComponent
                case 'pageBlockAnimation': return animationComponent
                case 'pageBlockAudio': return audioComponent
                case 'pageBlockVoiceNote': return voiceNoteComponent
                case 'pageBlockDocument': return documentComponent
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

    Component {
        id: photoComponent
        Item {
            width: mediaLoader.width
            height: Math.max(Theme.itemSizeExtraSmall, Math.min(width * 0.66666666, width / root.photoAspectRatio(root.block.photo)))

            TDLibPhoto {
                anchors.fill: parent
                photo: root.block.photo
                highlighted: root.messageListItem ? root.messageListItem.highlighted : false
            }
        }
    }

    Component {
        id: videoComponent
        Item {
            width: mediaLoader.width
            height: Functions.getVideoHeight(width, root.block.video)

            TDLibVideo {
                id: video
                anchors.fill: parent
                messageContent: ({ 'video': root.block.video })
                autoLoad: false
            }

            Rectangle {
                anchors.centerIn: parent
                width: Theme.itemSizeMedium
                height: width
                radius: width / 2
                color: Theme.rgba('black', 0.5)
                visible: !video.isPlaying
                Icon {
                    anchors.centerIn: parent
                    source: 'image://theme/icon-l-play?white'
                    highlighted: playMouseArea.pressed
                }
            }

            MouseArea {
                id: playMouseArea
                anchors.fill: parent
                onClicked: video.toggle()
            }
        }
    }

    Component {
        id: animationComponent
        Item {
            width: mediaLoader.width
            height: Functions.getVideoHeight(width, root.block.animation)

            TDLibVideo {
                id: animation
                anchors.fill: parent
                messageContent: ({ '@type': 'messageAnimation', 'animation': root.block.animation })
                autoLoad: false
                muted: true
                onStopped: if (status === MediaPlayer.EndOfMedia) play()
            }

            MouseArea {
                anchors.fill: parent
                onClicked: animation.toggle()
            }
        }
    }

    Component {
        id: audioComponent
        RichBlockAudio {
            width: mediaLoader.width
            messageListItem: root.messageListItem
            audioData: root.block.audio
        }
    }

    Component {
        id: voiceNoteComponent
        RichBlockAudio {
            width: mediaLoader.width
            messageListItem: root.messageListItem
            audioData: root.block.voice_note
            isVoiceNote: true
        }
    }

    Component {
        id: documentComponent
        RichBlockDocument {
            width: mediaLoader.width
            messageListItem: root.messageListItem
            documentData: root.block.document
        }
    }
}
