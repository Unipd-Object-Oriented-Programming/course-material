#!/usr/bin/env bash
# Prepares the site published on GitHub Pages: copies the built PDFs into
# the OUTPUT folder and generates an index page listing them, with a link to
# the web export of Courier, which the pipeline adds in OUTPUT/courier.
#
# Usage: site.sh OUTPUT
set -euo pipefail
cd "$(dirname "$0")/../.."

output=$1
mkdir -p "$output"

# Title of a PDF, read from the metadata of the matching Typst document.
title() {
    local source=${1%.pdf}.typ
    local t
    t=$(grep -m1 -oP 'title: "\K[^"]+' "$source" || true)
    echo "${t:-$(basename "${1%.pdf}")}"
}

item() {
    local pdf=$1 label=$2
    cp "$pdf" "$output/"
    printf '      <li><a href="%s">%s</a></li>\n' "$(basename "$pdf")" "$label"
}

# The slides are named NN-title.typ: 00 is the course organization, the
# others are the lessons, in order.
course=""
lessons=""
for pdf in slides/[0-9][0-9]-*.pdf; do
    [[ -e $pdf ]] || continue
    n=$(basename "$pdf")
    n=$((10#${n%%-*}))
    if [[ $n -eq 0 ]]; then
        course+=$(item "$pdf" "$(title "$pdf")")$'\n'
    else
        lessons+=$(item "$pdf" "Lesson $n · $(title "$pdf")")$'\n'
    fi
done

cat >"$output/index.html" <<END
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Object-Oriented Programming · Lab</title>
  <style>
    body { font-family: system-ui, sans-serif; color: #1F2328; max-width: 44rem; margin: 0 auto; padding: 0 1.25rem 3rem; line-height: 1.5; }
    header { border-top: 0.5rem solid #9B0014; padding-top: 1.5rem; margin-bottom: 2rem; }
    h1 { font-size: 1.6rem; margin: 0; }
    header p { color: #57606A; margin: 0.25rem 0 0; }
    h2 { font-size: 1.1rem; margin-top: 2rem; border-bottom: 1px solid #D9D5CD; padding-bottom: 0.3rem; }
    ul { list-style: none; padding: 0; }
    li { margin: 0.4rem 0; }
    a { color: #9B0014; }
    footer { margin-top: 3rem; font-size: 0.875rem; color: #57606A; }
  </style>
</head>
<body>
  <header>
    <h1>Object-Oriented Programming · Lab</h1>
    <p>University of Padua</p>
  </header>
  <h2>Course</h2>
  <ul>
${course}  </ul>
  <h2>Lessons</h2>
  <ul>
${lessons}  </ul>
  <h2>Demo game</h2>
  <ul>
      <li><a href="courier/">Courier</a>, playable in the browser</li>
  </ul>
  <footer>
    Material from previous academic years is available in the
    <a href="https://github.com/Unipd-Object-Oriented-Programming/course-material/releases">repository releases</a>.
  </footer>
</body>
</html>
END
