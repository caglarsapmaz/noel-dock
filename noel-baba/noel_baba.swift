// Noel Baba — Dock'un hemen üstünde karlı zeminde kayıp duran küçük animasyon.
// Tıklamaları engellemez; menü çubuğundaki 🎅 simgesinden gizlenir/kapatılır.
import AppKit
import QuartzCore
import IOKit.ps

// MARK: - Çizim yardımcıları
func C(_ hex: UInt32, _ a: CGFloat = 1) -> CGColor {
    CGColor(red: CGFloat((hex >> 16) & 0xff) / 255, green: CGFloat((hex >> 8) & 0xff) / 255,
            blue: CGFloat(hex & 0xff) / 255, alpha: a)
}
let cs = CGColorSpaceCreateDeviceRGB()

func fillGrad(_ ctx: CGContext, _ path: CGPath, _ cols: [UInt32], _ a: CGPoint, _ b: CGPoint) {
    ctx.saveGState()
    ctx.addPath(path); ctx.clip()
    let g = CGGradient(colorsSpace: cs, colors: cols.map { C($0) } as CFArray, locations: nil)!
    ctx.drawLinearGradient(g, start: a, end: b, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    ctx.restoreGState()
}
func fill(_ ctx: CGContext, _ path: CGPath, _ col: UInt32, _ a: CGFloat = 1) {
    ctx.addPath(path); ctx.setFillColor(C(col, a)); ctx.fillPath()
}
func ell(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) -> CGPath {
    CGPath(ellipseIn: CGRect(x: x, y: y, width: w, height: h), transform: nil)
}
func circ(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat) -> CGPath { ell(x - r, y - r, r * 2, r * 2) }
func rrect(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ r: CGFloat) -> CGPath {
    CGPath(roundedRect: CGRect(x: x, y: y, width: w, height: h), cornerWidth: r, cornerHeight: r, transform: nil)
}
func fluff(_ pts: [(CGFloat, CGFloat, CGFloat)]) -> CGPath {
    let p = CGMutablePath()
    for (x, y, r) in pts { p.addPath(circ(x, y, r)) }
    return p
}

/// Yerel koordinatta (y yukarı) çizilen parçayı bir CALayer'a dönüştürür.
func part(_ bounds: CGRect, anchor: CGPoint, scale: CGFloat, _ draw: (CGContext) -> Void) -> CALayer {
    let px = Int(ceil(bounds.width * scale)), py = Int(ceil(bounds.height * scale))
    let ctx = CGContext(data: nil, width: px, height: py, bitsPerComponent: 8, bytesPerRow: 0, space: cs,
                        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    ctx.scaleBy(x: scale, y: scale)
    ctx.translateBy(x: -bounds.minX, y: -bounds.minY)
    draw(ctx)
    let l = CALayer()
    l.contents = ctx.makeImage()
    l.contentsScale = scale
    l.bounds = CGRect(origin: .zero, size: bounds.size)
    l.anchorPoint = CGPoint(x: (anchor.x - bounds.minX) / bounds.width, y: (anchor.y - bounds.minY) / bounds.height)
    l.position = anchor
    return l
}

// MARK: - Noel Baba parçaları (sağa bakıyor, ayaklar (0,0))
struct Santa {
    let root = CALayer()
    var legBack: CALayer!, legFront: CALayer!, armBack: CALayer!, armFront: CALayer!, head: CALayer!, torso: CALayer!

    init(scale: CGFloat) {
        root.bounds = CGRect(x: -45, y: -5, width: 90, height: 95)
        root.anchorPoint = CGPoint(x: 45.0 / 90, y: 5.0 / 95)

        func leg(_ hipX: CGFloat, dark: Bool) -> CALayer {
            part(CGRect(x: hipX - 10, y: -2, width: 24, height: 27), anchor: CGPoint(x: hipX, y: 22), scale: scale) { ctx in
                fillGrad(ctx, rrect(hipX - 4, 6, 8, 17, 3), dark ? [0xA00E1E, 0x6E0712] : [0xD7182A, 0x9A0C1A],
                         CGPoint(x: hipX - 4, y: 0), CGPoint(x: hipX + 4, y: 0))
                fillGrad(ctx, rrect(hipX - 6, 0, 17, 7.5, 3.5), [0x3A3A40, 0x0C0C10], CGPoint(x: 0, y: 7), CGPoint(x: 0, y: 0))
                fill(ctx, ell(hipX - 2, 4.6, 8, 2), 0xFFFFFF, 0.18)
                fillGrad(ctx, fluff([(hipX - 4, 8, 2.6), (hipX - 1, 8.4, 2.8), (hipX + 2, 8.2, 2.7), (hipX + 5, 8, 2.5)]),
                         dark ? [0xE4ECF5, 0xB9C6D6] : [0xFFFFFF, 0xD8E2EE], CGPoint(x: 0, y: 11), CGPoint(x: 0, y: 5))
            }
        }
        func arm(_ sx: CGFloat, _ sy: CGFloat, dark: Bool) -> CALayer {
            part(CGRect(x: sx - 7, y: sy - 23, width: 14, height: 27), anchor: CGPoint(x: sx, y: sy), scale: scale) { ctx in
                fillGrad(ctx, rrect(sx - 4, sy - 15, 8, 18, 4), dark ? [0xA00E1E, 0x6E0712] : [0xE8283A, 0xA50F1E],
                         CGPoint(x: sx - 4, y: 0), CGPoint(x: sx + 4, y: 0))
                fillGrad(ctx, fluff([(sx - 2.5, sy - 15, 2.6), (sx, sy - 15.5, 2.8), (sx + 2.5, sy - 15, 2.6)]),
                         [0xFFFFFF, 0xD3DEEB], CGPoint(x: 0, y: sy - 12), CGPoint(x: 0, y: sy - 18))
                fillGrad(ctx, circ(sx, sy - 19.5, 3.8), [0x3A3A40, 0x0A0A0E], CGPoint(x: sx - 3, y: sy - 17), CGPoint(x: sx + 3, y: sy - 23))
                fill(ctx, circ(sx + 3, sy - 18, 1.7), 0x111116)
            }
        }
        legBack = leg(-5, dark: true)
        legFront = leg(6, dark: false)
        armBack = arm(-9, 44, dark: true)
        armFront = arm(9, 44, dark: false)

        torso = part(CGRect(x: -30, y: 14, width: 52, height: 40), anchor: CGPoint(x: 0, y: 22), scale: scale) { ctx in
            // çuval
            let sack = CGMutablePath()
            sack.move(to: CGPoint(x: -14, y: 49))
            sack.addCurve(to: CGPoint(x: -28, y: 28), control1: CGPoint(x: -24, y: 48), control2: CGPoint(x: -30, y: 38))
            sack.addCurve(to: CGPoint(x: -12, y: 22), control1: CGPoint(x: -27, y: 20), control2: CGPoint(x: -16, y: 20))
            sack.closeSubpath()
            fillGrad(ctx, sack, [0xB07A45, 0x6E4520], CGPoint(x: -26, y: 45), CGPoint(x: -14, y: 22))
            ctx.setStrokeColor(C(0xE8C46A)); ctx.setLineWidth(1.6)
            ctx.move(to: CGPoint(x: -18, y: 47)); ctx.addLine(to: CGPoint(x: -13, y: 44)); ctx.strokePath()
            // gövde
            let body = ell(-16, 18, 32, 32)
            fillGrad(ctx, body, [0xF2394A, 0xC8142A, 0x8F0B18], CGPoint(x: -8, y: 48), CGPoint(x: 12, y: 20))
            ctx.saveGState(); ctx.addPath(body); ctx.clip()
            fill(ctx, CGPath(rect: CGRect(x: -17, y: 28.5, width: 34, height: 4.6), transform: nil), 0x15151A)
            fillGrad(ctx, CGPath(rect: CGRect(x: 4, y: 33, width: 4.5, height: 18), transform: nil), [0xFFFFFF, 0xDCE5F0],
                     CGPoint(x: 4, y: 0), CGPoint(x: 8.5, y: 0))
            ctx.restoreGState()
            ctx.setStrokeColor(C(0xF4C542)); ctx.setLineWidth(1.4)
            ctx.stroke(CGRect(x: 3.2, y: 28.2, width: 6.6, height: 5.2))
            fillGrad(ctx, fluff([(-13, 21.5, 3.4), (-8.5, 20, 3.8), (-3, 19.4, 3.9), (2.5, 19.4, 3.9), (8, 20, 3.8), (12.5, 21.5, 3.4)]),
                     [0xFFFFFF, 0xD3DEEB], CGPoint(x: 0, y: 24), CGPoint(x: 0, y: 16))
        }

        head = part(CGRect(x: -22, y: 40, width: 40, height: 44), anchor: CGPoint(x: 2, y: 47), scale: scale) { ctx in
            // yüz
            fillGrad(ctx, circ(3, 58, 8.5), [0xFAD7BD, 0xE9AE8C], CGPoint(x: 0, y: 66), CGPoint(x: 0, y: 50))
            fill(ctx, circ(9.5, 56, 2.2), 0xFF8A8A, 0.55)
            // sakal
            let beard = fluff([(-5, 56, 4.2), (-5, 51.5, 4.4), (-2, 47.5, 4.6), (3, 45.5, 4.8), (8, 47, 4.6), (11.5, 50.5, 4.0),
                               (2, 51, 6), (6.5, 50.5, 4.5), (-1.5, 53, 4.5)])
            fillGrad(ctx, beard, [0xFFFFFF, 0xE6EDF6, 0xBFCCDD], CGPoint(x: 0, y: 56), CGPoint(x: 0, y: 41))
            // bıyık + burun
            fill(ctx, ell(4.2, 52.6, 6.5, 3.8), 0xF4F7FB)
            fill(ctx, ell(9.2, 52.4, 6, 3.6), 0xF4F7FB)
            fillGrad(ctx, circ(10.6, 56.4, 2.5), [0xFF9A8F, 0xE0534F], CGPoint(x: 9, y: 58), CGPoint(x: 12, y: 54))
            // gözler + kaşlar
            fill(ctx, ell(5.0, 58.6, 1.8, 2.4), 0x1A1A22)
            fill(ctx, ell(9.8, 58.8, 1.7, 2.3), 0x1A1A22)
            fill(ctx, circ(5.6, 60.4, 0.5), 0xFFFFFF)
            fill(ctx, circ(10.4, 60.5, 0.5), 0xFFFFFF)
            fill(ctx, ell(3.8, 61.8, 4, 1.8), 0xFFFFFF)
            fill(ctx, ell(9, 62, 3.6, 1.7), 0xFFFFFF)
            // şapka
            let cone = CGMutablePath()
            cone.move(to: CGPoint(x: -7, y: 66))
            cone.addCurve(to: CGPoint(x: -2, y: 80), control1: CGPoint(x: -7, y: 74), control2: CGPoint(x: -5, y: 79))
            cone.addCurve(to: CGPoint(x: -16, y: 73), control1: CGPoint(x: -8, y: 81), control2: CGPoint(x: -13, y: 78))
            cone.addCurve(to: CGPoint(x: -6, y: 76), control1: CGPoint(x: -12, y: 75), control2: CGPoint(x: -9, y: 76))
            cone.addCurve(to: CGPoint(x: 13, y: 66), control1: CGPoint(x: 2, y: 77), control2: CGPoint(x: 11, y: 74))
            cone.closeSubpath()
            fillGrad(ctx, cone, [0xFF4D5A, 0xD3172A, 0x8F0B18], CGPoint(x: -4, y: 80), CGPoint(x: 10, y: 66))
            fillGrad(ctx, fluff([(-8, 65.5, 3.2), (-4, 66.3, 3.4), (0, 66.6, 3.5), (4, 66.6, 3.5), (8, 66.3, 3.4), (12, 65.5, 3.2)]),
                     [0xFFFFFF, 0xD3DEEB], CGPoint(x: 0, y: 70), CGPoint(x: 0, y: 62))
            fillGrad(ctx, fluff([(-16.5, 72.5, 3.6), (-18, 73.5, 2), (-15, 75, 2), (-17.5, 71, 2)]),
                     [0xFFFFFF, 0xD3DEEB], CGPoint(x: 0, y: 77), CGPoint(x: 0, y: 69))
        }

        for l in [legBack!, armBack!, torso!, legFront!, head!, armFront!] { root.addSublayer(l) }
    }
}

// MARK: - Zemin
let santaScale: CGFloat = 0.72
func groundY(_ x: CGFloat) -> CGFloat {
    14 + 4 * sin(x / 95) + 2.5 * sin(x / 37 + 1.3) + 2 * sin(x / 213 + 0.7)
}
func groundSlope(_ x: CGFloat) -> CGFloat { (groundY(x + 2) - groundY(x - 2)) / 4 }

func dotImage(_ r: CGFloat, _ blur: Bool) -> CGImage {
    let s = Int(r * 2 + 4)
    let ctx = CGContext(data: nil, width: s, height: s, bitsPerComponent: 8, bytesPerRow: 0, space: cs,
                        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    let c = CGFloat(s) / 2
    if blur {
        let g = CGGradient(colorsSpace: cs, colors: [C(0xFFFFFF), C(0xFFFFFF, 0)] as CFArray, locations: [0.35, 1])!
        ctx.drawRadialGradient(g, startCenter: CGPoint(x: c, y: c), startRadius: 0, endCenter: CGPoint(x: c, y: c),
                               endRadius: r + 1, options: [])
    } else {
        ctx.setFillColor(C(0xFFFFFF)); ctx.fillEllipse(in: CGRect(x: c - r, y: c - r, width: r * 2, height: r * 2))
    }
    return ctx.makeImage()!
}

// MARK: - Bereli çocuklar
struct KidStyle {
    var coat: [UInt32]; var beanie: UInt32; var beanieDark: UInt32; var stripe: UInt32
    var scarf: UInt32; var pants: UInt32; var mitten: UInt32; var skin: [UInt32] = [0xFAD7BD, 0xE9AE8C]
}

/// Sağa bakan çocuk, ayaklar (0,0), boy ≈ 44pt.
final class Kid {
    let root = CALayer()
    var legB: CALayer!, legF: CALayer!, armB: CALayer!, armF: CALayer!, head: CALayer!, body: CALayer!

    init(_ st: KidStyle, scale: CGFloat) {
        root.bounds = CGRect(x: -20, y: -3, width: 40, height: 50)
        root.anchorPoint = CGPoint(x: 0.5, y: 3.0 / 50)
        func leg(_ hx: CGFloat, dark: Bool) -> CALayer {
            part(CGRect(x: hx - 5, y: -1, width: 12, height: 15), anchor: CGPoint(x: hx, y: 12), scale: scale) { ctx in
                fillGrad(ctx, rrect(hx - 2.3, 2.5, 4.6, 10.5, 2), dark ? [st.pants, 0x101830] : [st.pants, 0x1C2A4A],
                         CGPoint(x: hx - 2, y: 0), CGPoint(x: hx + 2, y: 0))
                fillGrad(ctx, rrect(hx - 3, 0, 8, 4.2, 2), [0x6B4428, 0x3A2412], CGPoint(x: 0, y: 4), CGPoint(x: 0, y: 0))
            }
        }
        func arm(_ sx: CGFloat, _ sy: CGFloat, dark: Bool) -> CALayer {
            part(CGRect(x: sx - 4, y: sy - 13, width: 8, height: 16), anchor: CGPoint(x: sx, y: sy), scale: scale) { ctx in
                fillGrad(ctx, rrect(sx - 2.3, sy - 9.5, 4.6, 11.5, 2.3), dark ? [st.coat[1], st.coat[1]] : st.coat,
                         CGPoint(x: sx - 2, y: 0), CGPoint(x: sx + 2, y: 0))
                fill(ctx, circ(sx, sy - 10.2, 2.6), st.mitten)
                fill(ctx, circ(sx - 0.8, sy - 9.4, 0.8), 0xFFFFFF, 0.25)
            }
        }
        legB = leg(-2.6, dark: true); legF = leg(2.6, dark: false)
        armB = arm(-4.5, 23.5, dark: true); armF = arm(4.5, 23.5, dark: false)
        body = part(CGRect(x: -10, y: 9, width: 20, height: 19), anchor: CGPoint(x: 0, y: 11), scale: scale) { ctx in
            fillGrad(ctx, rrect(-7, 10.5, 14, 15.5, 6), st.coat, CGPoint(x: -6, y: 26), CGPoint(x: 6, y: 10))
            ctx.setStrokeColor(C(0x000000, 0.25)); ctx.setLineWidth(0.7)
            ctx.move(to: CGPoint(x: 2.5, y: 11)); ctx.addLine(to: CGPoint(x: 2.5, y: 24)); ctx.strokePath()
            fill(ctx, rrect(-7, 10.5, 14, 2.6, 1.3), 0xFFFFFF, 0.35)
            // atkı ucu
            fillGrad(ctx, rrect(-4.5, 16.5, 3.2, 9, 1.4), [st.scarf, st.scarf], .zero, CGPoint(x: 0, y: 1))
            fill(ctx, CGPath(rect: CGRect(x: -4.5, y: 19, width: 3.2, height: 1.2), transform: nil), 0xFFFFFF, 0.8)
        }
        head = part(CGRect(x: -11, y: 22, width: 23, height: 25), anchor: CGPoint(x: 0.5, y: 25), scale: scale) { ctx in
            fillGrad(ctx, rrect(-6.5, 24, 14, 3.4, 1.7), [st.scarf, st.scarf], .zero, CGPoint(x: 0, y: 1))
            fill(ctx, CGPath(rect: CGRect(x: -2, y: 24, width: 1.4, height: 3.4), transform: nil), 0xFFFFFF, 0.8)
            fill(ctx, CGPath(rect: CGRect(x: 3, y: 24, width: 1.4, height: 3.4), transform: nil), 0xFFFFFF, 0.8)
            fillGrad(ctx, circ(1, 32, 6.6), st.skin, CGPoint(x: 0, y: 38), CGPoint(x: 0, y: 26))
            fill(ctx, circ(5.6, 30.2, 1.5), 0xFF7A7A, 0.55)
            fill(ctx, ell(2.5, 31.6, 1.4, 1.9), 0x1A1A22)
            fill(ctx, ell(5.6, 31.8, 1.3, 1.8), 0x1A1A22)
            ctx.setStrokeColor(C(0x7A3B2E)); ctx.setLineWidth(0.7); ctx.setLineCap(.round)
            ctx.addArc(center: CGPoint(x: 4.6, y: 29.4), radius: 1.6, startAngle: .pi * 1.15, endAngle: .pi * 1.85, clockwise: false)
            ctx.strokePath()
            // bere
            let dome = CGMutablePath()
            dome.move(to: CGPoint(x: -6.2, y: 34))
            dome.addCurve(to: CGPoint(x: 8.2, y: 34), control1: CGPoint(x: -6, y: 43), control2: CGPoint(x: 8, y: 43))
            dome.closeSubpath()
            fillGrad(ctx, dome, [st.beanie, st.beanieDark], CGPoint(x: -4, y: 42), CGPoint(x: 6, y: 34))
            ctx.saveGState(); ctx.addPath(dome); ctx.clip()
            fill(ctx, CGPath(rect: CGRect(x: -7, y: 37.3, width: 16, height: 1.6), transform: nil), st.stripe)
            ctx.restoreGState()
            fillGrad(ctx, rrect(-7, 32.6, 16, 3.6, 1.8), [st.stripe, 0xCAD5E4], CGPoint(x: 0, y: 36), CGPoint(x: 0, y: 32))
            fillGrad(ctx, fluff([(1, 43.2, 2.5), (-0.3, 44, 1.4), (2.3, 44.2, 1.4)]), [st.stripe, 0xCAD5E4],
                     CGPoint(x: 0, y: 46), CGPoint(x: 0, y: 41))
        }
        for l in [legB!, armB!, body!, legF!, head!, armF!] { root.addSublayer(l) }
    }

    func pose(x: CGFloat, y: CGFloat, facing: CGFloat, armF a1: CGFloat, armB a2: CGFloat, legF l1: CGFloat = 0,
              legB l2: CGFloat = 0, head h: CGFloat = 0, crouch: CGFloat = 0, lean: CGFloat = 0, hop: CGFloat = 0) {
        root.position = CGPoint(x: x, y: y + hop)
        var t = CATransform3DMakeScale(1.15, 1.15 * (1 - crouch * 0.22), 1)
        t = CATransform3DConcat(CATransform3DMakeRotation(lean, 0, 0, 1), t)
        t = CATransform3DConcat(t, CATransform3DMakeScale(facing, 1, 1))
        root.transform = t
        armF.transform = CATransform3DMakeRotation(a1, 0, 0, 1)
        armB.transform = CATransform3DMakeRotation(a2, 0, 0, 1)
        legF.transform = CATransform3DMakeRotation(l1, 0, 0, 1)
        legB.transform = CATransform3DMakeRotation(l2, 0, 0, 1)
        head.transform = CATransform3DMakeRotation(h, 0, 0, 1)
    }
}

let kidStyles: [KidStyle] = [
    KidStyle(coat: [0x3D8BFF, 0x1A4FB0], beanie: 0xE53945, beanieDark: 0x9A0F1C, stripe: 0xFFFFFF, scarf: 0xFFC233, pants: 0x2A3550, mitten: 0xE53945),
    KidStyle(coat: [0xFF8A3D, 0xC2501A], beanie: 0x2BB673, beanieDark: 0x10703F, stripe: 0xFFFFFF, scarf: 0xE53945, pants: 0x34405E, mitten: 0x2BB673),
    KidStyle(coat: [0xB06BFF, 0x6A2DC0], beanie: 0xFFC233, beanieDark: 0xB07800, stripe: 0xFFFFFF, scarf: 0x3DC2FF, pants: 0x2A2F45, mitten: 0xFFC233, skin: [0xE8B48E, 0xC98B62]),
    KidStyle(coat: [0x2BB673, 0x13764A], beanie: 0x3D8BFF, beanieDark: 0x1A4FB0, stripe: 0xFFFFFF, scarf: 0xFF6FA8, pants: 0x3A3048, mitten: 0x3D8BFF, skin: [0xC68E66, 0x9C6A47]),
]

// MARK: - Kardan adam
func makeSnowman(scale: CGFloat) -> (CALayer, CALayer) {
    let snow: [UInt32] = [0xFFFFFF, 0xE8F0FB, 0xC3D3EA]
    let body = part(CGRect(x: -26, y: -2, width: 52, height: 46), anchor: .zero, scale: scale) { ctx in
        fillGrad(ctx, circ(0, 12.5, 13), snow, CGPoint(x: -6, y: 25), CGPoint(x: 6, y: 0))
        fillGrad(ctx, circ(0, 30, 9.5), snow, CGPoint(x: -5, y: 39), CGPoint(x: 5, y: 21))
        for (by, r) in [(33.5, 1.3), (29.5, 1.3), (25.5, 1.3), (15, 1.5)] as [(CGFloat, CGFloat)] { fill(ctx, circ(1.5, by, r), 0x22222A) }
        // dal kollar
        ctx.setStrokeColor(C(0x6B4428)); ctx.setLineWidth(1.6); ctx.setLineCap(.round)
        ctx.move(to: CGPoint(x: -8, y: 31)); ctx.addLine(to: CGPoint(x: -22, y: 39))
        ctx.move(to: CGPoint(x: -17, y: 36)); ctx.addLine(to: CGPoint(x: -19, y: 41.5))
        ctx.move(to: CGPoint(x: 8, y: 31)); ctx.addLine(to: CGPoint(x: 21, y: 36))
        ctx.move(to: CGPoint(x: 17, y: 34.5)); ctx.addLine(to: CGPoint(x: 21.5, y: 31))
        ctx.strokePath()
        // atkı
        fill(ctx, rrect(-8, 37, 16, 3.6, 1.8), 0xE53945)
        fill(ctx, rrect(3, 29, 3.6, 9, 1.6), 0xC8202E)
        fill(ctx, CGPath(rect: CGRect(x: 3, y: 31, width: 3.6, height: 1.1), transform: nil), 0xFFFFFF, 0.85)
    }
    let head = part(CGRect(x: -12, y: 36, width: 26, height: 26), anchor: CGPoint(x: 0, y: 38), scale: scale) { ctx in
        fillGrad(ctx, circ(0, 45, 7.2), snow, CGPoint(x: -4, y: 52), CGPoint(x: 4, y: 38))
        fill(ctx, circ(-1, 46.5, 1.1), 0x22222A); fill(ctx, circ(3, 46.5, 1.1), 0x22222A)
        let carrot = CGMutablePath()
        carrot.move(to: CGPoint(x: 1, y: 45.3)); carrot.addLine(to: CGPoint(x: 10.5, y: 43.6)); carrot.addLine(to: CGPoint(x: 1, y: 43.2))
        carrot.closeSubpath()
        fillGrad(ctx, carrot, [0xFFA23D, 0xE0601A], CGPoint(x: 1, y: 45), CGPoint(x: 1, y: 43))
        for k in 0..<5 { fill(ctx, circ(-3.2 + CGFloat(k) * 1.6, 41.3 - (k == 0 || k == 4 ? 0 : 0.7), 0.55), 0x22222A) }
        // silindir şapka
        fill(ctx, rrect(-7.5, 50.5, 15, 2.2, 1.1), 0x15151C)
        fillGrad(ctx, rrect(-5, 52, 10, 8, 1), [0x3A3A46, 0x101016], CGPoint(x: -5, y: 0), CGPoint(x: 5, y: 0))
        fill(ctx, CGPath(rect: CGRect(x: -5, y: 53, width: 10, height: 1.8), transform: nil), 0xE53945)
    }
    return (body, head)
}

// MARK: - Kar topu
struct Snowball {
    let layer: CALayer
    var p0: CGPoint, p1: CGPoint, apex: CGFloat, t: CGFloat = 0, dur: CGFloat
    var target: Int          // 0/1: çocuk, 2: Noel Baba, -1: yer
    var hit: Bool
}

enum FightState { case idle, scoop, wind, throwing, duck, flinch }

final class Village {
    var snowmanX: CGFloat = 0, fightX: CGFloat = 0
    var snowman: CALayer!, snowHead: CALayer!
    var patter: Kid!, roller: Kid!, fighters: [Kid] = []
    var ball = CALayer()
    var fState: [FightState] = [.idle, .idle], fT: [CGFloat] = [0, 0], fWait: [CGFloat] = [1.2, 2.4]
    var balls: [Snowball] = []
    let fx = CAEmitterLayer()
    var root: CALayer!
    var scale: CGFloat = 2

    func build(in root: CALayer, width: CGFloat, scale: CGFloat) {
        self.root = root; self.scale = scale
        snowmanX = (width * 0.30).rounded(); fightX = (width * 0.70).rounded()
        balls.removeAll()
        let (b, h) = makeSnowman(scale: scale)
        snowman = b; snowHead = h
        snowman.position = CGPoint(x: snowmanX, y: groundY(snowmanX) + 1)
        snowman.addSublayer(snowHead)
        snowHead.position = CGPoint(x: 26, y: 40)   // gövde katmanı içinde (bounds orijini -26,-2)
        root.addSublayer(snowman)
        patter = Kid(kidStyles[0], scale: scale)
        roller = Kid(kidStyles[1], scale: scale)
        fighters = [Kid(kidStyles[2], scale: scale), Kid(kidStyles[3], scale: scale)]
        // yuvarlanan kar topu
        let r: CGFloat = 9
        let bimg = part(CGRect(x: -r - 1, y: -r - 1, width: r * 2 + 2, height: r * 2 + 2), anchor: .zero, scale: scale) { ctx in
            fillGrad(ctx, circ(0, 0, r), [0xFFFFFF, 0xE3ECF8, 0xBCCDE6], CGPoint(x: -4, y: r), CGPoint(x: 4, y: -r))
            ctx.setStrokeColor(C(0xA9BDD9, 0.7)); ctx.setLineWidth(0.8)
            ctx.addArc(center: CGPoint(x: -2, y: 1), radius: 5, startAngle: 0.3, endAngle: 2.2, clockwise: false)
            ctx.strokePath()
            ctx.addArc(center: CGPoint(x: 2, y: -2), radius: 4, startAngle: 3.4, endAngle: 5.2, clockwise: false)
            ctx.strokePath()
        }
        ball = bimg
        // kale (kar siperleri) — çocukların önünde
        for k in [patter!, roller!, fighters[0], fighters[1]] { root.addSublayer(k.root) }
        root.addSublayer(ball)
        for side in [CGFloat(-1), 1] {
            let fx0 = fightX + side * 46
            let fort = part(CGRect(x: -16, y: -2, width: 32, height: 16), anchor: .zero, scale: scale) { ctx in
                let p = fluff([(-10, 3, 6), (-3, 5, 7), (4, 4.5, 6.5), (10, 3, 5.5)])
                fillGrad(ctx, p, [0xFFFFFF, 0xDCE7F6, 0xB8CBE6], CGPoint(x: 0, y: 12), CGPoint(x: 0, y: -2))
                for (x, y) in [(-6, 7.5), (1, 9), (7, 7)] as [(CGFloat, CGFloat)] { fill(ctx, circ(x, y, 1.8), 0xFFFFFF) }
            }
            fort.position = CGPoint(x: fx0, y: groundY(fx0) - 1)
            root.addSublayer(fort)
        }
        let puff = CAEmitterCell()
        puff.contents = dotImage(2, true)
        puff.birthRate = 120; puff.lifetime = 0.5; puff.lifetimeRange = 0.2
        puff.velocity = 45; puff.velocityRange = 25; puff.emissionRange = .pi
        puff.yAcceleration = -160; puff.scale = 0.5; puff.scaleRange = 0.3; puff.alphaSpeed = -1.8
        fx.emitterCells = [puff]; fx.birthRate = 0; fx.contentsScale = scale
        root.addSublayer(fx)
    }

    func burst(_ p: CGPoint, _ amount: Float = 1.5) { fx.emitterPosition = p; fx.birthRate = amount }

    func throwBall(from k: Int, santaX: CGFloat, santaV: CGFloat) {
        let me = fighters[k], other = 1 - k
        let facing: CGFloat = k == 0 ? 1 : -1
        let hand = CGPoint(x: me.root.position.x + facing * 7, y: me.root.position.y + 30)
        let between = santaX > fightX - 70 && santaX < fightX + 70
        var target = other, hit = CGFloat.random(in: 0...1) < 0.55
        var end: CGPoint
        let dur = CGFloat.random(in: 0.65...0.85)
        if between && CGFloat.random(in: 0...1) < 0.7 {
            target = 2; hit = true
            let sx = santaX + santaV * dur
            end = CGPoint(x: sx, y: groundY(sx) + 40 * santaScale)
        } else {
            let o = fighters[other].root.position
            if hit {
                end = CGPoint(x: o.x, y: o.y + 32)
                if CGFloat.random(in: 0...1) < 0.35 { hit = false; fState[other] = .duck; fT[other] = -dur + 0.3 }
                if !hit { end = CGPoint(x: o.x + facing * 30, y: groundY(o.x + facing * 30)) }
            } else {
                let ex = o.x + facing * CGFloat.random(in: -40 ... -18)
                end = CGPoint(x: ex, y: groundY(ex)); target = -1
            }
        }
        let l = CALayer()
        l.contents = dotImage(2.6, false)
        l.bounds = CGRect(x: 0, y: 0, width: 9.2, height: 9.2)
        l.position = hand
        l.shadowColor = C(0x1B2A44); l.shadowOpacity = 0.35; l.shadowRadius = 1.2; l.shadowOffset = CGSize(width: 0, height: -1)
        root.addSublayer(l)
        balls.append(Snowball(layer: l, p0: hand, p1: end, apex: CGFloat.random(in: 26...40), dur: dur, target: target, hit: hit))
    }

    /// Her karede: Noel Baba bilgisi alır, Noel Baba'ya isabet olursa true döner.
    func update(dt: CGFloat, clock: CGFloat, santaX: CGFloat, santaV: CGFloat) -> Bool {
        var santaHit = false
        let near = { (x: CGFloat) in abs(santaX - x) < 75 }

        // kardan adamı sıvazlayan çocuk
        let px = snowmanX - 21
        let pat = sin(clock * 7)
        if near(px) {
            let w = sin(clock * 12)
            patter.pose(x: px, y: groundY(px) + 1, facing: santaX < px ? -1 : 1, armF: 2.6 + w * 0.4, armB: 0.3, head: 0.1, hop: max(0, sin(clock * 9)) * 2)
        } else {
            patter.pose(x: px, y: groundY(px) + 1, facing: 1, armF: 1.7 + pat * 0.35, armB: 1.2 + pat * 0.2, head: -0.05 + pat * 0.04)
            if pat > 0.97 { burst(CGPoint(x: snowmanX - 7, y: groundY(snowmanX) + 28), 0.25) }
        }
        snowHead.transform = CATransform3DMakeRotation(sin(clock * 1.3) * 0.06, 0, 0, 1)

        // kar topu yuvarlayan çocuk
        let s = sin(clock * 0.55)
        let bx = snowmanX + 62 + 34 * s
        let dir: CGFloat = cos(clock * 0.55) >= 0 ? 1 : -1
        let r: CGFloat = 6.5 + 2.2 * (0.5 + 0.5 * sin(clock * 0.13))
        ball.position = CGPoint(x: bx, y: groundY(bx) + r)
        ball.transform = CATransform3DConcat(CATransform3DMakeRotation(-(bx - snowmanX) / r, 0, 0, 1),
                                             CATransform3DMakeScale(r / 9, r / 9, 1))
        let rx = bx - dir * (r + 7)
        if near(rx) && abs(santaV) > 20 {
            let w = sin(clock * 12)
            roller.pose(x: rx, y: groundY(rx), facing: santaX < rx ? -1 : 1, armF: 2.7 + w * 0.4, armB: 2.5 - w * 0.4, hop: max(0, sin(clock * 10)) * 2.5)
        } else {
            let step = sin(clock * 6)
            roller.pose(x: rx, y: groundY(rx), facing: dir, armF: 1.35, armB: 1.25, legF: 0.35 * step, legB: -0.35 * step, lean: -0.22 * dir * dir, hop: abs(step) * 0.8)
        }

        // kar topu savaşı
        for k in 0..<2 {
            let kid = fighters[k]
            let facing: CGFloat = k == 0 ? 1 : -1
            let kx = fightX - facing * 62
            fT[k] += dt
            var a1: CGFloat = 0.4, a2: CGFloat = -0.3, crouch: CGFloat = 0, lean: CGFloat = 0, head: CGFloat = 0, hop: CGFloat = 0
            switch fState[k] {
            case .idle:
                let b = sin(clock * 3 + CGFloat(k))
                a1 = 0.5 + b * 0.1; a2 = -0.4; hop = max(0, b) * 0.6
                if fT[k] > fWait[k] { fState[k] = .scoop; fT[k] = 0 }
            case .scoop:
                crouch = min(1, fT[k] / 0.15); a1 = -0.2; a2 = 0.2; lean = -0.35
                if fT[k] > 0.45 { fState[k] = .wind; fT[k] = 0 }
            case .wind:
                a1 = -1.2 - 1.4 * min(1, fT[k] / 0.25); a2 = 0.9; lean = 0.15
                if fT[k] > 0.3 { fState[k] = .throwing; fT[k] = 0; throwBall(from: k, santaX: santaX, santaV: santaV) }
            case .throwing:
                a1 = -2.6 + 4.6 * min(1, fT[k] / 0.12); a2 = -0.6; lean = -0.25
                if fT[k] > 0.4 { fState[k] = .idle; fT[k] = 0; fWait[k] = CGFloat.random(in: 0.6...2.2) }
            case .duck:
                crouch = fT[k] < 0 ? 0 : 1; a1 = 2.4; a2 = 2.2; head = 0.3
                if fT[k] > 0.55 { fState[k] = .idle; fT[k] = 0; fWait[k] = 0.4 }
            case .flinch:
                a1 = 2.8; a2 = 2.6; lean = 0.35; head = 0.4; hop = sin(min(1, fT[k] / 0.3) * .pi) * 3
                if fT[k] > 0.6 { fState[k] = .idle; fT[k] = 0; fWait[k] = 0.3 }
            }
            kid.pose(x: kx, y: groundY(kx), facing: facing, armF: a1, armB: a2, head: head, crouch: crouch, lean: lean, hop: hop)
        }

        // uçan toplar
        var keep: [Snowball] = []
        for var b in balls {
            b.t += dt / b.dur
            let t = min(b.t, 1)
            if b.target == 2 { // Noel Baba'yı takip et
                b.p1.x += santaV * dt
                b.p1.y = groundY(santaX) + 40 * santaScale
            }
            let x = b.p0.x + (b.p1.x - b.p0.x) * t
            let y = b.p0.y + (b.p1.y - b.p0.y) * t + b.apex * 4 * t * (1 - t)
            b.layer.position = CGPoint(x: x, y: y)
            if b.t >= 1 {
                b.layer.removeFromSuperlayer()
                burst(CGPoint(x: x, y: y), b.hit ? 2.2 : 1.2)
                if b.target == 2 { santaHit = true }
                else if b.hit && b.target >= 0 && b.target < 2 { fState[b.target] = .flinch; fT[b.target] = 0 }
            } else { keep.append(b) }
        }
        balls = keep
        fx.birthRate = max(0, fx.birthRate - Float(dt) * 6)
        return santaHit
    }
}

// MARK: - Sahne
enum Phase { case push, glide, brake, turn, wobble, fall, lie, getUp }

final class Scene {
    let window: NSWindow
    let rootLayer = CALayer()
    var santa: Santa
    let spray = CAEmitterLayer()
    let snowfall = CAEmitterLayer()
    let shadow = CALayer()
    var x: CGFloat = 200, v: CGFloat = 0, dir: CGFloat = 1
    var phase: Phase = .push, t: CGFloat = 0, clock: CGFloat = 0
    var tilt: CGFloat = 0, flip: CGFloat = 1, fallTilt: CGFloat = 0
    var width: CGFloat = 1000
    let height: CGFloat = 120
    var last = CACurrentMediaTime()
    var timer: Timer?
    let village = Village()
    var userHidden = false
    var asleep = false
    var paused = false
    var fps: Double = 60
    var fsHidden = false
    var dockFrame = NSRect.zero

    init() {
        window = NSWindow(contentRect: .zero, styleMask: .borderless, backing: .buffered, defer: false)
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = false
        window.ignoresMouseEvents = true
        window.level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.dockWindow)) + 1)
        window.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
        let view = NSView()
        view.wantsLayer = true
        view.layer = rootLayer
        window.contentView = view
        santa = Santa(scale: 2)
        layout()
        NotificationCenter.default.addObserver(forName: NSApplication.didChangeScreenParametersNotification,
                                               object: nil, queue: .main) { [weak self] _ in self?.layout() }
        window.orderFrontRegardless()
        fps = preferredFPS()
        startLoop()
        // güç kaynağı değişince kare hızını ayarla
        let pw = Timer(timeInterval: 20, repeats: true) { [weak self] _ in
            guard let self else { return }
            let f = self.preferredFPS()
            if f != self.fps { self.fps = f; if !self.paused { self.startLoop() } }
        }
        RunLoop.main.add(pw, forMode: .common)
        // ekran uykusu / kilit → dur
        let wnc = NSWorkspace.shared.notificationCenter
        wnc.addObserver(forName: NSWorkspace.screensDidSleepNotification, object: nil, queue: .main) { [weak self] _ in self?.asleep = true; self?.applyVisibility() }
        wnc.addObserver(forName: NSWorkspace.sessionDidResignActiveNotification, object: nil, queue: .main) { [weak self] _ in self?.asleep = true; self?.applyVisibility() }
        wnc.addObserver(forName: NSWorkspace.screensDidWakeNotification, object: nil, queue: .main) { [weak self] _ in self?.asleep = false; self?.applyVisibility() }
        wnc.addObserver(forName: NSWorkspace.sessionDidBecomeActiveNotification, object: nil, queue: .main) { [weak self] _ in self?.asleep = false; self?.applyVisibility() }
        let dnc = DistributedNotificationCenter.default()
        dnc.addObserver(forName: .init("com.apple.screenIsLocked"), object: nil, queue: .main) { [weak self] _ in self?.asleep = true; self?.applyVisibility() }
        dnc.addObserver(forName: .init("com.apple.screenIsUnlocked"), object: nil, queue: .main) { [weak self] _ in self?.asleep = false; self?.applyVisibility() }
        let fs = Timer(timeInterval: 0.25, repeats: true) { [weak self] _ in self?.checkFullscreen() }
        RunLoop.main.add(fs, forMode: .common)
        let nc = NSWorkspace.shared.notificationCenter
        for name in [NSWorkspace.activeSpaceDidChangeNotification, NSWorkspace.didActivateApplicationNotification] {
            nc.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                // geçiş animasyonu sırasında art arda kontrol et
                for d in [0.0, 0.03, 0.08, 0.15, 0.25, 0.4] {
                    DispatchQueue.main.asyncAfter(deadline: .now() + d) { self?.checkFullscreen() }
                }
            }
        }
    }

    /// Pilde ya da Düşük Güç modunda 30 kare, prizdeyken 60 kare.
    func preferredFPS() -> Double {
        if ProcessInfo.processInfo.isLowPowerModeEnabled { return 30 }
        let src = IOPSGetProvidingPowerSourceType(nil)?.takeRetainedValue() as String?
        return src == kIOPSBatteryPowerValue ? 30 : 60
    }

    func startLoop() {
        timer?.invalidate()
        last = CACurrentMediaTime()
        timer = Timer(timeInterval: 1.0 / fps, repeats: true) { [weak self] _ in self?.tick() }
        timer!.tolerance = 0.002
        RunLoop.main.add(timer!, forMode: .common)
    }

    /// Gizliyken her şeyi dondur: zamanlayıcı yok, Core Animation durur → ~0 işlemci.
    func setPaused(_ p: Bool) {
        guard p != paused else { return }
        paused = p
        let L = rootLayer
        if p {
            timer?.invalidate(); timer = nil
            let t = L.convertTime(CACurrentMediaTime(), from: nil)
            L.speed = 0; L.timeOffset = t
        } else {
            let po = L.timeOffset
            L.speed = 1; L.timeOffset = 0; L.beginTime = 0
            L.beginTime = L.convertTime(CACurrentMediaTime(), from: nil) - po
            startLoop()
        }
    }

    /// Dock ekranını kaplayan başka bir pencere (tam ekran video, oyun, tam ekran uygulama) varsa gizlen.
    func checkFullscreen() {
        if userHidden || asleep { return }
        let scr = dockScreen()
        let primaryH = NSScreen.screens[0].frame.height
        // CG koordinatı: sol-üst köken
        let target = CGRect(x: scr.frame.minX, y: primaryH - scr.frame.maxY, width: scr.frame.width, height: scr.frame.height)
        var covered = false
        let me = ProcessInfo.processInfo.processIdentifier
        if let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] {
            for w in list {
                guard (w[kCGWindowLayer as String] as? Int) == 0,
                      (w[kCGWindowOwnerPID as String] as? Int32) != me,
                      let bd = w[kCGWindowBounds as String] as? [String: CGFloat],
                      let b = CGRect(dictionaryRepresentation: bd as CFDictionary) else { continue }
                if (w[kCGWindowAlpha as String] as? CGFloat ?? 1) < 0.5 { continue }
                if b.minX <= target.minX + 1 && b.minY <= target.minY + 1 &&
                   b.maxX >= target.maxX - 1 && b.maxY >= target.maxY - 1 { covered = true; break }
            }
        }
        if covered != fsHidden { fsHidden = covered; applyVisibility() }
        // Dock gerçekten görünürken konumu değiştiyse yeniden yerleş
        if !covered && scr.visibleFrame.minY > scr.frame.minY + 1 && scr.visibleFrame != dockFrame { layout() }
    }

    func applyVisibility() {
        if userHidden || fsHidden || asleep {
            window.alphaValue = 0
            window.orderOut(nil)
            setPaused(true)
        } else {
            setPaused(false)
            window.alphaValue = 0
            window.orderFrontRegardless()
            NSAnimationContext.runAnimationGroup { c in
                c.duration = 0.18
                window.animator().alphaValue = 1
            }
        }
    }

    /// Dock'un olduğu ekranı bul (alt kısmı görünür alandan kesilen ekran).
    func dockScreen() -> NSScreen {
        NSScreen.screens.first { $0.visibleFrame.minY > $0.frame.minY + 1 } ?? NSScreen.main ?? NSScreen.screens[0]
    }

    func layout() {
        let scr = dockScreen()
        dockFrame = scr.visibleFrame
        let scale = scr.backingScaleFactor
        width = scr.frame.width
        window.setFrame(NSRect(x: scr.frame.minX, y: scr.visibleFrame.minY - 6, width: width, height: height), display: true)
        rootLayer.sublayers?.forEach { $0.removeFromSuperlayer() }
        rootLayer.frame = CGRect(x: 0, y: 0, width: width, height: height)
        rootLayer.contentsScale = scale

        // kar yağışı
        let flake = CAEmitterCell()
        flake.contents = dotImage(3, true)
        flake.birthRate = Float(width / 70)
        flake.lifetime = 7
        flake.velocity = 18; flake.velocityRange = 8
        flake.emissionLongitude = -.pi / 2; flake.emissionRange = 0.4
        flake.xAcceleration = 3; flake.yAcceleration = -2
        flake.scale = 0.5; flake.scaleRange = 0.35
        flake.alphaSpeed = -0.08
        flake.spin = 0; flake.spinRange = 1
        snowfall.emitterCells = [flake]
        snowfall.emitterShape = .line
        snowfall.emitterPosition = CGPoint(x: width / 2, y: height + 4)
        snowfall.emitterSize = CGSize(width: width, height: 1)
        snowfall.contentsScale = scale
        applySnow()
        rootLayer.addSublayer(snowfall)

        // karlı zemin
        let path = CGMutablePath()
        path.move(to: CGPoint(x: 0, y: 0))
        var gx: CGFloat = 0
        while gx <= width { path.addLine(to: CGPoint(x: gx, y: groundY(gx))); gx += 4 }
        path.addLine(to: CGPoint(x: width, y: 0))
        path.closeSubpath()
        let mask = CAShapeLayer(); mask.path = path
        let snow = CAGradientLayer()
        snow.frame = rootLayer.bounds
        snow.colors = [C(0xFFFFFF), C(0xEAF2FF), C(0xC6D8F2)]
        snow.locations = [0.85, 0.92, 1.0]
        snow.startPoint = CGPoint(x: 0.5, y: 1); snow.endPoint = CGPoint(x: 0.5, y: 0)
        snow.mask = mask
        let edge = CAShapeLayer()
        edge.path = path
        edge.fillColor = nil
        edge.strokeColor = C(0x9FB8DA, 0.0)
        edge.shadowColor = C(0x1B2A44); edge.shadowOpacity = 0.35; edge.shadowRadius = 3; edge.shadowOffset = CGSize(width: 0, height: 1)
        edge.shadowPath = path
        rootLayer.addSublayer(edge)
        rootLayer.addSublayer(snow)
        // parıltılar
        for i in 0..<Int(width / 28) {
            let sx = CGFloat(i) * 28 + CGFloat((i * 53) % 19)
            let sp = CALayer()
            sp.contents = dotImage(1.2, true)
            sp.frame = CGRect(x: sx, y: groundY(sx) - 4 - CGFloat((i * 7) % 6), width: 4, height: 4)
            sp.opacity = 0.0
            let a = CABasicAnimation(keyPath: "opacity")
            a.fromValue = 0; a.toValue = 0.9; a.duration = 0.9 + Double((i * 11) % 7) / 5
            a.autoreverses = true; a.repeatCount = .infinity; a.beginTime = CACurrentMediaTime() + Double(i % 9) / 3
            sp.add(a, forKey: "parilti")
            rootLayer.addSublayer(sp)
        }

        // gölge + Noel Baba + kar serpintisi
        shadow.contents = dotImage(20, true)
        shadow.bounds = CGRect(x: 0, y: 0, width: 46, height: 8)
        shadow.opacity = 0.18
        rootLayer.addSublayer(shadow)
        village.build(in: rootLayer, width: width, scale: scale)
        rootLayer.addSublayer(santa.root)

        let puff = CAEmitterCell()
        puff.contents = dotImage(2.5, true)
        puff.birthRate = 140
        puff.lifetime = 0.7; puff.lifetimeRange = 0.3
        puff.velocity = 70; puff.velocityRange = 40
        puff.emissionRange = 0.6
        puff.yAcceleration = -260
        puff.scale = 0.6; puff.scaleRange = 0.4
        puff.alphaSpeed = -1.3
        spray.emitterCells = [puff]
        spray.birthRate = 0
        spray.contentsScale = scale
        rootLayer.addSublayer(spray)
        x = min(max(x, 80), width - 80)
    }

    func burst(_ amount: Float) { spray.birthRate = amount }

    var snowOn: Bool {
        get { UserDefaults.standard.object(forKey: "karYagisi") as? Bool ?? true }
        set { UserDefaults.standard.set(newValue, forKey: "karYagisi"); applySnow() }
    }
    /// Kapatınca ekrandaki taneler de anında kaybolur; açınca yukarıdan yeniden başlar.
    func applySnow() {
        CATransaction.begin(); CATransaction.setDisableActions(true)
        snowfall.birthRate = snowOn ? 1 : 0
        snowfall.isHidden = !snowOn
        CATransaction.commit()
    }

    func tick() {
        let now = CACurrentMediaTime()
        let dt = CGFloat(min(now - last, 1.0 / 20))
        last = now
        t += dt; clock += dt
        let margin: CGFloat = 70
        var accel: CGFloat = 0
        var sprayRate: Float = 0
        var armF: CGFloat = 0.5, armB: CGFloat = -0.5, legF: CGFloat = 0, legB: CGFloat = 0, bob: CGFloat = 0
        var targetTilt: CGFloat = 0

        let nearEdge = (dir > 0 && x > width - margin - v * v / 500) || (dir < 0 && x < margin + v * v / 500)

        switch phase {
        case .push:
            accel = dir * 420
            let s = sin(t * 11)
            legF = 0.45 * s; legB = -0.45 * s
            armF = 0.3 - 0.6 * s; armB = -0.3 + 0.6 * s
            bob = abs(s) * 1.6
            targetTilt = -0.18
            if t > 0.9 || abs(v) > 300 { phase = .glide; t = 0 }
            if nearEdge { phase = .brake; t = 0 }
        case .glide:
            accel = -v * 0.25
            legF = 0.35; legB = -0.35
            armF = 1.2 + 0.1 * sin(clock * 3); armB = -1.2 + 0.1 * sin(clock * 3 + 1)
            targetTilt = -0.08
            if nearEdge { phase = .brake; t = 0 }
            else if abs(v) < 90 { phase = .push; t = 0 }
            else if t > 0.6 && CGFloat.random(in: 0...1) < dt * 0.22 { phase = .wobble; t = 0 }
        case .brake:
            accel = -v * 2.6
            legF = 0.6; legB = 0.25
            armF = 1.6; armB = 0.9
            targetTilt = 0.28
            sprayRate = Float(min(abs(v), 250) / 250 * 160)
            if abs(v) < 12 { v = 0; phase = .turn; t = 0 }
        case .turn:
            let k = min(t / 0.35, 1)
            flip = dir * cos(k * .pi)
            bob = sin(k * .pi) * 6
            legF = 0.2; legB = -0.2
            armF = 2.4; armB = -2.4
            if k >= 1 { dir = -dir; flip = dir; phase = .push; t = 0 }
        case .wobble:
            accel = -v * 0.35
            let decay = max(0, 1 - t / 1.6)
            targetTilt = sin(t * 15) * 0.38 * decay
            armF = 1.5 + sin(t * 22) * 1.3; armB = -1.5 + cos(t * 19) * 1.3
            legF = 0.3 + sin(t * 17) * 0.4; legB = -0.3 + cos(t * 15) * 0.4
            sprayRate = 30
            if nearEdge { phase = .brake; t = 0 }
            else if t > 1.6 { phase = CGFloat.random(in: 0...1) < 0.35 ? .fall : .push; t = 0 }
        case .fall:
            accel = -v * 0.9
            let k = min(t / 0.28, 1)
            fallTilt = k * 1.25
            armF = 2.6; armB = 0.6; legF = -0.9; legB = -1.3
            sprayRate = 90
            if k >= 1 { phase = .lie; t = 0; burst(3) }
        case .lie:
            accel = -v * 2.5
            fallTilt = 1.25 + sin(t * 9) * 0.03
            armF = 2.4 + sin(t * 6) * 0.3; armB = 0.8; legF = -0.9 + sin(t * 8) * 0.2; legB = -1.3
            sprayRate = Float(min(abs(v), 200) / 200 * 80)
            if t > 1.3 && abs(v) < 5 { phase = .getUp; t = 0 }
        case .getUp:
            let k = min(t / 0.5, 1)
            fallTilt = 1.25 * (1 - k * k)
            armF = 2.4 * (1 - k) + 0.5 * k; armB = 0.8 * (1 - k) - 0.5 * k
            legF = -0.9 * (1 - k); legB = -1.3 * (1 - k)
            bob = sin(k * .pi) * 3
            if k >= 1 { fallTilt = 0; phase = .push; t = 0 }
        }

        // eğim etkisi: yokuş aşağı hızlanır
        let slope = groundSlope(x)
        accel += -slope * 260
        v += accel * dt
        v = max(min(v, 340), -340)
        if phase == .turn { v = 0 }
        x += v * dt
        if x < 40 { x = 40; v = abs(v) * 0.3 }
        if x > width - 40 { x = width - 40; v = -abs(v) * 0.3 }

        tilt += (targetTilt - tilt) * min(1, dt * 10)
        let gy = groundY(x)
        let slopeAngle = atan(slope)

        CATransaction.begin()
        CATransaction.setDisableActions(true)
        let r = santa.root
        r.position = CGPoint(x: x, y: gy - 1 + bob)
        var tr = CATransform3DMakeScale(santaScale, santaScale, 1)
        tr = CATransform3DConcat(tr, CATransform3DMakeRotation(tilt - fallTilt, 0, 0, 1))
        tr = CATransform3DConcat(tr, CATransform3DMakeScale(flip, 1, 1))
        tr = CATransform3DConcat(tr, CATransform3DMakeRotation(slopeAngle, 0, 0, 1))
        r.transform = tr
        santa.armFront.transform = CATransform3DMakeRotation(armF, 0, 0, 1)
        santa.armBack.transform = CATransform3DMakeRotation(armB, 0, 0, 1)
        santa.legFront.transform = CATransform3DMakeRotation(legF, 0, 0, 1)
        santa.legBack.transform = CATransform3DMakeRotation(legB, 0, 0, 1)
        santa.head.transform = CATransform3DMakeRotation(sin(clock * 2.2) * 0.06 - tilt * 0.4, 0, 0, 1)
        shadow.position = CGPoint(x: x, y: gy - 1)
        shadow.transform = CATransform3DMakeScale(santaScale * (1 + fallTilt * 0.5), santaScale, 1)

        spray.emitterPosition = CGPoint(x: x + (fallTilt > 0.5 ? -dir * 12 * santaScale : 0), y: gy + 2)
        spray.emitterCells?.first?.emissionLongitude = v >= 0 ? .pi * 0.8 : .pi * 0.2
        let target = sprayRate / 140
        spray.birthRate = spray.birthRate > target ? max(target, spray.birthRate * 0.9) : target
        if village.update(dt: dt, clock: clock, santaX: x, santaV: v) {
            // kar topu isabet etti: sendele!
            if phase == .push || phase == .glide { phase = .wobble; t = 0 }
            v *= 0.6
        }
        CATransaction.commit()
    }
}

