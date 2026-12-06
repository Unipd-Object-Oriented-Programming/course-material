#!/usr/bin/env bash
# Installs the Godot export templates for the web (single-threaded build) of
# the version given in GODOT_VERSION, unless they are already installed. The
# archive of all templates is large, so only the web ones are kept.
#
# Usage: install-web-templates.sh
set -euo pipefail

folder="$HOME/.local/share/godot/export_templates/${GODOT_VERSION}.stable"

if [[ ! -e "$folder/web_nothreads_release.zip" ]]; then
    mkdir -p "$folder"
    archive=$(mktemp)
    curl -fsSL -o "$archive" \
        "https://github.com/godotengine/godot/releases/download/${GODOT_VERSION}-stable/Godot_v${GODOT_VERSION}-stable_export_templates.tpz"
    unzip -q -j -o "$archive" "templates/version.txt" "templates/web_nothreads_*.zip" -d "$folder"
    rm "$archive"
fi
ls "$folder"
