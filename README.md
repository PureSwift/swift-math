# swift-math

Elementary functions in Swift, ported from musl's libm: `SwiftMath`'s `Math`.

```swift
import SwiftMath

let angle = Math.atan2(y, x)
let length = Math.hypot(x, y)
```

| Function | |
|---|---|
| `sin`, `cos`, `tan` | radians, with musl's argument reduction for large arguments |
| `asin`, `acos`, `atan`, `atan2` | |
| `pow` | |
| `fmod` | exact |
| `hypot` | without overflow or underflow in between |

All take and return `Float`.

## Why

- **No libm.** The module imports nothing, so it builds as Embedded Swift
  where there's no C library: a wasm guest, bare metal. There it needs
  `sqrtf` and `sqrt` (or the instructions for them) and an allocator, for
  its tables.
- **The same bits everywhere.** Each function is musl's, with its
  constants, order of operations and special cases, and Swift doesn't fuse
  a multiply and an add unless asked. The results are the same on macOS
  and Linux, arm64 and x86_64, at every optimization level, where a
  platform's libm differs from another's in the last bit. Only a nan's sign
  and payload are the processor's own.

Each is within 1 ulp of the exact result, as musl's are; `fmod` is exact.

## Tests

```bash
swift test
```

Each function is compared with the platform's libm in double precision,
over a sweep of `Float`s, and a digest of the results is the same on every
platform.

```bash
docker run --rm -v "$PWD:/src" -w /src swift:6.4.2 Scripts/build-embedded.sh
```

builds it as Embedded Swift for Linux, armv7 and x86_64 bare metal, and
wasm32, and lists the symbols each needs.

## CMake

A CMake build sits beside SwiftPM for system images such as Buildroot. It
builds `SwiftMath` as a shared library and installs it with its module into
the Swift resource directory, where the compiler finds it:

```sh
cmake -B build -G Ninja
cmake --build build
cmake --install build
```

It needs nothing else, as the library imports nothing. When cross compiling,
`SWIFT_SYSTEM_ARCH` names the architecture's directory of modules.

## Origins

- `sin`, `cos`, `tan`, `asin`, `acos`, `atan` and `atan2` are FreeBSD's
  msun, from Sun Microsystems: "Copyright (C) 1993 by Sun Microsystems,
  Inc. All rights reserved. Developed at SunPro, a Sun Microsystems, Inc.
  business. Permission to use, copy, modify, and distribute this software
  is freely granted, provided that this notice is preserved."
- `pow` is Arm's optimized-routines: "Copyright (c) 2017-2018, Arm
  Limited. SPDX-License-Identifier: MIT".
- `fmod` and `hypot` are musl's own: "Copyright © 2005-2020 Rich Felker,
  et al.", MIT licensed.

The Swift is MIT licensed (`LICENSE`). It was first `SpriteMath`, in
[swift-sprite](https://github.com/PureSwift/swift-sprite).
