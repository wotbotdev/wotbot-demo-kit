#!/usr/bin/env bash
# Build from this checkout. Only --registry enables a push.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
version=$(cat "$root/VERSION")
output="$root/.generated"
registry=

usage() {
  cat <<'HELP'
Usage: ./build-images.sh [--registry HOST[:PORT][/PROJECT]] [--output DIR]

Build for the Docker builder's platform and load the images locally.
With --registry, push to that registry and record immutable references.
Write Compose settings to .generated/images.env or DIR/images.env.
HELP
}
fail() { echo "$*" >&2; exit 1; }

while (( $# )); do
  case "$1" in
    --registry|--output)
      [[ -n "${2:-}" && "$2" != -* ]] || fail "Missing value for $1"
      if [[ $1 == --registry ]]; then registry=$2; else output=$2; fi
      shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; fail "Unknown option: $1" ;;
  esac
done

[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || fail "Invalid image version: $version"
if [[ -n $registry ]]; then
  host=${registry%%/*}
  [[ $host == localhost || $host == *.* || $host == *:* ]] || fail "Specify a registry host with a domain or port"
  [[ $registry =~ ^[a-z0-9][a-z0-9.-]*(:[0-9]+)?(/[a-z0-9]+([._-]+[a-z0-9]+)*)*$ ]] || fail "Invalid registry path: $registry"
  command -v jq >/dev/null || fail "Install jq to read Buildx image digests"
fi

docker buildx version >/dev/null
mkdir -p "$output"
work=$(mktemp -d "$output/.build.XXXXXX")
trap 'rm -rf "$work"' EXIT

build() {
  local variable=$1 dockerfile=$2 repo="${registry:-localhost}/$3" digest
  local args=(--file "$root/$dockerfile" --tag "$repo:$version"
    --label "org.opencontainers.image.version=$version"
    --label "org.opencontainers.image.source=https://github.com/wotbotdev/wotbot-demo-kit"
    --label "org.opencontainers.image.licenses=MIT")
  if [[ -n $registry ]]; then
    docker buildx build "${args[@]}" --push --metadata-file "$work/$variable.json" "$root"
    digest=$(jq -er '."containerimage.digest"' "$work/$variable.json")
    [[ $digest =~ ^sha256:[a-f0-9]{64}$ ]] || fail "Invalid registry digest for $variable"
    printf '%s=%s@%s\n' "$variable" "$repo" "$digest" >> "$work/images.env"
  else
    docker buildx build "${args[@]}" --load "$root"
    printf '%s=%s:%s\n' "$variable" "$repo" "$version" >> "$work/images.env"
  fi
}

build WOTBOT_DEMO_KIT_AIMOCK_IMAGE aimock/Dockerfile wotbot-demo-kit-aimock
build WOTBOT_DEMO_KIT_DIRECTORY_IMAGE directory/Dockerfile wotbot-demo-kit-directory

# Preserve the previous deployment settings if any build failed.
mv "$work/images.env" "$output/images.env"
echo "Compose settings written to $output/images.env"
