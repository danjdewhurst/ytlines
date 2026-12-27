#!/bin/sh
# Install the latest published ytlines binary for the current user.
set -eu

fail() {
    printf 'ytlines: %s\n' "$*" >&2
    exit 1
}

download() {
    curl -q -fsSL --proto '=https' --proto-redir '=https' --retry 2 \
        --connect-timeout 15 --max-time 120 "$base/$1" -o "$tmp/$1"
}

main() {
    case "$(uname -s)-$(uname -m)" in
        Darwin-arm64) platform=macos-arm64 ;;
        Darwin-x86_64) platform=macos-x86_64 ;;
        Linux-aarch64|Linux-arm64) platform=linux-arm64 ;;
        Linux-x86_64) platform=linux-x86_64 ;;
        *) fail "Unsupported platform: $(uname -s) $(uname -m)" ;;
    esac

    base=https://github.com/danjdewhurst/ytlines/releases/latest/download
    asset=ytlines-$platform
    dir=${YTLINES_INSTALL_DIR:-"$HOME/.local/bin"}
    case "$dir" in /*) ;; *) fail "Use an absolute installation directory" ;; esac
    mkdir -p "$dir"
    [ ! -d "$dir/ytlines" ] || fail "$dir/ytlines is a directory"
    tmp=$(mktemp -d "$dir/.ytlines.XXXXXXXX")
    trap 'rm -rf "$tmp"' EXIT
    trap 'exit 1' HUP INT TERM

    download SHA256SUMS
    download "$asset"
    expected=$(awk -v file="$asset" '$2 == file { print $1 }' "$tmp/SHA256SUMS")
    if command -v sha256sum >/dev/null 2>&1; then
        digest=$(sha256sum < "$tmp/$asset")
    else
        digest=$(shasum -a 256 < "$tmp/$asset")
    fi
    [ -n "$expected" ] && [ "${digest%% *}" = "$expected" ] || fail "SHA-256 verification failed"
    chmod 755 "$tmp/$asset"
    "$tmp/$asset" --help >/dev/null || fail "This binary cannot run on your system"
    mv -f "$tmp/$asset" "$dir/ytlines"
    printf 'Installed %s/ytlines\n' "$dir"
    case ":${PATH:-}:" in
        *":$dir:"*) ;;
        *) printf 'Add %s to your PATH to run ytlines.\n' "$dir" ;;
    esac
}

main
