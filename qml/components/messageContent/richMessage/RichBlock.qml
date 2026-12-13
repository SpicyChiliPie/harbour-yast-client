//@ SPDX-FileCopyrightText: 2026-present roundedrectangle
//@ SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick 2.6
import Sailfish.Silica 1.0

RichBlockBase {
    id: blockItem

    property var block

    readonly property string blockType: block ? block['@type'] : ''

    width: parent ? parent.width : 0
    height: loader.height

    Loader {
        id: loader
        width: parent.width
        height: item ? item.height : 0
        sourceComponent: {
            switch (blockItem.blockType) {
            case 'pageBlockParagraph': return paragraphComponent
            case 'pageBlockSectionHeading': return sectionHeadingComponent
            case 'pageBlockPreformatted': return preformattedComponent
            case 'pageBlockFooter': return footerComponent
            case 'pageBlockKicker': return kickerComponent
            case 'pageBlockHeader': return headerComponent
            case 'pageBlockSubheader': return subheaderComponent
            case 'pageBlockDivider': return dividerComponent
            case 'pageBlockMathematicalExpression': return mathComponent
            case 'pageBlockThinking': return thinkingComponent
            case 'pageBlockAnchor': return anchorComponent
            case 'pageBlockBlockQuote':
            case 'pageBlockPullQuote':
            case 'pageBlockExpandableBlockQuote': return quoteComponent
            case 'pageBlockList': return listComponent
            case 'pageBlockDetails': return detailsComponent
            case 'pageBlockTable': return tableComponent
            case 'pageBlockPhoto':
            case 'pageBlockVideo':
            case 'pageBlockAnimation':
            case 'pageBlockAudio':
            case 'pageBlockVoiceNote':
            case 'pageBlockDocument': return mediaComponent
            case 'pageBlockMap': return mapComponent
            case 'pageBlockCollage':
            case 'pageBlockSlideshow': return collageComponent
            case 'pageBlockButtonRow': return buttonsComponent
            default: return unsupportedComponent
            }
        }
    }

    Component {
        id: paragraphComponent
        RichBlockText {
            messageListItem: blockItem.messageListItem
            isRtl: blockItem.isRtl
            richTextData: blockItem.block.text
        }
    }

    Component {
        id: sectionHeadingComponent
        RichBlockText {
            messageListItem: blockItem.messageListItem
            isRtl: blockItem.isRtl
            richTextData: blockItem.block.text
            fontWeight: Font.Bold
            fontSize: {
                // 1 is the largest, 6 is the smallest
                switch (blockItem.block.size || 2) {
                case 1: return Theme.fontSizeLarge
                case 2: return Theme.fontSizeMedium
                case 3: return Theme.fontSizeSmall
                default: return Theme.fontSizeExtraSmall
                }
            }
        }
    }

    Component {
        id: preformattedComponent
        RichBlockText {
            messageListItem: blockItem.messageListItem
            isRtl: blockItem.isRtl
            richTextData: blockItem.block.text
            monospace: true
            fontSize: Theme.fontSizeExtraSmall
        }
    }

    Component {
        id: footerComponent
        RichBlockText {
            messageListItem: blockItem.messageListItem
            isRtl: blockItem.isRtl
            richTextData: blockItem.block.footer
            fontSize: Theme.fontSizeTiny
            color: Theme.secondaryColor
        }
    }

    Component {
        id: kickerComponent
        RichBlockText {
            messageListItem: blockItem.messageListItem
            isRtl: blockItem.isRtl
            richTextData: blockItem.block.kicker
            fontSize: Theme.fontSizeExtraSmall
            fontWeight: Font.Bold
            color: Theme.secondaryColor
        }
    }

    Component {
        id: headerComponent
        RichBlockText {
            messageListItem: blockItem.messageListItem
            isRtl: blockItem.isRtl
            richTextData: blockItem.block.header
            fontSize: Theme.fontSizeMedium
            fontWeight: Font.Bold
        }
    }

    Component {
        id: subheaderComponent
        RichBlockText {
            messageListItem: blockItem.messageListItem
            isRtl: blockItem.isRtl
            richTextData: blockItem.block.subheader
            fontSize: Theme.fontSizeSmall
            fontWeight: Font.Bold
        }
    }

    Component {
        id: dividerComponent
        Item {
            width: parent.width
            height: Theme.paddingMedium
            Rectangle {
                width: parent.width
                height: 1
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.rgba(Theme.primaryColor, 0.2)
            }
        }
    }

    Component {
        id: mathComponent
        RichBlockText {
            messageListItem: blockItem.messageListItem
            isRtl: blockItem.isRtl
            richTextData: ({ '@type': 'richTextPlain', 'text': blockItem.block.expression || '' })
            monospace: true
            fontSize: Theme.fontSizeExtraSmall
            color: Theme.secondaryColor
        }
    }

    Component {
        id: thinkingComponent
        Row {
            width: parent.width
            spacing: Theme.paddingSmall

            BusyIndicator {
                id: thinkingIndicator
                size: BusyIndicatorSize.Small
                running: true
                anchors.verticalCenter: parent.verticalCenter
            }

            RichBlockText {
                width: parent.width - thinkingIndicator.width - Theme.paddingSmall
                messageListItem: blockItem.messageListItem
                isRtl: blockItem.isRtl
                richTextData: blockItem.block.text
                italic: true
                color: Theme.secondaryColor
            }
        }
    }

    Component {
        id: anchorComponent
        Item {
            width: parent.width
            height: 0
        }
    }

    Component {
        id: quoteComponent
        RichBlockLazy {
            source: 'RichBlockQuote.qml'
            width: parent.width
            block: blockItem.block
            messageListItem: blockItem.messageListItem
            isRtl: blockItem.isRtl
        }
    }

    Component {
        id: listComponent
        RichBlockLazy {
            source: 'RichBlockList.qml'
            width: parent.width
            block: blockItem.block
            messageListItem: blockItem.messageListItem
            isRtl: blockItem.isRtl
        }
    }

    Component {
        id: detailsComponent
        RichBlockLazy {
            source: 'RichBlockDetails.qml'
            width: parent.width
            block: blockItem.block
            messageListItem: blockItem.messageListItem
            isRtl: blockItem.isRtl
        }
    }

    Component {
        id: tableComponent
        RichBlockTable {
            width: parent.width
            block: blockItem.block
            messageListItem: blockItem.messageListItem
            isRtl: blockItem.isRtl
        }
    }

    Component {
        id: mediaComponent
        RichBlockMedia {
            width: parent.width
            block: blockItem.block
            messageListItem: blockItem.messageListItem
            isRtl: blockItem.isRtl
        }
    }

    Component {
        id: mapComponent
        RichBlockMap {
            width: parent.width
            block: blockItem.block
            messageListItem: blockItem.messageListItem
            isRtl: blockItem.isRtl
        }
    }

    Component {
        id: collageComponent
        RichBlockCollage {
            width: parent.width
            block: blockItem.block
            messageListItem: blockItem.messageListItem
            isRtl: blockItem.isRtl
        }
    }

    Component {
        id: buttonsComponent
        RichBlockButtons {
            width: parent.width
            block: blockItem.block
            messageListItem: blockItem.messageListItem
            isRtl: blockItem.isRtl
        }
    }

    Component {
        id: unsupportedComponent
        Item {
            width: parent.width
            height: unsupportedLabel.height

            Label {
                id: unsupportedLabel
                width: parent.width
                text: qsTr("This block isn't supported", "Unsupported rich message block")
                font.pixelSize: Theme.fontSizeExtraSmall
                font.italic: true
                color: Theme.secondaryColor
                wrapMode: Text.Wrap
                horizontalAlignment: blockItem.textHorizontalAlignment
            }
        }
    }
}
