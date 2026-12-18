#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail

bridge=$1
target_dir=$2
target=x86_64-pc-windows-gnu
version=$(sed -n 's/^channel = "\([^"]*\)".*/\1/p' "$bridge/rust-toolchain.toml")
toolchain="$version-$target"

if ! command -v rustup >/dev/null && [[ -n ${USERPROFILE:-} ]]; then
    export PATH="$(cygpath -u "$USERPROFILE")/.cargo/bin:$PATH"
fi
if ! command -v rustup >/dev/null; then
    echo "X-Files: install Rustup to build the Shiloh gameplay runtime." >&2
    exit 1
fi
if ! rustup run "$toolchain" cargo --version >/dev/null 2>&1; then
    rustup toolchain install "$toolchain" --profile minimal
fi

rustup run "$toolchain" cargo build --locked --lib --release --target "$target" \
    --manifest-path "$(cygpath -aw "$bridge/Cargo.toml")" \
    --target-dir "$(cygpath -aw "$target_dir")"
