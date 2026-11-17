//@ SPDX-FileCopyrightText: 2026-present roundedrectangle
//@ SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick 2.6
import Sailfish.Silica 1.0
import '..'
import '../../tdlib'
import '../../../js/twemoji.js' as Emoji

MessageContentFileInfoBase {
    id: contentItem

    property var documentData

    highlighted: messageListItem ? messageListItem.highlighted : false

    fileInformation: documentData ? documentData.document : null

    primaryText: Emoji.emojify(documentData ? (documentData.file_name || '') : '', primaryLabel.font.pixelSize)

    minithumbnail: documentData ? documentData.minithumbnail : null
    thumbnail: documentData ? documentData.thumbnail : null

    leftButton {
        icon.source: documentData ? Theme.iconForMimeType(documentData.mime_type) : ''
        onClicked: {
            if (!file.isDownloadingActive)
                file.load()
            else
                file.cancel()
        }
    }

    function save() {
        if (file.isDownloadingCompleted)
            tdLibWrapper.copyFileToDownloads(file.fileId, file.path, true)
    }

    states: [
        State {
            when: file.isDownloadingCompleted
            PropertyChanges {
                target: primaryLabel
                color: (contentItem.highlighted || openMouseArea.pressed) ? primaryLabel.palette.highlightColor : primaryLabel.palette.primaryColor
            }
            PropertyChanges {
                target: secondaryLabel
                color: (contentItem.highlighted || openMouseArea.pressed) ? secondaryLabel.palette.secondaryHighlightColor : secondaryLabel.palette.secondaryColor
            }
            PropertyChanges {
                target: tertiaryLabel
                color: (contentItem.highlighted || openMouseArea.pressed) ? tertiaryLabel.palette.secondaryHighlightColor : tertiaryLabel.palette.secondaryColor
            }
            PropertyChanges {
                target: leftButton
                highlighted: contentItem.highlighted || openMouseArea.pressed
            }
        }
    ]

    MouseArea {
        id: openMouseArea
        enabled: file.isDownloadingCompleted
        visible: enabled
        anchors {
            fill: primaryItem
            rightMargin: copyButton.width
        }
        onClicked: save()
    }
}
