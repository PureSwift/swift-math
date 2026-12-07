#!/bin/bash
# Builds SwiftMath as Embedded Swift for each target and lists the outside
# symbols it needs: Linux on this machine's architecture (the toolchain has
# Embedded's hosted standard library only for its own), armv7 and x86_64 bare
# metal, and wasm32, which AppRuntime's guests are built for.
#
#   Scripts/build-embedded.sh
#
# Needs a Swift toolchain with the Embedded standard library, such as the
# swift:6.4 image:
#
#   docker run --rm -v "$PWD:/src" -w /src swift:6.4.2 Scripts/build-embedded.sh

set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
targets=(${EMBEDDED_TARGETS:-$(uname -m)-unknown-linux-gnu armv7-none-none-eabi x86_64-unknown-none-elf wasm32-unknown-none-wasm})
build="${EMBEDDED_BUILD_DIR:-$root/.build/embedded}"

status=0
for target in "${targets[@]}"; do
    out="$build/$target"
    mkdir -p "$out"
    sources=()
    while IFS= read -r -d '' file; do sources+=("$file"); done \
        < <(find "$root/Sources/SwiftMath" -name '*.swift' -print0 | sort -z)
    if ! swiftc -enable-experimental-feature Embedded -wmo -parse-as-library -Osize -swift-version 6 \
        -target "$target" -module-name SwiftMath \
        -emit-module -emit-module-path "$out/SwiftMath.swiftmodule" \
        -c -o "$out/SwiftMath.o" "${sources[@]}"; then
        echo "error: SwiftMath doesn't build as Embedded Swift for $target" >&2
        status=1
        continue
    fi
    undefined=$(llvm-nm --undefined-only --format=just-symbols "$out/SwiftMath.o" 2>/dev/null | sort -u | tr '\n' ' ')
    echo "ok: $target${undefined:+ (needs: $undefined)}"
done
exit $status
