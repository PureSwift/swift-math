//
//  ArcSine.swift
//  SwiftMath
//
//  musl's asinf, from FreeBSD's msun: Copyright (C) 1993 by Sun
//  Microsystems, Inc. All rights reserved. Developed at SunPro, a Sun
//  Microsystems, Inc. business. Permission to use, copy, modify, and
//  distribute this software is freely granted, provided that this notice is
//  preserved.
//

extension Math {

    /// The arcsine of `x`, in radians, in -π/2…π/2; nan outside -1…1.
    public static func asin(_ x: Float) -> Float {
        let pio2 = 1.570796326794896558e+00
        func r(_ z: Float) -> Float {
            let pS0: Float = 1.6666586697e-01
            let pS1: Float = -4.2743422091e-02
            let pS2: Float = -8.6563630030e-03
            let qS1: Float = -7.0662963390e-01
            let p = z * (pS0 + z * (pS1 + z * pS2))
            let q = 1 + z * qS1
            return p / q
        }
        let hx = bits(x)
        let ix = hx & 0x7fff_ffff
        if ix >= 0x3f80_0000 { // |x| >= 1 or nan
            if ix == 0x3f80_0000 { // asin(±1) = ±π/2, inexact
                return Float(Double(x) * pio2 + 0x1p-120)
            }
            return 0 / (x - x)
        }
        if ix < 0x3f00_0000 { // |x| < 0.5
            // 2^-126 <= |x| < 2^-12: x itself, without raising underflow.
            if ix < 0x3980_0000 && ix >= 0x0080_0000 {
                return x
            }
            return x + x * r(x * x)
        }
        // 0.5 <= |x| < 1
        let z = (1 - float(ix)) * 0.5
        let s = Double(z).squareRoot()
        let result = Float(pio2 - 2 * (s + s * Double(r(z))))
        return hx >> 31 != 0 ? -result : result
    }
}
