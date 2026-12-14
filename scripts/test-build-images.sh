#!/usr/bin/env bash
# Exercise both modes with a fake Docker CLI. No registry access is needed.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
version=$(cat VERSION)
mkdir "$tmp/bin"
export CALLS="$tmp/calls"

cat > "$tmp/bin/docker" <<'STUB'
#!/usr/bin/env bash
set -euo pipefail
[[ $1 == buildx ]]
[[ $2 != version ]] || exit 0
[[ $2 == build && ${!#} == "$PWD" ]]
echo "$*" >> "$CALLS"
while (( $# )); do
  case $1 in
    --file) test -f "$2" ;;
    --metadata-file)
      if [[ ${BAD_DIGEST:-} ]]; then echo '{}' > "$2"
      else printf '{"containerimage.digest":"sha256:%064d"}\n' 1 > "$2"; fi ;;
  esac
  shift
done
STUB
chmod +x "$tmp/bin/docker"

build() { PATH="$tmp/bin:$PATH" ./build-images.sh --output "$tmp" "$@"; }

build
[[ $(grep -c -- " --load " "$CALLS") == 2 ]]
if grep -q -- "--push" "$CALLS"; then exit 1; fi
grep -Fxq "WOTBOT_DEMO_KIT_AIMOCK_IMAGE=localhost/wotbot-demo-kit-aimock:$version" "$tmp/images.env"
grep -Fxq "WOTBOT_DEMO_KIT_DIRECTORY_IMAGE=localhost/wotbot-demo-kit-directory:$version" "$tmp/images.env"

: > "$CALLS"
build --registry registry.example.org:5000/team
[[ $(grep -c -- " --push " "$CALLS") == 2 ]]
if grep -q -- "--load" "$CALLS"; then exit 1; fi
digest=$(printf "sha256:%064d" 1)
grep -Fxq "WOTBOT_DEMO_KIT_AIMOCK_IMAGE=registry.example.org:5000/team/wotbot-demo-kit-aimock@$digest" "$tmp/images.env"
grep -Fxq "WOTBOT_DEMO_KIT_DIRECTORY_IMAGE=registry.example.org:5000/team/wotbot-demo-kit-directory@$digest" "$tmp/images.env"

cp "$tmp/images.env" "$tmp/previous"
if BAD_DIGEST=1 build --registry registry.example.org/team >/dev/null 2>&1; then exit 1; fi
cmp "$tmp/previous" "$tmp/images.env"
: > "$CALLS"
for bad in team https://example.org registry.example.org/../team; do
  if build --registry "$bad" >/dev/null 2>&1; then exit 1; fi
done
[[ ! -s "$CALLS" ]]
echo "Self-build configuration checks passed."
