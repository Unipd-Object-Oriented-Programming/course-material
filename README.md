# Course material

Material for the Object-Oriented Programming lab, University of Padua:
lesson slides and the demo projects shown in class.

The PDFs for the current academic year are published at
<https://unipd-object-oriented-programming.github.io/course-material/>,
together with Courier, the demo game, playable in the browser.
Those from previous years are attached to the
[releases](https://github.com/Unipd-Object-Oriented-Programming/course-material/releases),
one per academic year.

The project assignment, its specification and its skeleton live in a separate
repository for each assignment.

## Contents

```
slides/          slides (Typst), named NN-title.typ: 00 is the course
                 organization, the others are the lessons in order
  theme.typ      shared slide style
  fonts/         fonts used by the slides
  screenshots/   Godot screenshots used by the slides
demos/courier/   the course demo game, used by every lesson
build.sh         builds the slides
```

## Building

Requires [Typst](https://typst.app) 0.15.1 and, for the demo projects,
Godot 4.7.2.

```bash
./build.sh                                # all slides
./build.sh slides/01-game-engine.typ      # a single file
./build.sh -w slides/01-game-engine.typ   # rebuild on every change
```

The demo projects are checked with

```bash
GODOT=/path/to/godot .github/scripts/check-godot.sh demos/courier --strict
```

The web version of Courier is exported with the `Web` preset of the project,
which needs the Godot export templates for the web:

```bash
mkdir -p build/web
godot --headless --path demos/courier --import
godot --headless --path demos/courier --export-release "Web" "$PWD/build/web/index.html"
```

## Academic years

The `main` branch holds the material for the current year. At the end of each
year a tag named after the academic year (for example `2026-27`) is created,
and the pipeline attaches the PDFs to a release with the same name.

## License

The material, including the code and graphics of the demo projects, is
released under the MIT license (see `LICENSE`). The Godot icons are also
released under the MIT license (`slides/icons/GODOT-LICENSE.txt`), and the
fonts under the SIL Open Font License (`slides/fonts`).
