#!/usr/bin/env bash
set -euo pipefail

usage() {
    echo "Usage: $0 PROJECT_ROOT [RUN_ID]" >&2
    exit 2
}

[[ $# -ge 1 && $# -le 2 ]] || usage

primary_root_input="${XINYU_PRIMARY_ROOT:-/ssd/xinyu}"
shared_root_input="${XINYU_SHARED_TMP_ROOT:-/mnt/gluster_dcpu/xinyu/shared_tmp}"
project_root_input="$1"

[[ -d "$primary_root_input" ]] || {
    echo "Primary root does not exist: $primary_root_input" >&2
    exit 1
}
[[ -d "$shared_root_input" && -w "$shared_root_input" ]] || {
    echo "Shared staging is missing or not writable: $shared_root_input" >&2
    exit 1
}
[[ -d "$project_root_input" ]] || {
    echo "Project directory does not exist: $project_root_input" >&2
    exit 1
}

primary_root="$(realpath "$primary_root_input")"
shared_root="$(realpath "$shared_root_input")"
project_root="$(realpath "$project_root_input")"

[[ "$project_root" == "$primary_root" || "$project_root" == "$primary_root/"* ]] || {
    echo "Project must be under $primary_root: $project_root" >&2
    exit 1
}

project_name="$(basename "$project_root" | sed -E 's/[^A-Za-z0-9._-]+/-/g; s/^-+//; s/-+$//')"
[[ -n "$project_name" ]] || {
    echo "Could not derive a safe project name" >&2
    exit 1
}

git_commit="not-git"
if git -C "$project_root" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    git_commit="$(git -C "$project_root" rev-parse --short=12 HEAD)"
fi

run_id="${2:-$(date -u +%Y%m%dT%H%M%SZ)-$git_commit}"
[[ "$run_id" =~ ^[A-Za-z0-9._-]+$ ]] || {
    echo "RUN_ID may contain only letters, digits, dots, underscores, and hyphens" >&2
    exit 1
}

project_stage_root="$shared_root/$project_name"
run_dir="$project_stage_root/$run_id"
mkdir -p "$project_stage_root"
mkdir "$run_dir"
mkdir "$run_dir/code" "$run_dir/inputs" "$run_dir/outputs" \
    "$run_dir/logs" "$run_dir/metadata"

git_dirty="unknown"
if [[ "$git_commit" != "not-git" ]]; then
    git -C "$project_root" status --short >"$run_dir/metadata/git-status.txt"
    git -C "$project_root" diff --binary HEAD >"$run_dir/metadata/source.patch"
    git_dirty="false"
    [[ -s "$run_dir/metadata/git-status.txt" ]] && git_dirty="true"
fi

created_at="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
source_host="$(hostname -f 2>/dev/null || hostname)"
{
    printf 'RUN_ID=%q\n' "$run_id"
    printf 'PROJECT_NAME=%q\n' "$project_name"
    printf 'PROJECT_ROOT=%q\n' "$project_root"
    printf 'SHARED_RUN_DIR=%q\n' "$run_dir"
    printf 'SOURCE_HOST=%q\n' "$source_host"
    printf 'CREATED_AT=%q\n' "$created_at"
    printf 'GIT_COMMIT=%q\n' "$git_commit"
    printf 'GIT_DIRTY=%q\n' "$git_dirty"
} >"$run_dir/metadata/manifest.env"

printf '%s\n' "$run_dir"