// MARK: - Açılışta başlat (LaunchAgent)
enum AutoStart {
    static let label = "local.caglar.noelbaba"
    static var plistURL: URL {
        FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/LaunchAgents/\(label).plist")
    }
    static var isOn: Bool { FileManager.default.fileExists(atPath: plistURL.path) }
    static func set(_ on: Bool) {
        if on {
            let dict: [String: Any] = [
                "Label": label,
                "ProgramArguments": ["/usr/bin/open", "-a", Bundle.main.bundlePath],
                "RunAtLoad": true,
                "LimitLoadToSessionType": "Aqua",
            ]
            try? FileManager.default.createDirectory(at: plistURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            (dict as NSDictionary).write(to: plistURL, atomically: true)
        } else {
            try? FileManager.default.removeItem(at: plistURL)
        }
    }
}

// MARK: - Dil (Türkçe sistemde Türkçe, diğerlerinde İngilizce)
let turkce = Locale.preferredLanguages.first?.hasPrefix("tr") ?? false
func yazi(_ t: String, _ e: String) -> String { turkce ? t : e }

// MARK: - Uygulama
final class AppDelegate: NSObject, NSApplicationDelegate {
    var scene: Scene!
    var item: NSStatusItem!

    func applicationDidFinishLaunching(_ n: Notification) {
        scene = Scene()
        item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        item.button?.title = "🎅"
        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: yazi("Noel Baba'yı gizle", "Hide Santa"), action: #selector(toggle(_:)), keyEquivalent: "h"))
        menu.addItem(NSMenuItem(title: yazi("Kar yağışı", "Snowfall"), action: #selector(toggleSnow(_:)), keyEquivalent: "k"))
        menu.items.last?.state = scene.snowOn ? .on : .off
        let auto = NSMenuItem(title: yazi("Açılışta başlat", "Launch at login"), action: #selector(toggleAuto(_:)), keyEquivalent: "")
        auto.state = AutoStart.isOn ? .on : .off
        menu.addItem(auto)
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: yazi("Çıkış", "Quit"), action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        for m in menu.items where m.action != #selector(NSApplication.terminate(_:)) { m.target = self }
        item.menu = menu
        // Test modu: --kare <klasör> → karelerin görüntüsünü kaydet ve çık
        if let i = CommandLine.arguments.firstIndex(of: "--kare"), i + 1 < CommandLine.arguments.count {
            let dir = CommandLine.arguments[i + 1]
            var n = 0
            let ara = CommandLine.arguments.count > i + 2 ? Double(CommandLine.arguments[i + 2]) ?? 0.35 : 0.35
            let adet = CommandLine.arguments.count > i + 3 ? Int(CommandLine.arguments[i + 3]) ?? 24 : 24
            Timer.scheduledTimer(withTimeInterval: ara, repeats: true) { [weak self] tm in
                guard let s = self?.scene else { return }
                let L = s.rootLayer, sc: CGFloat = 2
                let w = Int(L.bounds.width * sc), h = Int(L.bounds.height * sc)
                let ctx = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0, space: cs,
                                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                ctx.setFillColor(C(0x2B2F3A)); ctx.fill(CGRect(x: 0, y: 0, width: w, height: h))
                ctx.scaleBy(x: sc, y: sc)
                L.presentation()?.render(in: ctx) ?? L.render(in: ctx)
                let rep = NSBitmapImageRep(cgImage: ctx.makeImage()!)
                try? rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: "\(dir)/kare\(n).png"))
                n += 1
                if n >= adet { tm.invalidate(); NSApp.terminate(nil) }
            }
        }
    }

    @objc func toggle(_ m: NSMenuItem) {
        scene.userHidden.toggle()
        m.title = scene.userHidden ? yazi("Noel Baba'yı göster", "Show Santa") : yazi("Noel Baba'yı gizle", "Hide Santa")
        scene.applyVisibility()
    }
    @objc func toggleAuto(_ m: NSMenuItem) {
        AutoStart.set(!AutoStart.isOn)
        m.state = AutoStart.isOn ? .on : .off
    }
    @objc func toggleSnow(_ m: NSMenuItem) {
        scene.snowOn.toggle()
        m.state = scene.snowOn ? .on : .off
    }
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let delegate = AppDelegate()
app.delegate = delegate
app.run()
