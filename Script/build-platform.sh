#!/bin/bash

set -euo pipefail

cd "$(dirname "$0")/.."

if [ ! -f .root ]; then
    echo "[!] repository root not found. Run this script from a libghostty-spm checkout."
    exit 1
fi

SOURCE_DIR=${1:-}
PLATFORM_GROUP=${2:-}
OUTPUT_DIR=${3:-}

if [ -z "$SOURCE_DIR" ] || [ -z "$PLATFORM_GROUP" ] || [ -z "$OUTPUT_DIR" ]; then
    echo "Usage: $0 <source_dir> <platform_group> <output_dir>"
    exit 1
fi

if [ ! -d "$SOURCE_DIR" ]; then
    echo "[!] Ghostty source directory not found: $SOURCE_DIR"
    exit 1
fi

build_variant() {
    local variant_dir="$OUTPUT_DIR/$1"
    local target="${2%%@*}"
    local cpu=
    if [ "$target" != "$2" ]; then
        cpu=${2#*@}
    fi
    ZIG_CPU="$cpu" ./Script/build-ghostty.sh "$SOURCE_DIR" "$target" "$variant_dir"
}

mkdir -p "$OUTPUT_DIR"

case "$PLATFORM_GROUP" in
    macos)
        build_variant "macosx" "aarch64-macos"
        ;;
    ios)
        build_variant "iphoneos" "aarch64-ios"
        build_variant "iphonesimulator" "aarch64-ios-simulator@apple_a17"
        ;;
    maccatalyst)
        build_variant "maccatalyst" "aarch64-maccatalyst@apple_a17"
        ;;
    tvos)
        build_variant "appletvos" "aarch64-tvos"
        build_variant "appletvsimulator" "aarch64-tvos-simulator@apple_a17"
        ;;
    visionos)
        build_variant "xros" "aarch64-visionos"
        build_variant "xrsimulator" "aarch64-visionos-simulator@apple_a17"
        ;;
    watchos)
        build_variant "watchos" "aarch64-watchos"
        build_variant "watchsimulator" "aarch64-watchos-simulator@apple_a17"
        ;;
    *)
        echo "[!] unknown platform group: $PLATFORM_GROUP. Expected one of: macos, ios, maccatalyst, tvos, visionos, watchos"
        exit 1
        ;;
esac

echo "[*] built platform group: $PLATFORM_GROUP"
