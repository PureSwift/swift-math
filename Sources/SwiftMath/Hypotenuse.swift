//
//  Hypotenuse.swift
//  SwiftMath
//
//  musl's hypotf: Copyright © 2005-2020 Rich Felker, et al., MIT licensed.
//

extension Math {

    /// √(x² + y²), without overflow or underflow in between.
    public static func hypot(_ x: Float, _ y: Float) -> Float {
        var ux = bits(x) & 0x7fff_ffff
        var uy = bits(y) & 0x7fff_ffff
        if ux < uy {
            swap(&ux, &uy)
        }
        var x = float(ux)
        var y = float(uy)
        if uy == 0xff << 23 { // y is infinite: so is the result, even if x is nan
            return y
        }
        if ux >= 0xff << 23 || uy == 0 || ux - uy >= 25 << 23 {
            return x + y
        }
        var z: Float = 1
        if ux >= (0x7f + 60) << 23 {
            z = 0x1p90
            x *= 0x1p-90
            y *= 0x1p-90
        } else if uy < (0x7f - 60) << 23 {
            z = 0x1p-90
            x *= 0x1p90
            y *= 0x1p90
        }
        let sum = Double(x) * Double(x) + Double(y) * Double(y)
        return z * Float(sum).squareRoot()
    }
}
