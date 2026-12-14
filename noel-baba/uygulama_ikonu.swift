// NoelBaba.app ikonu: gece mavisi squircle, kar yağışı, karlı tepeler ve gülümseyen Noel Baba.
// Kullanım: swiftc uygulama_ikonu.swift -o uygulama_ikonu && ./uygulama_ikonu ikon_1024.png
import AppKit

let S: CGFloat = 1024
let cs = CGColorSpaceCreateDeviceRGB()
func C(_ h: UInt32, _ a: CGFloat = 1) -> CGColor {
    CGColor(red: CGFloat((h >> 16) & 0xff) / 255, green: CGFloat((h >> 8) & 0xff) / 255, blue: CGFloat(h & 0xff) / 255, alpha: a)
}
func grad(_ ctx: CGContext, _ p: CGPath, _ cols: [UInt32], _ a: CGPoint, _ b: CGPoint, shadow: CGFloat = 0, blur: CGFloat = 18) {
    ctx.saveGState()
    if shadow > 0 { ctx.setShadow(offset: CGSize(width: 0, height: -8), blur: blur, color: C(0x050B25, shadow)) }
    ctx.beginTransparencyLayer(auxiliaryInfo: nil)
    ctx.addPath(p); ctx.clip()
    ctx.drawLinearGradient(CGGradient(colorsSpace: cs, colors: cols.map { C($0) } as CFArray, locations: nil)!,
                           start: a, end: b, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    ctx.endTransparencyLayer(); ctx.restoreGState()
}
func circ(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat) -> CGPath { CGPath(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2), transform: nil) }
func fluff(_ pts: [(CGFloat, CGFloat, CGFloat)]) -> CGPath { let p = CGMutablePath(); for (x, y, r) in pts { p.addPath(circ(x, y, r)) }; return p }
func fill(_ ctx: CGContext, _ p: CGPath, _ c: UInt32, _ a: CGFloat = 1) { ctx.addPath(p); ctx.setFillColor(C(c, a)); ctx.fillPath() }

let ctx = CGContext(data: nil, width: Int(S), height: Int(S), bitsPerComponent: 8, bytesPerRow: 0, space: cs,
                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
let R = CGRect(x: 100, y: 100, width: 824, height: 824)
let body = CGPath(roundedRect: R, cornerWidth: 185, cornerHeight: 185, transform: nil)

// arka plan: gece gökyüzü
ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: -10), blur: 24, color: C(0x000000, 0.35))
grad(ctx, body, [0x3C74F0, 0x1F3FA8, 0x101E5C], CGPoint(x: 0, y: 924), CGPoint(x: 0, y: 100))
ctx.restoreGState()

ctx.saveGState()
ctx.addPath(body); ctx.clip()
// ışıltı
let glow = CGGradient(colorsSpace: cs, colors: [C(0x8FB8FF, 0.45), C(0x8FB8FF, 0)] as CFArray, locations: [0, 1])!
ctx.drawRadialGradient(glow, startCenter: CGPoint(x: 512, y: 600), startRadius: 0, endCenter: CGPoint(x: 512, y: 600), endRadius: 420, options: [])
// kar taneleri
var seed: UInt64 = 7
func rnd() -> CGFloat { seed = seed &* 6364136223846793005 &+ 1442695040888963407; return CGFloat(seed >> 33) / CGFloat(1 << 31) }
for _ in 0..<55 {
    let x = 110 + rnd() * 804, y = 330 + rnd() * 590, r = 4 + rnd() * 9
    fill(ctx, circ(x, y, r), 0xFFFFFF, 0.35 + rnd() * 0.5)
}
// karlı tepeler
let back = CGMutablePath(); back.move(to: CGPoint(x: 80, y: 80))
back.addLine(to: CGPoint(x: 80, y: 330)); back.addCurve(to: CGPoint(x: 560, y: 300), control1: CGPoint(x: 250, y: 420), control2: CGPoint(x: 420, y: 380))
back.addCurve(to: CGPoint(x: 950, y: 360), control1: CGPoint(x: 700, y: 230), control2: CGPoint(x: 850, y: 300))
back.addLine(to: CGPoint(x: 950, y: 80)); back.closeSubpath()
grad(ctx, back, [0xDCE8FA, 0xAFC6EA], CGPoint(x: 0, y: 400), CGPoint(x: 0, y: 100))
let front = CGMutablePath(); front.move(to: CGPoint(x: 80, y: 80))
front.addLine(to: CGPoint(x: 80, y: 230)); front.addCurve(to: CGPoint(x: 950, y: 250), control1: CGPoint(x: 350, y: 330), control2: CGPoint(x: 650, y: 140))
front.addLine(to: CGPoint(x: 950, y: 80)); front.closeSubpath()
grad(ctx, front, [0xFFFFFF, 0xE4EDFA], CGPoint(x: 0, y: 300), CGPoint(x: 0, y: 100), shadow: 0.25)
ctx.restoreGState()

// Noel Baba başı (merkez 512, 500)
let cx: CGFloat = 512, cy: CGFloat = 520
// sakal (arkada, büyük)
let beard = fluff([(cx - 150, cy - 10, 70), (cx - 130, cy - 90, 78), (cx - 70, cy - 160, 85), (cx, cy - 185, 90),
                   (cx + 70, cy - 160, 85), (cx + 130, cy - 90, 78), (cx + 150, cy - 10, 70), (cx, cy - 80, 120)])
