//@ SPDX-FileCopyrightText: 2026-present roundedrectangle
//@ SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick 2.6
import Sailfish.Silica 1.0
import QtMultimedia 5.6
import '..'
import '../../tdlib'
import '../../../js/twemoji.js' as Emoji

MessageContentFileInfoBase {
    id: contentItem

    property var audioData
    property bool isVoiceNote: false

    highlighted: messageListItem ? messageListItem.highlighted : false

    fileInformation: audioData ? (isVoiceNote ? audioData.voice : audioData.audio) : null
    thumbnail: !isVoiceNote && audioData ? audioData.album_cover_thumbnail : null
    minithumbnail: !isVoiceNote && audioData ? audioData.album_cover_minithumbnail : null

    primaryText: isVoiceNote
                 ? qsTr("Voice message")
                 : Emoji.emojify(audioData ? (audioData.performer || '') : '', primaryLabel.font.pixelSize)
    secondaryText: isVoiceNote
                   ? ''
                   : Emoji.emojify(audioData ? (audioData.title || '') : '', secondaryLabel.font.pixelSize)
    tertiaryLabel.visible: duration > 0
    tertiaryText: Format.formatDuration(duration > 0 ? duration : (audioPlayer.duration / 1000), Formatter.DurationShort)

    property int duration: audioData ? (audioData.duration || 0) : 0

    readonly property alias audioPlayer: audioPlayer

    function toggle() {
        if (!file.isDownloadingCompleted && !file.isDownloadingActive) {
            file.load()
            audioPlayer.autoPlay = true
        } else if (file.isDownloadingActive) {
            audioPlayer.autoPlay = false
            file.cancel()
        } else if (file.isDownloadingCompleted) {
            if (audioPlayer.playbackState === Audio.PlayingState)
                audioPlayer.pause()
            else
                audioPlayer.play()
        }
    }

    leftButton {
        icon.source: audioPlayer.playbackState === Audio.PlayingState || (file.isDownloadingActive && audioPlayer.autoPlay)
                     ? 'image://theme/icon-m-pause'
                     : 'image://theme/icon-m-play'
        onClicked: toggle()
    }

    Audio {
        id: audioPlayer
        source: file.isDownloadingCompleted ? file.path : ''
        autoPlay: false
    }

    Slider {
        id: slider
        width: parent.width
        anchors {
            left: parent.left
            leftMargin: -Screen.width / 16
            right: parent.right
            rightMargin: -Screen.width / 16
            top: primaryItem.bottom
            topMargin: -height / 3
        }
        minimumValue: 0
        maximumValue: audioPlayer.duration ? audioPlayer.duration : 0.1
        stepSize: 1
        enabled: audioPlayer.seekable
        visible: file.isDownloadingCompleted && (audioPlayer.playbackState === Audio.PlayingState || audioPlayer.playbackState === Audio.PausedState)
        opacity: visible ? 1.0 : 0.0
        Behavior on opacity { FadeAnimator {} }
        height: visible ? implicitHeight : 0
        Behavior on height { NumberAnimation { duration: 200 } }

        highlighted: contentItem.highlighted || down
        onReleased: {
            audioPlayer.seek(Math.floor(sliderValue))
            audioPlayer.play()
        }
    }
}
