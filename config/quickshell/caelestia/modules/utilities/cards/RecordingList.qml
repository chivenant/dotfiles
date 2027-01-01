pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import Caelestia.Config
import Caelestia.I18n
import Caelestia.Models
import qs.components
import qs.components.containers
import qs.components.controls
import qs.services
import qs.utils

ColumnLayout {
    id: root

    required property var props
    required property ScreenState screenState

    spacing: 0

    WrapperMouseArea {
        Layout.fillWidth: true

        cursorShape: Qt.PointingHandCursor
        onClicked: root.props.recordingListExpanded = !root.props.recordingListExpanded

        RowLayout {
            spacing: Tokens.spacing.medium

            MaterialIcon {
                Layout.alignment: Qt.AlignVCenter
                text: "list"
                fontStyle: Tokens.font.icon.large
            }

            StyledText {
                Layout.alignment: Qt.AlignVCenter
                Layout.fillWidth: true
                text: Tr.tr("Recordings")
                font: Tokens.font.body.medium
            }

            IconButton {
                icon: root.props.recordingListExpanded ? "unfold_less" : "unfold_more"
                type: IconButton.Text
                label.animate: true
                onClicked: root.props.recordingListExpanded = !root.props.recordingListExpanded
            }
        }
    }

    StyledListView {
        id: list

        model: FileSystemModel {
            path: Paths.recsdir
            nameFilters: ["recording_*.mp4", "Replay_*.mp4"]
            sortReverse: true
        }

        Layout.fillWidth: true
        Layout.rightMargin: -Tokens.spacing.small
        implicitHeight: (Tokens.font.body.large.pointSize + Tokens.padding.small) * (root.props.recordingListExpanded ? 10 : 3)
        clip: true

        StyledScrollBar.vertical: StyledScrollBar {
            flickable: list
        }

        delegate: ColumnLayout {
            id: recording

            required property FileSystemEntry modelData
            property string baseName
            readonly property Process blurJob: Recorder.blurJobs.find(job => job.path === modelData.path) ?? null
            property bool tracksOpen
            property var tracks: null // Not probed yet

            anchors.left: list.contentItem.left
            anchors.right: list.contentItem.right
            anchors.rightMargin: Tokens.spacing.small
            spacing: 0

            // Hide a blur's output while it's still being written
            visible: !Recorder.blurJobs.some(job => job.output === modelData.path)
            height: visible ? implicitHeight : 0

            Component.onCompleted: baseName = modelData.baseName

            Process {
                running: recording.tracksOpen && recording.tracks === null
                command: ["ffprobe", "-v", "error", "-select_streams", "a", "-show_entries", "stream_tags=handler_name", "-of", "csv=p=0", recording.modelData.path]
                stdout: StdioCollector {
                    // One line per audio stream. gsr-name-tracks sets handler_name (the only label blur keeps); SoundHandler is the muxer default
                    onStreamFinished: recording.tracks = text ? text.replace(/\n$/, "").split("\n").map((name, i) => name && name !== "SoundHandler" ? name : Tr.tr("Track %1").arg(i + 1)) : []
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Tokens.spacing.extraSmall

                StyledText {
                    Layout.fillWidth: true
                    Layout.rightMargin: Tokens.spacing.extraSmall
                    text: {
                        const time = recording.baseName;
                        const matches = time.match(/^recording_(\d{4})(\d{2})(\d{2})_(\d{2})-(\d{2})-(\d{2})(?:_(\w+))?/);
                        if (!matches)
                            return time;
                        const date = new Date(...matches.slice(1, 7));
                        date.setMonth(date.getMonth() - 1); // Woe (months start from 0)
                        const dateStr = date.toLocaleDateString(Qt.locale(), Locale.ShortFormat);
                        const timeStr = Tr.formatDateTime(date, Units.twelveHourClock ? "h:mm a" : "hh:mm");
                        // TRANSLATORS: %1 = date, %2 = time
                        const label = Tr.tr("Recording at %1 %2").arg(dateStr).arg(timeStr);
                        const tags = { blur: "Blurred", replay: "Replay" };
                        const tag = tags[matches[7]] ?? matches[7];
                        return tag ? `${tag} · ${label}` : label;
                    }
                    color: Colours.palette.m3onSurfaceVariant
                    elide: Text.ElideRight
                }

                IconButton {
                    icon: "graphic_eq"
                    type: IconButton.Text
                    isToggle: true
                    checked: recording.tracksOpen
                    onClicked: recording.tracksOpen = !recording.tracksOpen
                }

                IconButton {
                    icon: "play_arrow"
                    type: IconButton.Text
                    onClicked: {
                        root.screenState.utilities = false;
                        root.screenState.sidebar = false;
                        Quickshell.execDetached([...GlobalConfig.general.apps.playback, recording.modelData.path]);
                    }
                }

                IconButton {
                    icon: "folder"
                    type: IconButton.Text
                    onClicked: {
                        root.screenState.utilities = false;
                        root.screenState.sidebar = false;
                        Quickshell.execDetached([...GlobalConfig.general.apps.explorer, recording.modelData.path]);
                    }
                }

                IconButton {
                    icon: "blur_on"
                    type: IconButton.Text
                    disabled: recording.blurJob !== null
                    onClicked: Recorder.blur(recording.modelData.path)
                }

                IconButton {
                    icon: "delete_forever"
                    type: IconButton.Text
                    disabled: recording.blurJob !== null
                    label.color: Colours.palette.m3error
                    stateLayer.color: Colours.palette.m3error
                    onClicked: root.props.recordingConfirmDelete = recording.modelData.path
                }
            }

            RowLayout {
                Layout.fillWidth: true
                visible: recording.blurJob !== null
                spacing: Tokens.spacing.medium

                StyledProgressBar {
                    Layout.fillWidth: true
                    implicitHeight: Tokens.padding.small
                    indeterminate: !recording.blurJob?.progress
                    value: recording.blurJob?.progress ?? 0
                }

                StyledText {
                    text: `${Math.round((recording.blurJob?.progress ?? 0) * 100)}%`
                    color: Colours.palette.m3onSurfaceVariant
                    font: Tokens.font.mono.small
                }

                IconButton {
                    icon: "close"
                    type: IconButton.Text
                    onClicked: recording.blurJob.cancel()
                }
            }

            Flow {
                Layout.fillWidth: true
                Layout.bottomMargin: Tokens.spacing.small
                visible: recording.tracksOpen
                spacing: Tokens.spacing.extraSmall

                StyledText {
                    visible: !recording.tracks?.length
                    text: recording.tracks ? Tr.tr("No audio tracks") : Tr.tr("Loading tracks...")
                    color: Colours.palette.m3outline
                }

                Repeater {
                    model: recording.tracks ?? []

                    IconTextButton {
                        required property string modelData
                        required property int index

                        icon: "volume_up"
                        text: `${index + 1} · ${modelData}`
                        type: IconTextButton.Tonal
                        isRound: true
                        onClicked: {
                            root.screenState.utilities = false;
                            root.screenState.sidebar = false;
                            // mpv's --aid counts audio tracks from 1, in the same order ffprobe lists them
                            Quickshell.execDetached(["mpv", `--aid=${index + 1}`, recording.modelData.path]);
                        }
                    }
                }
            }
        }

        add: Transition {
            Anim {
                type: Anim.DefaultEffects
                property: "opacity"
                from: 0
                to: 1
            }
        }

        remove: Transition {
            Anim {
                type: Anim.DefaultEffects
                property: "opacity"
                to: 0
            }
        }

        displaced: Transition {
            Anim {
                type: Anim.DefaultEffects
                property: "opacity"
                to: 1
            }
            Anim {
                property: "y"
            }
        }

        Loader {
            asynchronous: true
            anchors.centerIn: parent

            opacity: list.count === 0 ? 1 : 0
            active: opacity > 0

            sourceComponent: ColumnLayout {
                spacing: Tokens.spacing.small

                MaterialIcon {
                    Layout.alignment: Qt.AlignHCenter
                    text: "scan_delete"
                    color: Colours.palette.m3outline
                    fontStyle: Tokens.font.icon.extraLarge

                    opacity: root.props.recordingListExpanded ? 1 : 0
                    scale: root.props.recordingListExpanded ? 1 : 0
                    Layout.preferredHeight: root.props.recordingListExpanded ? implicitHeight : 0

                    Behavior on opacity {
                        Anim {
                            type: Anim.DefaultEffects
                        }
                    }

                    Behavior on scale {
                        Anim {}
                    }

                    Behavior on Layout.preferredHeight {
                        Anim {}
                    }
                }

                RowLayout {
                    spacing: Tokens.spacing.medium

                    MaterialIcon {
                        Layout.alignment: Qt.AlignHCenter
                        text: "scan_delete"
                        color: Colours.palette.m3outline

                        opacity: !root.props.recordingListExpanded ? 1 : 0
                        scale: !root.props.recordingListExpanded ? 1 : 0
                        Layout.preferredWidth: !root.props.recordingListExpanded ? implicitWidth : 0

                        Behavior on opacity {
                            Anim {
                                type: Anim.DefaultEffects
                            }
                        }

                        Behavior on scale {
                            Anim {}
                        }

                        Behavior on Layout.preferredWidth {
                            Anim {}
                        }
                    }

                    StyledText {
                        text: Tr.tr("No recordings found")
                        color: Colours.palette.m3outline
                    }
                }
            }

            Behavior on opacity {
                Anim {
                    type: Anim.DefaultEffects
                }
            }
        }

        Behavior on implicitHeight {
            Anim {}
        }
    }
}