grad(ctx, beard, [0xFFFFFF, 0xEEF3FA, 0xC7D5EA], CGPoint(x: 0, y: cy), CGPoint(x: 0, y: cy - 270), shadow: 0.45, blur: 26)
// yüz
grad(ctx, circ(cx, cy + 40, 128), [0xFCDCC4, 0xEFB792], CGPoint(x: 0, y: cy + 170), CGPoint(x: 0, y: cy - 90))
fill(ctx, circ(cx - 78, cy + 8, 30), 0xFF7F86, 0.45)
fill(ctx, circ(cx + 78, cy + 8, 30), 0xFF7F86, 0.45)
// gülen gözler
ctx.setStrokeColor(C(0x2A1E22)); ctx.setLineWidth(15); ctx.setLineCap(.round)
for ex in [cx - 52, cx + 52] {
    ctx.addArc(center: CGPoint(x: ex, y: cy + 48), radius: 22, startAngle: .pi * 0.15, endAngle: .pi * 0.85, clockwise: false)
    ctx.strokePath()
}
// kaşlar
fill(ctx, fluff([(cx - 70, cy + 98, 17), (cx - 45, cy + 104, 17)]), 0xFFFFFF)
fill(ctx, fluff([(cx + 45, cy + 104, 17), (cx + 70, cy + 98, 17)]), 0xFFFFFF)
// bıyık
let mus = CGMutablePath()
for s in [CGFloat(-1), 1] {
    mus.move(to: CGPoint(x: cx, y: cy - 10))
    mus.addCurve(to: CGPoint(x: cx + s * 120, y: cy - 6), control1: CGPoint(x: cx + s * 40, y: cy + 40), control2: CGPoint(x: cx + s * 100, y: cy + 30))
    mus.addCurve(to: CGPoint(x: cx, y: cy - 40), control1: CGPoint(x: cx + s * 90, y: cy - 55), control2: CGPoint(x: cx + s * 30, y: cy - 55))
    mus.closeSubpath()
}
grad(ctx, mus, [0xFFFFFF, 0xDCE5F2], CGPoint(x: 0, y: cy + 30), CGPoint(x: 0, y: cy - 50), shadow: 0.25, blur: 10)
// burun
let nose = CGGradient(colorsSpace: cs, colors: [C(0xFFC2B8), C(0xF0605A), C(0xB8323A)] as CFArray, locations: [0, 0.45, 1])!
ctx.saveGState(); ctx.addPath(circ(cx, cy + 10, 34)); ctx.clip()
ctx.drawRadialGradient(nose, startCenter: CGPoint(x: cx - 10, y: cy + 24), startRadius: 0, endCenter: CGPoint(x: cx, y: cy + 10), endRadius: 36, options: [])
ctx.restoreGState()

// şapka: koni sağa sarkıyor
let cone = CGMutablePath()
cone.move(to: CGPoint(x: cx - 160, y: cy + 140))
cone.addCurve(to: CGPoint(x: cx + 40, y: cy + 330), control1: CGPoint(x: cx - 150, y: cy + 260), control2: CGPoint(x: cx - 60, y: cy + 340))
cone.addCurve(to: CGPoint(x: cx + 250, y: cy + 210), control1: CGPoint(x: cx + 140, y: cy + 320), control2: CGPoint(x: cx + 230, y: cy + 290))
cone.addCurve(to: CGPoint(x: cx + 150, y: cy + 250), control1: CGPoint(x: cx + 220, y: cy + 230), control2: CGPoint(x: cx + 180, y: cy + 250))
cone.addCurve(to: CGPoint(x: cx + 165, y: cy + 140), control1: CGPoint(x: cx + 150, y: cy + 210), control2: CGPoint(x: cx + 160, y: cy + 170))
cone.closeSubpath()
grad(ctx, cone, [0xFF5A64, 0xDC1B2D, 0x8E0A18], CGPoint(x: cx - 100, y: cy + 320), CGPoint(x: cx + 180, y: cy + 140), shadow: 0.4, blur: 20)
let fold = CGMutablePath()
fold.move(to: CGPoint(x: cx + 250, y: cy + 210))
fold.addCurve(to: CGPoint(x: cx + 150, y: cy + 250), control1: CGPoint(x: cx + 220, y: cy + 230), control2: CGPoint(x: cx + 180, y: cy + 250))
fold.addCurve(to: CGPoint(x: cx + 215, y: cy + 268), control1: CGPoint(x: cx + 170, y: cy + 275), control2: CGPoint(x: cx + 200, y: cy + 278))
fold.closeSubpath()
fill(ctx, fold, 0x000000, 0.25)
// kürk bant + ponpon
let band = fluff((0...9).map { k in (cx - 175 + CGFloat(k) * 39, cy + 140 + CGFloat(k % 2) * 6, CGFloat(40)) })
grad(ctx, band, [0xFFFFFF, 0xEDF2F9, 0xC3D2E8], CGPoint(x: 0, y: cy + 185), CGPoint(x: 0, y: cy + 95), shadow: 0.35, blur: 14)
let pom = fluff([(cx + 262, cy + 190, 52), (cx + 230, cy + 205, 26), (cx + 290, cy + 215, 26), (cx + 270, cy + 150, 26), (cx + 235, cy + 165, 24)])
grad(ctx, pom, [0xFFFFFF, 0xE9EFF8, 0xBFCFE6], CGPoint(x: 0, y: cy + 250), CGPoint(x: 0, y: cy + 130), shadow: 0.35, blur: 14)

let rep = NSBitmapImageRep(cgImage: ctx.makeImage()!)
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
print("✓ ikon yazıldı")
