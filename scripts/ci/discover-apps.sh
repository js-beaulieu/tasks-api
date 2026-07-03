#!/usr/bin/env bash
# Discover affected api/* apps from a list of changed file paths.
#
# Usage:
#   git diff --name-only HEAD^ HEAD | ./scripts/ci/discover-apps.sh
#   ./scripts/ci/discover-apps.sh < changed-files.txt
#
# Output: one affected app name per line (sorted, unique). Empty output means
# no app images need to be published for the changed files.
#
# A file under api/<app>/ marks <app> as affected. Files under shared areas
# (libs/, tools/, go.work, MODULE.bazel, .bazel*, root BUILD.bazel) cause all
# published api/* apps to be emitted, because they can affect every app's
# build or runtime.
#
# Tooling-only changes (e.g., this workflow, Taskfile.yml, Dockerfiles that are
# not part of an app package) do NOT mark any app affected, so an update to the
# publish automation itself does not force an image push.

set -euo pipefail

all_apps() {
    # List every api/<app> directory that already contains a BUILD.bazel file.
    # This keeps app discovery tied to repo structure, requiring no workflow
    # edits when a new app is added.
    find api -maxdepth 2 -mindepth 2 -name BUILD.bazel -printf '%h\n' 2>/dev/null \
        | while IFS= read -r dir; do basename "$dir"; done \
        | sort -u
}

main() {
    local affected_apps=()
    local shared_changed=false

    while IFS= read -r path; do
        [ -z "$path" ] && continue

        # Files that belong to a specific api/<app> directory.
        if [[ "$path" == api/* ]]; then
            local maybe_app
            maybe_app="${path#api/}"
            maybe_app="${maybe_app%%/*}"
            if [ -n "$maybe_app" ] && [ -d "api/$maybe_app" ]; then
                affected_apps+=("$maybe_app")
            fi
            continue
        fi

        # Shared build / dependency / workspace files affect every app.
        case "$path" in
            libs/*|tools/*|go.work|go.work.sum|MODULE.bazel|MODULE.bazel.lock|BUILD.bazel|.bazelrc|.bazelversion)
                shared_changed=true
                ;;
            # Everything else (workflow files, top-level docs, repo scripts,
            # app-agnostic Dockerfiles, etc.) does not automatically publish.
        esac
    done

    if [ "$shared_changed" = true ]; then
        all_apps
        return 0
    fi

    if [ ${#affected_apps[@]} -eq 0 ]; then
        return 0
    fi

    printf '%s\n' "${affected_apps[@]}" | sort -u
}

main
