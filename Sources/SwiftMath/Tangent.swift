//
//  Tangent.swift
//  SwiftMath
//
//  musl's tanf and __tandf, from FreeBSD's msun: Copyright (C) 1993 by Sun
//  Microsystems, Inc. All rights reserved. Developed at SunPro, a Sun
//  Microsystems, Inc. business. Permission to use, copy, modify, and
//  distribute this software is freely granted, provided that this notice is
//  preserved.
//

extension Math {

    /// The tangent of `x`, in radians.
    public static func tan(_ x: Float) -> Float {
        var ix = bits(x)
        let negative = ix >> 31 != 0
        ix &= 0x7fff_ffff
        let xd = Double(x)
        if ix <= 0x3f49_0fda { // |x| ~<= π/4
            if ix < 0x3980_0000 { // |x| < 2^-12
                return x
            }
            return tanKernel(xd, odd: false)
        }
        if ix <= 0x407b_53d1 { // |x| ~<= 5π/4
            if ix <= 0x4016_cbe3 { // |x| ~<= 3π/4
                return tanKernel(negative ? xd + piOver2 : xd - piOver2, odd: true)
            }
            return tanKernel(negative ? xd + 2 * piOver2 : xd - 2 * piOver2, odd: false)
        }
        if ix <= 0x40e2_31d5 { // |x| ~<= 9π/4
            if ix <= 0x40af_eddf { // |x| ~<= 7π/4
                return tanKernel(negative ? xd + 3 * piOver2 : xd - 3 * piOver2, odd: true)
            }
            return tanKernel(negative ? xd + 4 * piOver2 : xd - 4 * piOver2, odd: false)
        }
        if ix >= 0x7f80_0000 { // tan(inf or nan) is nan
            return x - x
        }
        let (n, y) = remainderOfPiOver2(x)
        return tanKernel(y, odd: n & 1 != 0)
    }

    /// musl's `__tandf`: tan(x) for |x| ~<= π/4, or -1/tan(x) when `odd`.
    /// |tan(x)/x - t(x)| < 2^-25.5.
    static func tanKernel(_ x: Double, odd: Bool) -> Float {
        let t0: Double = 0x15554d3418c99f.0p-54 // 0.333331395030791399758
        let t1: Double = 0x1112fd38999f72.0p-55 // 0.133392002712976742718
        let t2: Double = 0x1b54c91d865afe.0p-57 // 0.0533812378445670393523
        let t3: Double = 0x191df3908c33ce.0p-58 // 0.0245283181166547278873
        let t4: Double = 0x185dadfcecf44e.0p-61 // 0.00297435743359967304927
        let t5: Double = 0x1362b9bf971bcd.0p-59 // 0.00946564784943673166728
        let z = x * x
        var r = t4 + z * t5
        let t = t2 + z * t3
        let w = z * z
        let s = z * x
        let u = t0 + z * t1
        r = (x + s * u) + (s * w) * (t + w * r)
        return Float(odd ? -1.0 / r : r)
    }
}
