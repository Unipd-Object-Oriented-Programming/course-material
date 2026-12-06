// Lesson 9: automated tests, continuous integration with GitHub Actions,
// exporting the game and publishing it on the web.
#import "theme.typ": *

#let demo = "/demos/courier"
#let repo = "/.github"

#show: presentation.with(number: 9, title: "Testing, continuous integration and publishing")

#cover(
  number: 9,
  title: [Testing, continuous integration and publishing],
  subtitle: [Automated checks, GitHub Actions, exports, the game on the web],
)

#let rule-table(columns, inset: (x: 12pt, y: 11pt), ..cells) = table(
  columns: columns,
  stroke: (x, y) => if y == 0 { (bottom: 1.5pt + colors.ink) } else { (bottom: 0.75pt + colors.rule) },
  inset: inset,
  ..cells,
)

// Commands typed in a terminal.
#let shell(commands, size: 14pt) = block(
  width: 100%,
  fill: colors.panel,
  radius: 6pt,
  inset: (x: 18pt, y: 14pt),
  {
    set text(size: size)
    set par(leading: 0.6em)
    raw(commands, lang: "bash", block: true)
  },
)
#let shot(name, width: 100%) = box(stroke: 1pt + colors.rule, radius: 4pt, clip: true, image("screenshots/" + name + ".png", width: width))
#let step(pos, body, ..args) = node(pos, text(size: 15pt, body), shape: rect, corner-radius: 6pt, inset: 12pt, fill: colors.panel, stroke: 1.2pt + colors.rule, ..args)

// Sizes of the files produced by the web export of Courier, measured on the
// export made with the preset of the project.
#let web-files = (
  ([`index.wasm`], [the engine, compiled to WebAssembly], [39.5 MB, 10.1 MB compressed]),
  ([`index.pck`], [the scenes, scripts and images of the game], [90 KB]),
  ([`index.js`], [loads the engine and the game], [280 KB]),
  ([`index.html`], [the page that contains the game], [5 KB]),
)

// ------------------------------------------------------------------- Tests ----

#section([Automated tests])

#slide[What Courier checks automatically][
  #set text(size: 16pt)
  #rule-table(
    (auto, 1fr, auto),
    inset: (x: 10pt, y: 10pt),
    table.header([*Check*], [*What it does*], [*Files*]),
    [tests], [create objects or play a scene and check the results], [`tests/*.gd`, 5],
    [examples], [print a result, compared with the expected output], [`examples/*.gd` and `*.txt`, 6],
    [strict import], [parse every script with the warnings treated as errors], [all the scripts],
    [main scene], [run the game for 600 frames], [`ui/main_menu.tscn`],
  )
  #v(0.4em)
  #shell("GODOT=/path/to/godot .github/scripts/check-godot.sh demos/courier --strict --run")
  #v(0.2em)
  #note[The script runs every check with Godot without a window (`--headless`) and stops at the first failure.]
]

#slide[A test is a script run by the engine][
  #code(demo + "/tests/battery.gd", parts: ("extends SceneTree", "func _initialize"), highlight: ("_check(", "quit("), size: 10pt)
  #v(0.2em)
  #set text(size: 15pt)
  A script that extends `SceneTree` replaces the main loop of the engine, and `_initialize` runs at the start. Each `_check` compares a result with the expected one; the exit code, 0 or 1, tells the caller whether the test passed. The command is `godot --headless --path . -s tests/battery.gd`.
]

#slide[Testing a scene through its input][
  #side-by-side(
    ratios: (1fr, 1fr),
    alignment: top,
    code(demo + "/tests/match.gd", parts: ("# To the left of the shelf",), highlight: ("_press(", "_check("), size: 10.5pt),
    code(demo + "/tests/match.gd", parts: ("func _press",), highlight: ("parse_input_event",), size: 10.5pt),
  )
  #v(0.3em)
  #set text(size: 17pt)
  `tests/match.gd` loads the level, places the robot and sends the same input actions as the keyboard. The checks look at what the player would see: the parcel carried, the text of the HUD.
]

#slide[A test that failed one time in six][
  #set text(size: 16pt)
  #rule-table(
    (auto, 1fr, 1fr),
    inset: (x: 10pt, y: 10pt),
    table.header([], [*Cause*], [*Fix*]),
    [*Timing*], [`parse_input_event` queues the event until the next process frame, while the test waits for physics frames: sometimes the event arrived one frame too late], [`Input.flush_buffered_events()` delivers the queued events at once],
    [*Position*], [below the first shelf, another shelf was at the same distance, so the robot could pick up the wrong one], [the robot is placed to the left of the shelf],
  )
  #v(0.4em)
  #note[A test that fails at random is called _flaky_. After the two fixes the test passed 25 runs in a row and 16 runs in parallel.]
]

