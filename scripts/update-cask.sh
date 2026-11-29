#!/usr/bin/env bash
set -euo pipefail

# Usage: update-cask.sh <tag> <download-dir>
tag=$1
download_dir=$2
repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
cask="$repo_dir/Casks/mozkey.rb"

[[ "$tag" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "Unexpected tag: $tag" >&2; exit 1; }
version=${tag#v}
asset="Mozkey_${tag}_macos_universal.pkg"

# The upstream checksum list and the downloaded installer must agree.
expected=$(awk -v asset="$asset" '$2 == asset || $2 == "*" asset {print tolower($1)}' "$download_dir/SHA256SUMS.txt")
[[ "$expected" =~ ^[0-9a-f]{64}$ ]] || { echo "No checksum for $asset" >&2; exit 1; }
actual=$(sha256sum "$download_dir/$asset" | awk '{print $1}')
test "$expected" = "$actual" || { echo "Checksum mismatch for $asset" >&2; exit 1; }

sed -i -E \
  -e "s/^(  version )\"[^\"]+\"/\1\"$version\"/" \
  -e "s/^(  sha256 )\"[0-9a-f]{64}\"/\1\"$actual\"/" \
  "$cask"
grep -Fqx "  version \"$version\"" "$cask"
grep -Fqx "  sha256 \"$actual\"" "$cask"
