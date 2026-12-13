#!/bin/sh
# The tour's consoles with every frame the editor's Console view can move
# moved by code as the map starts (moved/src/moved.j, calls the view
# wrote; tests/moved/wc3.bni built to tests/build/ui-moved.w3x): the
# game's frames, what the view's places are checked against (wc3-rs's
# editor/src/console.test.rs, CONSOLE_GAME_MOVED).
#   tests/moved.sh <the game's folder> <out folder>
UI_TOUR=ui-moved exec "$(dirname "$0")/consoles.sh" "$@"
