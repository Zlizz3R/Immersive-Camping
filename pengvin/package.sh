#!/bin/sh
# Builds the mod for PengVIn: ./package.sh [folder to put it in]. Needs Rust and a C++20 compiler (GCC 12 or newer).
# Makes immersive-camping/ (a finished mod folder) and Immersive-Camping-<version>-PengVIn.zip.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
top=$(dirname "$here")
mkdir -p "${1:-$here/dist}"
out=$(cd "${1:-$here/dist}" && pwd)
target=${CARGO_TARGET_DIR:-$here/target}

version=$(sed -n 's/^local company_api: any = .* version = "\([0-9.]*\)".*/\1/p' "$top/scripts/immersive_camping.luau")
[ -n "$version" ] || { echo "no version in scripts/immersive_camping.luau" >&2; exit 1; }

(cd "$here" && CARGO_TARGET_DIR=$target cargo build --release --locked)

mod=$out/immersive-camping
rm -rf "$mod"
mkdir -p "$mod/licenses"
cp "$target/release/libimmersive_camping.so" "$mod/"
sed "s/^version = .*/version = \"$version\"/" "$here/mod.toml" > "$mod/mod.toml"
cp -R "$top/scripts" "$mod/scripts"
cp "$here/INSTALL.txt" "$top/CREDITS.md" "$mod/"
cp "$top/LICENSE" "$mod/LICENSE"
cp "$here/vendor/vise/LICENSE" "$mod/licenses/VISE.txt"
cp "$here/vendor/pengvin-mod/LICENSE" "$mod/licenses/pengvin-mod.txt"

zip=$out/Immersive-Camping-$version-PengVIn.zip
rm -f "$zip"
(cd "$out" && zip -qr -X "$zip" immersive-camping)
echo "$zip"
