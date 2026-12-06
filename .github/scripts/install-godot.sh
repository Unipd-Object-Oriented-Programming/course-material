#!/usr/bin/env bash
# Downloads the standard Godot version given in GODOT_VERSION into FOLDER
# (unless it is already there) and makes it available as "godot" on the PATH
# of the following workflow steps.
#
# Usage: install-godot.sh FOLDER
set -euo pipefail

folder=$1
name="Godot_v${GODOT_VERSION}-stable_linux.x86_64"

if [[ ! -x "$folder/$name" ]]; then
    mkdir -p "$folder"
    curl -fsSL -o "$folder/godot.zip" \
        "https://github.com/godotengine/godot/releases/download/${GODOT_VERSION}-stable/${name}.zip"
    unzip -q -o "$folder/godot.zip" -d "$folder"
    rm "$folder/godot.zip"
fi

ln -sf "$folder/$name" "$folder/godot"
echo "$folder" >>"$GITHUB_PATH"
"$folder/$name" --headless --version