#slide[Comparing the output with a reference][
  #side-by-side(
    ratios: (1.2fr, 1fr),
    alignment: top,
    stack(
      spacing: 10pt,
      code(demo + "/examples/dynamic_binding.gd", parts: ("func _initialize",), size: 11pt),
      code(demo + "/examples/dynamic_binding.txt", lang: "text", size: 11pt),
    ),
    [
      #set text(size: 16pt)
      Each example prints its results, and the `.txt` file next to it holds the expected output.

      #v(0.4em)
      The check script runs the example and compares the two texts with `diff`. Any difference, even in a single character, makes the check fail.

      #v(0.4em)
      #note[The code excerpts in the slides are read from the project files, so the code shown is the code that is checked.]
    ],
  )
]

#slide[Warnings treated as errors][
  #side-by-side(
    ratios: (1.2fr, 1fr),
    alignment: top,
    code(repo + "/scripts/check-godot.sh", parts: ("WARNINGS=(",), lang: "bash", size: 12pt),
    [
      #set text(size: 16pt)
      The strict check imports a copy of the project in which these warnings are errors: unused variables, shadowed names, unsafe accesses and casts.

      #v(0.4em)
      The project itself keeps the default settings, in which they remain warnings, except for declarations without a type.
    ],
  )
]

#slide[Test frameworks][
  #set text(size: 18pt)
  - Courier's tests are plain scripts, which need only Godot.
  - Frameworks such as GUT and gdUnit4 are installed as addons and add:
    - test classes discovered and run automatically, with a panel in the editor;
    - assertions that print the expected and the actual value;
    - doubles that replace a dependency during a test;
    - reports in the JUnit format, which continuous integration services can display.
]

// -------------------------------------------------------------------- CI ----

#section([Continuous integration])

#slide[Every change is checked on a server][
  #align(center, graph(
    spacing: (3.2em, 1.6em),
    step((0, 1), [push or\ pull request], name: <push>),
    step((1, 0), [`slides`: build\ the PDFs], name: <slides>),
    step((1, 1), [`demos`: check\ the projects], name: <demos>),
    step((1, 2), [`web`: export\ Courier], name: <web>),
    step((2, 0.5), [`publish`: GitHub Pages\ (branch `main`)], name: <publish>),
    step((2, 1.5), [`release`: a release\ (year tag)], name: <release>),
    edge(<push>, <slides>, "-|>"),
    edge(<push>, <demos>, "-|>"),
    edge(<push>, <web>, "-|>"),
    edge(<slides>, <publish>, "-|>"),
    edge(<demos>, <publish>, "-|>"),
    edge(<web>, <publish>, "-|>"),
    edge(<slides>, <release>, "-|>"),
    edge(<demos>, <release>, "-|>"),
  ))
  #v(0.4em)
  #set text(size: 17pt)
  GitHub Actions runs the workflow of the course repository on a new virtual machine for each job. The three checks run in parallel; publishing starts only if all of them succeed.
]

#slide[The workflow is a file in the repository][
  #side-by-side(
    ratios: (1fr, 1fr),
    alignment: top,
    code(repo + "/workflows/build.yml", parts: ("on:", "env:"), lang: "yaml", size: 13pt),
    [
      #set text(size: 16pt)
      `.github/workflows/build.yml` describes when the workflow runs and what it does.

      #v(0.4em)
      It runs on every push to `main`, on every tag named after an academic year, on every pull request, and on request (`workflow_dispatch`).

      #v(0.4em)
      The versions of Typst and Godot are fixed, so a run gives the same result today and in a year.
    ],
  )
]

#slide[The job that checks the projects][
  #side-by-side(
    ratios: (1.3fr, 1fr),
    alignment: top,
    code(repo + "/workflows/build.yml", parts: ("  demos:", "      - uses: actions/cache", "      - name: Install Godot", "      - name: Check"), lang: "yaml", size: 11.5pt),
    [
      #set text(size: 16pt)
      Each step is a command or an action, a reusable step published on GitHub: `checkout` copies the repository, `cache` keeps files between runs.

      #v(0.4em)
      Godot is downloaded once per version: later runs find it in the cache.

      #v(0.4em)
      The last step runs the same script used on a personal computer.
    ],
  )
]

#slide[When a check fails][
  #code(repo + "/scripts/check-godot.sh", parts: ("    if grep -qE",), lang: "bash", size: 13pt)
  #v(0.3em)
  #set text(size: 17pt)
  - The script exits with an error code, so the step, the job and the run are marked as failed.
  - A line that starts with `::error::` becomes an annotation on the summary page of the run.
  - With a ruleset on `main`, a pull request whose checks fail cannot be merged.
]

// ----------------------------------------------------------------- Export ----

#section([Exporting the game])

#slide[Export presets and templates][
  #side-by-side(
    ratios: (1fr, 1fr),
    alignment: top,
    code(demo + "/export_presets.cfg", lang: "ini", highlight: ("exclude_filter", "thread_support"), size: 12.5pt),
    [
      #set text(size: 16pt)
      A preset, created in _Project › Export_, describes one target platform. Godot saves the presets in `export_presets.cfg`.

      #v(0.4em)
      An export combines the resources of the project with a template, the engine already compiled for that platform. The templates are downloaded once per Godot version, from _Editor › Manage Export Templates_.

      #v(0.4em)
      The tests, the examples and the alternative designs are left out of the game.
    ],
  )
]

