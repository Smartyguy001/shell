pragma Singleton

import QtQuick
import Caelestia.Config
import Caelestia.Scheme
import qs.services
import qs.utils

Searcher {
    id: searcher

    list: WallpaperDirs.entries
    key: "relativePath"
    useFuzzy: GlobalConfig.launcher.useFuzzy.wallpapers
    extraOpts: useFuzzy ? ({}) : ({
            forward: false
        })
}
