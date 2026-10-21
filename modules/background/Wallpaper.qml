pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Caelestia.Config
import Caelestia.I18n
import Caelestia.Services
import qs.components
import qs.components.filedialog
import qs.components.widgets
import qs.services
import qs.utils

Item {
    id: root

    required property ShellScreen screen
    property bool completed
    readonly property real parallaxProgress: {
        const ws = Hypr.monitorFor(root.screen)?.activeWorkspace?.id ?? 1;
        const n = Math.max(2, Config.background.parallax.workspaces);
        return ((ws - 1) % n) / (n - 1);
    }

    Component.onCompleted: completed = true

    Loader {
        asynchronous: true
        anchors.fill: parent

        active: root.completed && !impl.source

        sourceComponent: StyledRect {
            color: Colours.palette.m3surfaceContainer

            Row {
                anchors.centerIn: parent
                spacing: Tokens.spacing.largeIncreased

                MaterialIcon {
                    text: "sentiment_stressed"
                    color: Colours.palette.m3onSurfaceVariant
                    fontStyle: Tokens.font.icon.builders.extraLarge.scale(5).build()
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Tokens.spacing.small

                    StyledText {
                        text: Tr.tr("Wallpaper missing?")
                        color: Colours.palette.m3onSurfaceVariant
                        font: Tokens.font.body.builders.large.size(28 * 2).weight(Font.Bold).build()
                    }

                    StyledRect {
                        implicitWidth: selectWallText.implicitWidth + Tokens.padding.extraLargeIncreased
                        implicitHeight: selectWallText.implicitHeight + Tokens.padding.small

                        radius: Tokens.rounding.full
                        color: Colours.palette.m3primary

                        FileDialog {
                            id: dialog

                            title: Tr.tr("Select a wallpaper")
                            filterLabel: Tr.tr("Image files")
                            filters: Images.validImageExtensions
                            onAccepted: path => Wallpapers.setWallpaper(path)
                        }

                        StateLayer {
                            radius: parent.radius
                            color: Colours.palette.m3onPrimary
                            onClicked: dialog.open()
                        }

                        StyledText {
                            id: selectWallText

                            anchors.centerIn: parent

                            text: Tr.tr("Set it now!")
                            color: Colours.palette.m3onPrimary
                            font: Tokens.font.body.large
                        }
                    }
                }
            }
        }
    }

    WallpaperImpl {
        id: impl

        width: root.width * (1 + (Config.background.parallax.enabled ? Config.background.parallax.amount : 0))
        height: root.height
        x: -(width - root.width) * root.parallaxProgress
        playing: {
            if (SessionManager.locked)
                return false;

            const mon = Hypr.monitorFor(root.screen);
            return !Hypr.hasFullscreenWindowOnWs(mon?.activeWorkspace) && !Hypr.hasFullscreenWindowOnWs(Hypr.specialWorkspaceFor(mon));
        }

        Behavior on x {
            Anim {}
        }
    }
}
