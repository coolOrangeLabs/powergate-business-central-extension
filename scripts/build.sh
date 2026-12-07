#!/usr/bin/env bash
# Builds the coolOrange powerGate Business Central extension:
#   this repository's AL project (app.json, src/)  ->  <publisher>_<name>_<version>.app at the repository root.
#
# Uses Microsoft's cross-platform AL compiler (dotnet tool microsoft.dynamics.businesscentral.development.tools)
# and the symbol packages of Microsoft's public MSSymbols NuGet feed, both pinned below; both are cached under
# ~/.cache/powergate/bc-al, so a second build needs no network. Runs on macOS, Linux and Windows (Git Bash).
#
#   scripts/build.sh            build the extension
#   scripts/build.sh --clean    forget the cached compiler and symbols first
set -euo pipefail

ALTOOL_VERSION="18.1.43.24897"
# The lowest Business Central version the extension supports: app.json "application" is 26.0.0.0.
BC_APP_VERSION="26.0.30643.32874"
BC_PLATFORM_VERSION="26.0.32850"
FEED="https://dynamicssmb2.pkgs.visualstudio.com/571e802d-b44b-45fc-bd41-4cfddec73b44/_packaging/b656b10c-3de0-440c-900c-bc2e4e86d84c/nuget/v3/flat2"
SYMBOLS=(
  "microsoft.platform.symbols:$BC_PLATFORM_VERSION"
  "microsoft.systemapplication.symbols.63ca2fa4-4f03-4f2b-a480-172fef340d3f:$BC_APP_VERSION"
  "microsoft.businessfoundation.symbols.f3552374-a1f2-4356-848e-196002525837:$BC_APP_VERSION"
  "microsoft.baseapplication.symbols.437dbf0e-84ff-417a-965d-ed2bb9650972:$BC_APP_VERSION"
  "microsoft.application.symbols:$BC_APP_VERSION"
)

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PROJECT="$ROOT"
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/powergate/bc-al"
TOOLS="$CACHE/altool-$ALTOOL_VERSION"
PACKAGES="$CACHE/symbols-$BC_APP_VERSION"

if [[ "${1:-}" == "--clean" ]]; then rm -rf "$CACHE"; fi

if [[ ! -x "$TOOLS/al" && ! -x "$TOOLS/al.exe" ]]; then
  echo "Installing the AL compiler $ALTOOL_VERSION ..."
  dotnet tool install microsoft.dynamics.businesscentral.development.tools \
    --version "$ALTOOL_VERSION" --tool-path "$TOOLS" >/dev/null
fi
AL="$TOOLS/al"; [[ -x "$AL" ]] || AL="$TOOLS/al.exe"

mkdir -p "$PACKAGES"
for entry in "${SYMBOLS[@]}"; do
  id="${entry%%:*}"; version="${entry##*:}"
  marker="$PACKAGES/.$id.$version"
  [[ -f "$marker" ]] && continue
  echo "Downloading $id $version ..."
  nupkg="$(mktemp)"
  curl -fsSL -o "$nupkg" "$FEED/$id/$version/$id.$version.nupkg"
  unzip -o -q -j "$nupkg" '*.app' -d "$PACKAGES"
  rm -f "$nupkg"
  touch "$marker"
done

read -r publisher name version < <(python3 -c '
import json, sys
a = json.load(open(sys.argv[1], encoding="utf-8-sig"))
print(a["publisher"].replace(" ", ""), a["name"].replace(" ", ""), a["version"])' "$PROJECT/app.json")
OUT="$PROJECT/${publisher}_${name}_${version}.app"

# Microsoft's code analyzers for a per-tenant extension: CodeCop, PerTenantExtensionCop, UICop.
ANALYZERS=()
COPS="$(dirname "$(find "$TOOLS/.store" -path '*/tools/net*/any/Microsoft.Dynamics.Nav.CodeCop.dll' | sort | tail -1)")"
for cop in CodeCop PerTenantExtensionCop UICop; do ANALYZERS+=("/analyzer:$COPS/Microsoft.Dynamics.Nav.$cop.dll"); done

echo "Compiling $(basename "$OUT") ..."
"$AL" compile "/project:$PROJECT" "/packagecachepath:$PACKAGES" "/out:$OUT" "${ANALYZERS[@]}"
echo "Built $OUT"
