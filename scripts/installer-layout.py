"""Regenerate the Finder template only when changing the installer layout."""

from ds_store import DSStore

with DSStore.open("Resources/InstallerLayout", "w+") as store:
    root = store["."]
    root["vSrn"] = ("long", 1)
    root["icvl"] = ("type", b"icnv")
    root["bwsp"] = {
        "WindowBounds": "{{240, 160}, {480, 230}}",
        "ShowSidebar": False,
        "ShowToolbar": False,
        "ShowStatusBar": False,
        "ShowPathbar": False,
        "ShowTabView": False,
    }
    root["icvp"] = {
        "viewOptionsVersion": 1,
        "backgroundType": 0,
        "arrangeBy": "none",
        "iconSize": 104.0,
        "textSize": 13.0,
        "labelOnBottom": True,
        "showIconPreview": True,
        "showItemInfo": False,
    }
    store["tamtoumato.app"]["Iloc"] = (120, 99)
    store["Applications"]["Iloc"] = (360, 99)
