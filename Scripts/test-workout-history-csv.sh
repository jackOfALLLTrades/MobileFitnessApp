#!/bin/sh
set -eu
repo_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
test_dir=$(mktemp -d "${TMPDIR:-/tmp}/bodies-csv-tests.XXXXXX")
trap 'rm -rf "$test_dir"' EXIT HUP INT TERM
module_cache="${SWIFT_MODULECACHE_PATH:-${TMPDIR:-/tmp}/bodies-swift-module-cache}"
swiftc -module-cache-path "$module_cache" \
    "$repo_root/MobileFitnessApp/MobileFitnessApp/Features/History/Models/ArchivedWorkout.swift" \
    "$repo_root/MobileFitnessApp/MobileFitnessApp/Features/History/Services/WorkoutHistoryCSV.swift" \
    "$repo_root/Tests/WorkoutHistoryCSV/main.swift" \
    -o "$test_dir/csv-tests"
"$test_dir/csv-tests"