#slide[Exporting from the command line][
  #shell("godot --headless --path demos/courier --import\ngodot --headless --path demos/courier --export-release \"Web\" \"$PWD/_web/index.html\"", size: 13pt)
  #v(0.3em)
  #set text(size: 16pt)
  #rule-table(
    (auto, 1fr, auto),
    inset: (x: 10pt, y: 9pt),
    table.header([*File*], [*Content*], [*Size*]),
    ..web-files.flatten(),
  )
  #v(0.2em)
  #note[The first command imports the resources, which the export needs; the second uses the preset named "Web".]
]

#slide[Debug and release exports][
  #set text(size: 16pt)
  #rule-table(
    (1fr, auto, auto),
    inset: (x: 10pt, y: 10pt),
    table.header([], [*Debug*], [*Release*]),
    [`assert`], [checked], [removed],
    [`OS.is_debug_build()`], [`true`], [`false`],
    [connection to the editor's debugger], [possible], [no],
    [menu item], [_Export Project_ with _Export With Debug_], [_Export Project_],
    [command line], [`--export-debug`], [`--export-release`],
  )
  #v(0.4em)
  #note[The assertions of `StateMachine` are therefore checked while developing and absent from the published game.]
]

#slide[Code that depends on the platform][
  #code(demo + "/ui/main_menu.gd", parts: ("func _ready",), highlight: ("has_feature",), size: 14pt)
  #v(0.3em)
  #set text(size: 17pt)
  - A web page cannot be closed by the game, so on the web the main menu hides the Quit button.
  - `OS.has_feature` tests the _feature tags_ of the running build: the platform (`web`, `windows`, `linux`, `macos`, `android`), `debug` or `release`, `editor` or `template`.
  - Project settings can also have a different value per tag, for example a smaller window on mobile.
]

// -------------------------------------------------------------- Publishing ----

#section([Publishing])

#slide[Courier on GitHub Pages][
  #side-by-side(
    ratios: (1.25fr, 1fr),
    alignment: top,
    shot("web-game"),
    [
      #set text(size: 16pt)
      The `web` job exports the game and saves the files as an artifact. On `main`, the `publish` job places them in the `courier/` folder of the course site, next to the PDFs.

      #v(0.4em)
      GitHub Pages serves static files: the browser downloads the page, the engine and the game, and runs them locally.
    ],
  )
  #v(0.3em)
  #note[The game needs a browser with WebGL 2, which the Compatibility renderer of Courier uses.]
]

#slide[A build without threads][
  #set text(size: 18pt)
  - A web build that uses threads needs `SharedArrayBuffer`, which browsers enable only on pages served with two security headers (`Cross-Origin-Opener-Policy` and `Cross-Origin-Embedder-Policy`).
  - GitHub Pages does not let a site set these headers.
  - With _Thread Support_ off (`variant/thread_support=false`) the engine runs on a single thread and the page works on any static host.
  #v(0.3em)
  #note[Courier does not create threads of its own, so it loses nothing in the single-threaded build.]
]

#slide[Versions and releases][
  #side-by-side(
    ratios: (1fr, 1.1fr),
    alignment: top,
    code(demo + "/project.godot", parts: ("[application]", "config/name"), lang: "ini", highlight: ("config/version",), size: 12pt),
    [
      #set text(size: 16pt)
      - _Application › Config › Version_ holds the version of the game, readable with `ProjectSettings.get_setting("application/config/version")`.
      - In _semantic versioning_ the three numbers change for incompatible changes, new features and fixes.
      - A Git tag marks the commit of a version. In the course repository, a tag such as `2026-27` makes the workflow create a release with the PDFs attached.
    ],
  )
]

#slide[Other ways to publish][
  #set text(size: 17pt)
  #rule-table(
    (auto, 1fr),
    inset: (x: 10pt, y: 10pt),
    table.header([*Destination*], [*Notes*]),
    [itch.io], [hosts web builds and downloads; its command-line tool, `butler`, uploads a build from a workflow],
    [a release on GitHub], [desktop builds attached as files to a tag],
    [Windows, macOS], [one template per platform; without a code signature the system warns the user before the first start],
    [Android, iOS], [require the platform's SDK, a signing key and the store's review],
  )
]

#slide[Summary][
  #set text(size: 16pt)
  #rule-table(
    (1fr, 1fr),
    inset: (x: 10pt, y: 9pt),
    table.header([*Need*], [*Tool*]),
    [check behaviour without playing], [scripts that extend `SceneTree`, run with `--headless`],
    [check printed results], [examples compared with a reference text],
    [find suspicious code], [warnings treated as errors],
    [check every change], [a GitHub Actions workflow],
    [build the game], [export presets, templates, `--export-release`],
    [adapt to the platform], [feature tags, `OS.has_feature`],
    [publish on the web], [single-threaded web export on GitHub Pages],
  )
]
