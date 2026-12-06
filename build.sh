#!/usr/bin/env bash
# Builds the slides (slides/*.typ) into PDF, or the files given as arguments.
# Usage: ./build.sh [file.typ ...]   or   ./build.sh -w file.typ  (rebuild on every change)
set -euo pipefail
cd "$(dirname "$0")"

if ! command -v typst >/dev/null 2>&1; then
    echo "Error: typst not found in PATH" >&2
    exit 1
fi

# The slides need the repository root (to read the code of the demo projects)
# and the bundled fonts.
options() {
    echo "--root . --font-path slides/fonts --ignore-system-fonts"
}

if [[ "${1:-}" == "-w" ]]; then
    shift
    f="${1:?Give the file to build}"
    # shellcheck disable=SC2046
    exec typst watch $(options "$f") "$f"
fi

files=("$@")
if [[ ${#files[@]} -eq 0 ]]; then
    shopt -s nullglob
    files=()
    for f in slides/*.typ; do
        [[ "$(basename "$f")" == "theme.typ" ]] || files+=("$f")
    done
fi
if [[ ${#files[@]} -eq 0 ]]; then
    echo "No .typ files to build" >&2
    exit 1
fi

for f in "${files[@]}"; do
    echo "Building $f"
    # shellcheck disable=SC2046
    typst compile $(options "$f") "$f"
done
