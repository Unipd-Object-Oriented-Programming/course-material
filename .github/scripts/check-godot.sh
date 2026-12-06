#!/usr/bin/env bash
# Checks a Godot project:
# - imports it, making sure the scripts contain no errors;
# - runs the tests in tests/*.gd;
# - runs the examples in examples/*.gd and compares their output with the
#   .txt file of the same name;
# - with --run, runs the main scene for a few seconds;
# - with --strict, imports it again treating warnings as errors too (unused
#   variables, unsafe accesses and the like), because code shown in class
#   must not produce any.
# Fails if Godot exits with an error or reports script errors.
#
# Usage: check-godot.sh PROJECT [--run] [--strict]
# The GODOT variable names the executable (default: godot).
set -uo pipefail

godot=${GODOT:-godot}
project=$1
shift
run=false
strict=false
for option in "$@"; do
    case $option in
        --run) run=true ;;
        --strict) strict=true ;;
        *) echo "Unknown option: $option" >&2; exit 2 ;;
    esac
done

log=$(mktemp)
copy=""
trap 'rm -f "$log"; [[ -n $copy ]] && rm -rf "$copy"' EXIT

# Warnings treated as errors in strict mode. return_value_discarded is left
# out, as in the Godot defaults: idiomatic calls such as connect() and
# move_and_slide() return values that are rarely needed.
WARNINGS=(
    unused_variable unused_local_constant unused_private_class_variable
    unused_parameter unused_signal shadowed_variable
    shadowed_variable_base_class shadowed_global_identifier unreachable_code
    standalone_expression unsafe_property_access
    unsafe_method_access unsafe_cast unsafe_call_argument integer_division
    narrowing_conversion inference_on_variant static_called_on_instance
    confusable_local_declaration confusable_local_usage
)

# Runs Godot on a project and checks the exit code and error messages.
godot_run() {
    local folder=$1 description=$2
    shift 2
    echo "::group::$project: $description"
    "$godot" --headless --path "$folder" "$@" >"$log" 2>&1
    local status=$?
    cat "$log"
    echo "::endgroup::"
    if [[ $status -ne 0 ]]; then
        echo "::error::$project: $description exited with code $status"
        exit 1
    fi
    if grep -qE "SCRIPT ERROR|Parse Error|^ERROR:" "$log"; then
        echo "::error::$project: errors during $description"
        exit 1
    fi
}

godot_run "$project" "import" --import

shopt -s nullglob
for test in "$project"/tests/*.gd; do
    godot_run "$project" "test $(basename "$test")" -s "res://tests/$(basename "$test")"
done

for example in "$project"/examples/*.gd; do
    expected=${example%.gd}.txt
    [[ -e $expected ]] || continue
    godot_run "$project" "example $(basename "$example")" -s "res://examples/$(basename "$example")"
    # The first line is the Godot banner; empty lines are ignored.
    if ! tail -n +2 "$log" | grep -v '^$' | diff -u "$expected" -; then
        echo "::error::$project: the output of $(basename "$example") does not match $(basename "$expected")"
        exit 1
    fi
done

if $run; then
    godot_run "$project" "running the main scene" --quit-after 600
fi

if $strict; then
    copy=$(mktemp -d)
    cp -r "$project"/. "$copy"
    rm -rf "$copy/.godot"
    settings=""
    for warning in "${WARNINGS[@]}"; do
        settings+="gdscript/warnings/$warning=2\n"
    done
    # Warnings go in the [debug] section, which the project must already have.
    sed -i "s|^\[debug\]$|[debug]\n\n${settings}|" "$copy/project.godot"
    godot_run "$copy" "import with warnings treated as errors" --import
fi
