pragma Singleton

import QtQuick
import Quickshell
import Caelestia.Config
import Caelestia.Models
import Caelestia.Scheme
import qs.utils

Singleton {
    id: root

    readonly property list<FileSystemEntry> entries: Paths.videowallsdir ? [...Wallpapers.model.entries, ...videoModel.entries] : Wallpapers.model.entries

    function baseDirFor(w: FileSystemEntry): string {
        const videoDir = Paths.videowallsdir;
        if (videoDir && (w.parentDir === videoDir || w.parentDir.startsWith(`${videoDir}/`)))
            return videoDir;
        return LibConfig.wallpapersDir;
    }

    function isTopLevel(w: FileSystemEntry): bool {
        return w.parentDir === baseDirFor(w);
    }

    function categoryFor(w: FileSystemEntry): string {
        const rel = w.parentDir.slice(baseDirFor(w).length + 1);
        const idx = rel.indexOf("/");
        return idx === -1 ? rel : rel.slice(0, idx);
    }

    FileSystemModel {
        id: videoModel

        recursive: true
        path: Paths.videowallsdir
        filter: FileSystemModel.Videos
    }
}
