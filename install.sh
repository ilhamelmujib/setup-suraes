#!/usr/bin/env bash
# Installs a suraes release for this runner into the tool cache and adds it to PATH.
# Input: VERSION (a version or `latest`), TOKEN (optional, for the GitHub API).
set -euo pipefail

repo=ilhamelmujib/suraes
version=${VERSION:-latest}
version=${version#v}

if [ "$version" = latest ]; then
  header="Accept: application/vnd.github+json"
  if [ -n "${TOKEN:-}" ]; then header="Authorization: Bearer $TOKEN"; fi
  tag=$(curl -fsSL -H "$header" "https://api.github.com/repos/$repo/releases/latest" |
    sed -n 's/.*"tag_name": *"\([^"]*\)".*/\1/p' | head -n 1)
  if [ -z "$tag" ]; then
    echo "::error::cannot find the latest suraes release" >&2
    exit 1
  fi
  version=${tag#v}
fi

case "$(uname -s)" in
  Linux) os=linux ;;
  Darwin) os=macos ;;
  *) echo "::error::suraes has no release for $(uname -s); use Linux or macOS runners" >&2; exit 1 ;;
esac
case "$(uname -m)" in
  x86_64 | amd64) arch=x86_64 ;;
  arm64 | aarch64) arch=aarch64 ;;
  *) echo "::error::suraes has no release for $(uname -m)" >&2; exit 1 ;;
esac

name="suraes-$version-$arch-$os"
dir="${RUNNER_TOOL_CACHE:-$HOME/.cache}/suraes/$version/$arch-$os"
if [ ! -x "$dir/$name/bin/suraes" ]; then
  tmp=$(mktemp -d)
  base="https://github.com/$repo/releases/download/v$version"
  curl -fsSL --retry 3 -o "$tmp/$name.tar.gz" "$base/$name.tar.gz"
  curl -fsSL --retry 3 -o "$tmp/SHA256SUMS" "$base/SHA256SUMS"
  (
    cd "$tmp"
    grep " $name.tar.gz\$" SHA256SUMS > want
    if [ ! -s want ]; then
      echo "::error::SHA256SUMS of $version has no $name.tar.gz" >&2
      exit 1
    fi
    if command -v sha256sum > /dev/null; then sha256sum -c want; else shasum -a 256 -c want; fi
  )
  mkdir -p "$dir"
  tar -xzf "$tmp/$name.tar.gz" -C "$dir"
  rm -rf "$tmp"
fi

echo "$dir/$name/bin" >> "$GITHUB_PATH"
echo "version=$version" >> "$GITHUB_OUTPUT"
"$dir/$name/bin/suraes" version
