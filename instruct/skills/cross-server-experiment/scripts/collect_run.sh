#!/usr/bin/env bash
set -euo pipefail

usage() {
    echo "Usage: $0 SHARED_RUN_DIR PROJECT_ROOT [DESTINATION]" >&2
    exit 2
}

[[ $# -ge 2 && $# -le 3 ]] || usage
command -v rsync >/dev/null 2>&1 || {
    echo "rsync is required" >&2
    exit 1
}

primary_root_input="${XINYU_PRIMARY_ROOT:-/ssd/xinyu}"
shared_root_input="${XINYU_SHARED_TMP_ROOT:-/mnt/gluster_dcpu/xinyu/shared_tmp}"
run_dir_input="$1"
project_root_input="$2"

[[ -d "$primary_root_input" && -d "$shared_root_input" ]] || {
    echo "Primary or shared root is unavailable" >&2
    exit 1
}
[[ -d "$run_dir_input" && -d "$project_root_input" ]] || {
    echo "Run or project directory does not exist" >&2
    exit 1
}

primary_root="$(realpath "$primary_root_input")"
shared_root="$(realpath "$shared_root_input")"
run_dir="$(realpath "$run_dir_input")"
project_root="$(realpath "$project_root_input")"

[[ "$run_dir" == "$shared_root/"* ]] || {
    echo "Run directory must be below $shared_root" >&2
    exit 1
}
[[ "$project_root" == "$primary_root" || "$project_root" == "$primary_root/"* ]] || {
    echo "Project must be under $primary_root" >&2
    exit 1
}
[[ -f "$run_dir/metadata/manifest.env" ]] || {
    echo "Missing run manifest: $run_dir/metadata/manifest.env" >&2
    exit 1
}

run_id="$(basename "$run_dir")"
destination_input="${3:-$project_root/runs/$run_id}"
destination="$(realpath -m "$destination_input")"
[[ "$destination" == "$project_root/"* ]] || {
    echo "Destination must be inside $project_root" >&2
    exit 1
}
[[ ! -e "$destination" && ! -L "$destination" ]] || {
    echo "Refusing to overwrite existing destination: $destination" >&2
    exit 1
}

destination_parent="$(dirname "$destination")"
mkdir -p "$destination_parent"
partial_dir="$(mktemp -d "$destination_parent/.${run_id}.collecting.XXXXXX")"

cleanup() {
    if [[ -n "${partial_dir:-}" && -d "$partial_dir" ]]; then
        rm -rf -- "$partial_dir"
    fi
}
trap cleanup EXIT

mkdir "$partial_dir/outputs" "$partial_dir/logs" "$partial_dir/metadata"
rsync -a -- "$run_dir/outputs/" "$partial_dir/outputs/"
rsync -a -- "$run_dir/logs/" "$partial_dir/logs/"
rsync -a -- "$run_dir/metadata/" "$partial_dir/metadata/"

{
    printf 'COLLECTED_AT=%q\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
    printf 'COLLECTED_FROM=%q\n' "$run_dir"
    printf 'DESTINATION=%q\n' "$destination"
} >"$partial_dir/metadata/collection.env"

(
    cd "$partial_dir"
    find . -type f ! -path './metadata/SHA256SUMS' -print0 \
        | LC_ALL=C sort -z \
        | xargs -0 -r sha256sum
) >"$partial_dir/metadata/SHA256SUMS"

mv -- "$partial_dir" "$destination"
partial_dir=""
printf '%s\n' "$destination"

