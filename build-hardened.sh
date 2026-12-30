#!/usr/bin/env bash
# Build Luru.app from this pinned copy. Dependencies are downloaded first (no code runs), then
# everything compiles without internet and without access to the rest of the home folder.
# Usage: ./build-hardened.sh          build dist/Luru.app
#        ./build-hardened.sh test     run the tests the same way
#        ./build-hardened.sh engine   the tests that open a real window (leaves the clipboard alone)
#        ./build-hardened.sh check    only see whether it compiles
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
cd "$ROOT"
mkdir -p target/cargo-home
export CARGO_HOME="$ROOT/target/cargo-home"
cargo fetch --locked --target "$(uname -m | sed s/arm64/aarch64/)-apple-darwin"

PROFILE="(version 1)(allow default)
(allow process-exec (literal \"/bin/ps\") (with no-sandbox))
(deny network*)
(allow network-bind network-inbound (local ip \"localhost:*\"))
(allow network-outbound (remote ip \"localhost:*\"))
(allow network* (local unix-socket (subpath \"/private/var/folders\")) (remote unix-socket (subpath \"/private/var/folders\")))
(deny file-read-data (subpath \"$HOME\"))
(allow file-read-data (literal \"$HOME\") (subpath \"$ROOT\"))
(deny file-write*)
(allow file-write* (subpath \"$ROOT/target\") (subpath \"/private/var/folders\") (subpath \"/private/tmp\") (subpath \"/dev\"))"

mkdir -p target/home
if sandbox-exec -p "$PROFILE" /usr/bin/curl -s -m 5 -o /dev/null https://1.1.1.1; then
  echo "The sandbox does not block the internet: stopping." >&2; exit 1
fi
run() { HOME="$ROOT/target/home" sandbox-exec -p "$PROFILE" "$@"; }

case "${1:-build}" in
  check) run cargo check --all-targets --offline --locked ;;
  test)  run cargo test --offline --locked --no-fail-fast ;;
  engine) MB_ENGINE_TESTS=1 MB_KEEP_CLIPBOARD=1 run cargo test --offline --locked --test engine ;;
  build) run cargo build --release --offline --locked
         bash packaging/macos/build_app.sh ;;
  *)     echo "Usage: $0 [build|test|engine|check]" >&2; exit 1 ;;
esac
