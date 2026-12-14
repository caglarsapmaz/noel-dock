// Noel temalı Dock ikonu üretici — her uygulamaya farklı süsleme.
// Kullanım: noel_ikon <çıktı_klasörü> "<uygulama.app>::<stil>" ...
// Stiller: santa, geyik, hediye, isik, cobanpuskulu, elf, atki, bere, girland, silindir
import AppKit

let S: CGFloat = 1024

// MARK: - Yardımcılar
func C(_ hex: UInt32, _ a: CGFloat = 1) -> CGColor {
    CGColor(red: CGFloat((hex >> 16) & 0xff) / 255, green: CGFloat((hex >> 8) & 0xff) / 255,
            blue: CGFloat(hex & 0xff) / 255, alpha: a)
}
let cs = CGColorSpaceCreateDeviceRGB()

func newRep() -> NSBitmapImageRep {
    NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(S), pixelsHigh: Int(S),
                     bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                     colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
}

/// Eski tip (.icns) ikonlu uygulamalarda macOS ikonu gri çerçeveye küçültüyor;
/// bu durumda doğrudan paketteki .icns dosyasını kullan.
func sourceIcon(_ path: String) -> NSImage {
    let info = NSDictionary(contentsOfFile: path + "/Contents/Info.plist")
    if info?["CFBundleIconName"] == nil, var f = info?["CFBundleIconFile"] as? String {
        if !f.hasSuffix(".icns") { f += ".icns" }
        if let img = NSImage(contentsOfFile: path + "/Contents/Resources/" + f) { return img }
    }
    return NSWorkspace.shared.icon(forFile: path)
}

func renderIcon(_ path: String) -> NSBitmapImageRep {
    let rep = drawIcon(sourceIcon(path))
    // .icns kare/squircle değilse (serbest biçimli logo) macOS'un çerçeveli sürümüne dön
    let R = alphaBBox(rep)
    var opaque = 0, total = 0
    let data = rep.bitmapData!, bpr = rep.bytesPerRow, h = rep.pixelsHigh
    for y in stride(from: Int(R.minY + R.height * 0.15), to: Int(R.maxY - R.height * 0.15), by: 4) {
        for x in stride(from: Int(R.minX + R.width * 0.15), to: Int(R.maxX - R.width * 0.15), by: 4) {
            total += 1
            if data[(h - 1 - y) * bpr + x * 4 + 3] > 200 { opaque += 1 }
        }
    }
    let squareish = abs(R.width - R.height) < R.width * 0.06 && R.width > S * 0.7
    if total > 0 && Double(opaque) / Double(total) > 0.97 && squareish { return rep }
    return drawIcon(NSWorkspace.shared.icon(forFile: path))
}

func drawIcon(_ icon: NSImage) -> NSBitmapImageRep {
    icon.size = NSSize(width: S, height: S)
    let rep = newRep()
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    icon.draw(in: NSRect(x: 0, y: 0, width: S, height: S), from: .zero, operation: .copy, fraction: 1)
    NSGraphicsContext.restoreGraphicsState()
    return rep
}

func alphaBBox(_ rep: NSBitmapImageRep) -> CGRect {
    let w = rep.pixelsWide, h = rep.pixelsHigh
    var minX = w, minY = h, maxX = 0, maxY = 0
    let data = rep.bitmapData!, bpr = rep.bytesPerRow
    for row in 0..<h {
        for x in 0..<w where data[row * bpr + x * 4 + 3] > 60 {
            minX = min(minX, x); maxX = max(maxX, x)
            minY = min(minY, row); maxY = max(maxY, row)
        }
    }
    if maxX <= minX { return CGRect(x: 100, y: 100, width: 824, height: 824) }
    return CGRect(x: CGFloat(minX), y: CGFloat(h - 1 - maxY),
                  width: CGFloat(maxX - minX + 1), height: CGFloat(maxY - minY + 1))
}

/// Yolu doğrusal degrade ile doldurur, isteğe bağlı gölgeyle.
func grad(_ ctx: CGContext, _ path: CGPath, _ cols: [CGColor], _ a: CGPoint, _ b: CGPoint,
          W: CGFloat, shadow: CGFloat = 0.35) {
    ctx.saveGState()
    if shadow > 0 {
        ctx.setShadow(offset: CGSize(width: 0, height: -W * 0.01), blur: W * 0.025,
                      color: CGColor(red: 0, green: 0.03, blue: 0.12, alpha: shadow))
    }
    ctx.beginTransparencyLayer(auxiliaryInfo: nil)
    ctx.addPath(path); ctx.clip()
    let g = CGGradient(colorsSpace: cs, colors: cols as CFArray, locations: nil)!
    ctx.drawLinearGradient(g, start: a, end: b, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    ctx.endTransparencyLayer()
    ctx.restoreGState()
}

let snowCols = [C(0xFFFFFF), C(0xEEF4FF), C(0xCBDDF5)]

/// Parlak süs topu / burun.
func ball(_ ctx: CGContext, _ c: CGPoint, _ r: CGFloat, _ light: UInt32, _ dark: UInt32, W: CGFloat, glow: Bool = false) {
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: glow ? 0 : -W * 0.008), blur: glow ? r * 1.4 : W * 0.02,
                  color: glow ? C(light, 0.9) : C(0x000000, 0.35))
    ctx.beginTransparencyLayer(auxiliaryInfo: nil)
    ctx.addEllipse(in: CGRect(x: c.x - r, y: c.y - r, width: r * 2, height: r * 2)); ctx.clip()
    let g = CGGradient(colorsSpace: cs, colors: [C(0xFFFFFF), C(light), C(dark)] as CFArray, locations: [0, 0.35, 1])!
    ctx.drawRadialGradient(g, startCenter: CGPoint(x: c.x - r * 0.35, y: c.y + r * 0.4), startRadius: 0,
                           endCenter: c, endRadius: r * 1.05, options: [.drawsAfterEndLocation])
    ctx.endTransparencyLayer()
    ctx.restoreGState()
}

func fluffy(_ path: CGMutablePath, from a: CGPoint, to b: CGPoint, radius: CGFloat) {
    let dist = hypot(b.x - a.x, b.y - a.y)
    let n = max(2, Int(dist / (radius * 0.75)))
    for k in 0...n {
        let t = CGFloat(k) / CGFloat(n)
        let rr = radius * (0.9 + 0.2 * CGFloat((k * 37) % 5) / 5)
        let c = CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)
        path.addEllipse(in: CGRect(x: c.x - rr, y: c.y - rr, width: rr * 2, height: rr * 2))
    }
}

func pompom(_ path: CGMutablePath, _ c: CGPoint, _ r: CGFloat) {
    path.addEllipse(in: CGRect(x: c.x - r, y: c.y - r, width: r * 2, height: r * 2))
    for a in stride(from: 0.0, to: Double.pi * 2, by: Double.pi / 4) {
        let p = CGPoint(x: c.x + cos(a) * r * 0.75, y: c.y + sin(a) * r * 0.75)
        path.addEllipse(in: CGRect(x: p.x - r * 0.42, y: p.y - r * 0.42, width: r * 0.84, height: r * 0.84))
    }
}

// MARK: - Kar örtüsü
func snowCap(_ ctx: CGContext, _ R: CGRect, seed: Int, puffFrom: CGFloat = 0.1, puffTo: CGFloat = 0.9,
             drips: [(CGFloat, CGFloat)] = [(0.62, 0.075), (0.76, 0.11), (0.90, 0.06)]) {
    let W = R.width, r = W * 0.225, top = R.maxY
    func jit(_ i: Int) -> CGFloat { CGFloat(((i * 7919 + seed * 104729) % 97)) / 97.0 }
    let shape = CGMutablePath()
    let base = top - W * 0.075
    shape.move(to: CGPoint(x: R.minX - 20, y: top + 40))
    shape.addLine(to: CGPoint(x: R.maxX + 20, y: top + 40))
    shape.addLine(to: CGPoint(x: R.maxX + 20, y: base))
    let steps = 6, stepW = (W + 40) / CGFloat(steps)
    var x = R.maxX + 20
    for i in 0..<steps {
        let nx = x - stepW
        let dip = (i % 2 == 0 ? -1 : 1) * W * (0.012 + 0.012 * jit(i))
        shape.addQuadCurve(to: CGPoint(x: nx, y: base + W * 0.01 * jit(i + 3)),
                           control: CGPoint(x: (x + nx) / 2, y: base + dip))
        x = nx
    }
    shape.closeSubpath()
    for (k, d) in drips.enumerated() {
        let dx = R.minX + W * (d.0 + 0.02 * jit(k + 11))
        let len = W * (d.1 + 0.02 * jit(k + 17))
        let dw = W * 0.05, b = base + W * 0.01
        shape.move(to: CGPoint(x: dx - dw / 2, y: b))
        shape.addQuadCurve(to: CGPoint(x: dx, y: b - len), control: CGPoint(x: dx - dw * 0.30, y: b - len * 0.75))
        shape.addQuadCurve(to: CGPoint(x: dx + dw / 2, y: b), control: CGPoint(x: dx + dw * 0.30, y: b - len * 0.75))
        shape.closeSubpath()
        let tr = dw * 0.26
        shape.addEllipse(in: CGRect(x: dx - tr, y: b - len - tr * 0.2, width: tr * 2, height: tr * 2))
    }
    ctx.saveGState()
    ctx.addPath(CGPath(roundedRect: R, cornerWidth: r, cornerHeight: r, transform: nil)); ctx.clip()
    grad(ctx, shape, snowCols, CGPoint(x: 0, y: top), CGPoint(x: 0, y: base - W * 0.15), W: W)
    ctx.restoreGState()

    let puffs = CGMutablePath()
    var px = max(R.minX + W * puffFrom, R.minX + r * 0.55)
    let end = min(R.minX + W * puffTo, R.maxX - r * 0.55)
    var i = 0
    while px < end {
        let rad = W * (0.035 + 0.03 * jit(i + 23))
        puffs.addEllipse(in: CGRect(x: px - rad, y: top - rad * 0.9, width: rad * 2, height: rad * 1.7))
        px += rad * 1.3; i += 1
    }
    grad(ctx, puffs, snowCols, CGPoint(x: 0, y: top + W * 0.06), CGPoint(x: 0, y: top - W * 0.05), W: W, shadow: 0.25)
}

func flakes(_ ctx: CGContext, _ R: CGRect) {
    let spots: [(CGFloat, CGFloat, CGFloat)] = [(0.08, 0.30, 0.022), (0.16, 0.16, 0.014), (0.86, 0.22, 0.016)]
    for s in spots {
        let c = CGPoint(x: R.minX + R.width * s.0, y: R.minY + R.height * s.1)
        let rr = R.width * s.2
        ctx.saveGState()
        ctx.setShadow(offset: .zero, blur: rr * 1.5, color: C(0x99CCFF, 0.8))
        ctx.setStrokeColor(C(0xFFFFFF, 0.95)); ctx.setLineWidth(rr * 0.32); ctx.setLineCap(.round)
        for k in 0..<3 {
            let a = CGFloat(k) * .pi / 3 + 0.3
            ctx.move(to: CGPoint(x: c.x - cos(a) * rr, y: c.y - sin(a) * rr))
            ctx.addLine(to: CGPoint(x: c.x + cos(a) * rr, y: c.y + sin(a) * rr))
        }
        ctx.strokePath()
        ctx.restoreGState()
    }
}

// MARK: - Şapka (Noel Baba / Elf)
func hat(_ ctx: CGContext, _ R: CGRect, cone: [CGColor], band: [CGColor], bell: Bool, mirror: Bool) {
    let W = R.width, bw = W * 0.55
    func P(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x * bw, y: y * bw) }
    ctx.saveGState()
    if mirror { ctx.translateBy(x: R.midX * 2, y: 0); ctx.scaleBy(x: -1, y: 1) }
    ctx.translateBy(x: R.minX + W * 0.30, y: R.maxY - W * 0.02)
    ctx.rotate(by: 0.3)
    let c = CGMutablePath()
    c.move(to: P(-0.44, 0.02))
    c.addCurve(to: P(-0.02, 0.44), control1: P(-0.40, 0.25), control2: P(-0.22, 0.44))
    c.addCurve(to: P(0.60, 0.20), control1: P(0.22, 0.46), control2: P(0.50, 0.36))
    c.addCurve(to: P(0.30, 0.24), control1: P(0.52, 0.16), control2: P(0.38, 0.22))
    c.addCurve(to: P(0.42, 0.02), control1: P(0.32, 0.16), control2: P(0.40, 0.08))
    c.closeSubpath()
    grad(ctx, c, cone, P(-0.35, 0.45), P(0.45, 0.0), W: W, shadow: 0.45)
    let fold = CGMutablePath()
    fold.move(to: P(0.60, 0.20))
    fold.addCurve(to: P(0.30, 0.24), control1: P(0.52, 0.16), control2: P(0.38, 0.22))
    fold.addCurve(to: P(0.52, 0.30), control1: P(0.36, 0.30), control2: P(0.46, 0.32))
    fold.closeSubpath()
    ctx.addPath(fold); ctx.setFillColor(C(0x000000, 0.28)); ctx.fillPath()
    let shine = CGMutablePath()
    shine.move(to: P(-0.32, 0.08))
    shine.addCurve(to: P(-0.06, 0.40), control1: P(-0.30, 0.25), control2: P(-0.18, 0.38))
    shine.addCurve(to: P(-0.24, 0.10), control1: P(-0.18, 0.32), control2: P(-0.24, 0.22))
    shine.closeSubpath()
    ctx.addPath(shine); ctx.setFillColor(C(0xFFFFFF, 0.25)); ctx.fillPath()

    let fur = CGMutablePath()
    fluffy(fur, from: P(-0.47, 0), to: P(0.47, 0), radius: 0.09 * bw)
    if bell {
        grad(ctx, fur, band, P(0, 0.1), P(0, -0.1), W: W, shadow: 0.4)
        ball(ctx, P(0.62, 0.17), 0.085 * bw, 0xFFD54A, 0xA8740A, W: W)
        ctx.setStrokeColor(C(0x5A3A00, 0.8)); ctx.setLineWidth(W * 0.008); ctx.setLineCap(.round)
        ctx.move(to: P(0.62, 0.15)); ctx.addLine(to: P(0.62, 0.11)); ctx.strokePath()
    } else {
        pompom(fur, P(0.62, 0.19), 0.11 * bw)
        grad(ctx, fur, band, P(0, 0.30), P(0, -0.12), W: W, shadow: 0.4)
    }
    ctx.restoreGState()
}

// MARK: - Ren geyiği
func reindeer(_ ctx: CGContext, _ R: CGRect) {
    let W = R.width
    for side in [CGFloat(1), -1] {
        func P(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: R.midX + side * (R.minX + x * W - R.midX), y: R.maxY + y * W)
        }
        let a = CGMutablePath()
        a.move(to: P(0.30, -0.03)); a.addCurve(to: P(0.10, 0.21), control1: P(0.18, 0.04), control2: P(0.08, 0.10))
        a.move(to: P(0.17, 0.05)); a.addQuadCurve(to: P(0.30, 0.17), control: P(0.27, 0.06))
        a.move(to: P(0.105, 0.12)); a.addQuadCurve(to: P(0.02, 0.18), control: P(0.04, 0.12))
        a.move(to: P(0.13, 0.09)); a.addQuadCurve(to: P(0.20, 0.215), control: P(0.20, 0.12))
        let stroked = a.copy(strokingWithWidth: W * 0.042, lineCap: .round, lineJoin: .round, miterLimit: 4)
        grad(ctx, stroked, [C(0xC79A63), C(0x8A5A2B), C(0x5C3A1A)], P(0.1, 0.22), P(0.3, -0.03), W: W, shadow: 0.4)
        // kulak
        let ear = CGMutablePath()
        ear.addEllipse(in: CGRect(x: -W * 0.07, y: -W * 0.035, width: W * 0.14, height: W * 0.07))
        var t = CGAffineTransform(translationX: P(0.40, -0.01).x, y: P(0.40, -0.01).y).rotated(by: side * 0.5)
        grad(ctx, ear.copy(using: &t)!, [C(0xB07C48), C(0x7A4E26)], CGPoint(x: R.midX, y: R.maxY + W * 0.03),
             CGPoint(x: R.midX, y: R.maxY - W * 0.03), W: W, shadow: 0.3)
    }
    ball(ctx, CGPoint(x: R.midX, y: R.minY + W * 0.03), W * 0.085, 0xFF3B3B, 0x9E0A12, W: W, glow: true)
}

// MARK: - Hediye kurdelesi
func gift(_ ctx: CGContext, _ R: CGRect, light: UInt32, dark: UInt32) {
    let W = R.width, r = W * 0.225
    let cx = R.maxX - W * 0.24, cy = R.maxY - W * 0.17
    ctx.saveGState()
    ctx.addPath(CGPath(roundedRect: R, cornerWidth: r, cornerHeight: r, transform: nil)); ctx.clip()
    let bands = CGMutablePath()
    bands.addRect(CGRect(x: R.minX, y: cy - W * 0.05, width: W, height: W * 0.10))
    bands.addRect(CGRect(x: cx - W * 0.05, y: R.minY, width: W * 0.10, height: W))
    grad(ctx, bands, [C(light), C(dark)], CGPoint(x: R.minX, y: R.maxY), CGPoint(x: R.maxX, y: R.minY), W: W, shadow: 0.4)
    ctx.setStrokeColor(C(0xFFFFFF, 0.35)); ctx.setLineWidth(W * 0.008)
    ctx.move(to: CGPoint(x: R.minX, y: cy + W * 0.025)); ctx.addLine(to: CGPoint(x: R.maxX, y: cy + W * 0.025))
    ctx.move(to: CGPoint(x: cx - W * 0.025, y: R.minY)); ctx.addLine(to: CGPoint(x: cx - W * 0.025, y: R.maxY))
    ctx.strokePath()
    ctx.restoreGState()
    // fiyonk
    let bow = CGMutablePath()
    for s in [CGFloat(-1), 1] {
        let loop = CGMutablePath()
        loop.move(to: .zero)
        loop.addCurve(to: CGPoint(x: s * W * 0.22, y: W * 0.10), control1: CGPoint(x: s * W * 0.05, y: W * 0.16),
                      control2: CGPoint(x: s * W * 0.20, y: W * 0.18))
        loop.addCurve(to: .zero, control1: CGPoint(x: s * W * 0.24, y: W * 0.02), control2: CGPoint(x: s * W * 0.10, y: -W * 0.02))
        let tail = CGMutablePath()
        tail.move(to: .zero)
        tail.addLine(to: CGPoint(x: s * W * 0.12, y: -W * 0.17))
        tail.addLine(to: CGPoint(x: s * W * 0.06, y: -W * 0.15))
        tail.addLine(to: CGPoint(x: s * W * 0.03, y: -W * 0.19))
        tail.addLine(to: CGPoint(x: s * W * 0.01, y: -W * 0.02))
        tail.closeSubpath()
        bow.addPath(tail); bow.addPath(loop)
    }
    var t = CGAffineTransform(translationX: cx, y: cy + W * 0.02)
    grad(ctx, bow.copy(using: &t)!, [C(light), C(dark)], CGPoint(x: cx, y: cy + W * 0.2), CGPoint(x: cx, y: cy - W * 0.2), W: W, shadow: 0.5)
    ball(ctx, CGPoint(x: cx, y: cy + W * 0.02), W * 0.045, light, dark, W: W)
}

// MARK: - Noel ışıkları
func lights(_ ctx: CGContext, _ R: CGRect, seed: Int) {
    let W = R.width
    let p0 = CGPoint(x: R.minX - W * 0.02, y: R.maxY - W * 0.03)
    let p1 = CGPoint(x: R.midX, y: R.maxY - W * 0.08)
    let p2 = CGPoint(x: R.maxX + W * 0.02, y: R.maxY - W * 0.03)
    // iki sarkma
    func q(_ a: CGPoint, _ b: CGPoint, _ t: CGFloat, sag: CGFloat) -> CGPoint {
        let m = CGPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2 - sag)
        let u = 1 - t
        return CGPoint(x: u * u * a.x + 2 * u * t * m.x + t * t * b.x, y: u * u * a.y + 2 * u * t * m.y + t * t * b.y)
    }
    let sag = W * 0.12
    ctx.saveGState()
    ctx.setStrokeColor(C(0x1E3B22)); ctx.setLineWidth(W * 0.018); ctx.setLineCap(.round)
    ctx.move(to: p0); ctx.addQuadCurve(to: p1, control: CGPoint(x: (p0.x + p1.x) / 2, y: (p0.y + p1.y) / 2 - sag))
    ctx.addQuadCurve(to: p2, control: CGPoint(x: (p1.x + p2.x) / 2, y: (p1.y + p2.y) / 2 - sag))
    ctx.strokePath()
    ctx.restoreGState()
    let colors: [(UInt32, UInt32)] = [(0xFF4B4B, 0xB00010), (0xFFD23F, 0xB07A00), (0x4BE36B, 0x0E7A2A),
                                      (0x4BB8FF, 0x0B5BA8), (0xFF6BD5, 0xA0157E)]
    var k = seed
    for (a, b) in [(p0, p1), (p1, p2)] {
        for t in [CGFloat(0.2), 0.5, 0.8] {
            let p = q(a, b, t, sag: sag)
            let (l, d) = colors[k % colors.count]; k += 1
            let bulb = CGMutablePath()
            bulb.addEllipse(in: CGRect(x: -W * 0.045, y: -W * 0.135, width: W * 0.09, height: W * 0.12))
            let ang = (t - 0.5) * 0.6
            var tr = CGAffineTransform(translationX: p.x, y: p.y).rotated(by: ang)
            ctx.saveGState()
            ctx.setShadow(offset: .zero, blur: W * 0.05, color: C(l, 0.95))
            ctx.addPath(bulb.copy(using: &tr)!); ctx.setFillColor(C(l)); ctx.fillPath()
            ctx.restoreGState()
            grad(ctx, bulb.copy(using: &tr)!, [C(0xFFFFFF), C(l), C(d)], p, CGPoint(x: p.x, y: p.y - W * 0.1), W: W, shadow: 0)
            let sock = CGMutablePath()
            sock.addRoundedRect(in: CGRect(x: -W * 0.03, y: -W * 0.035, width: W * 0.06, height: W * 0.048),
                                cornerWidth: W * 0.006, cornerHeight: W * 0.006)
            ctx.addPath(sock.copy(using: &tr)!); ctx.setFillColor(C(0x2A4A2E)); ctx.fillPath()
        }
    }
}

// MARK: - Çobanpüskülü
func holly(_ ctx: CGContext, _ R: CGRect, at anchor: CGPoint, angles: [CGFloat]) {
    let W = R.width, L = W * 0.31, w = W * 0.14
    func leaf() -> CGMutablePath {
        let p = CGMutablePath()
        p.move(to: .zero)
        let xs: [CGFloat] = [0.25, 0.5, 0.75, 1.0], hs: [CGFloat] = [0.8, 1.0, 0.75, 0]
        var prev = CGPoint.zero
        for (i, x) in xs.enumerated() {
            let pt = CGPoint(x: x * L, y: hs[i] * w / 2)
            p.addQuadCurve(to: pt, control: CGPoint(x: (prev.x + pt.x) / 2, y: (prev.y + pt.y) / 2 - w * 0.18))
            prev = pt
        }
        for (i, x) in xs.reversed().dropFirst().enumerated() {
            let h = Array(hs.reversed().dropFirst())[i]
            let pt = CGPoint(x: x * L, y: -h * w / 2)
            p.addQuadCurve(to: pt, control: CGPoint(x: (prev.x + pt.x) / 2, y: (prev.y + pt.y) / 2 + w * 0.18))
            prev = pt
        }
        p.addQuadCurve(to: .zero, control: CGPoint(x: prev.x / 2, y: prev.y / 2 + w * 0.18))
        p.closeSubpath()
        return p
    }
    for a in angles {
        var t = CGAffineTransform(translationX: anchor.x, y: anchor.y).rotated(by: a)
        let lp = leaf().copy(using: &t)!
        grad(ctx, lp, [C(0x3FAE55), C(0x1B6B2E), C(0x0D4019)], anchor,
             CGPoint(x: anchor.x + cos(a) * L, y: anchor.y + sin(a) * L), W: W, shadow: 0.45)
        ctx.saveGState()
        ctx.setStrokeColor(C(0x0B3315, 0.6)); ctx.setLineWidth(W * 0.006)
        ctx.move(to: anchor); ctx.addLine(to: CGPoint(x: anchor.x + cos(a) * L * 0.9, y: anchor.y + sin(a) * L * 0.9))
        ctx.strokePath(); ctx.restoreGState()
    }
    for (dx, dy) in [(-0.035, 0.01), (0.025, 0.025), (0.0, -0.03)] as [(CGFloat, CGFloat)] {
        ball(ctx, CGPoint(x: anchor.x + dx * W, y: anchor.y + dy * W), W * 0.04, 0xFF2E3A, 0x8C0012, W: W)
    }
}

// MARK: - Atkı
func scarf(_ ctx: CGContext, _ R: CGRect, main: UInt32, dark: UInt32, stripe: UInt32) {
    let W = R.width
    let y0 = R.minY + W * 0.26, y1 = R.minY + W * 0.20, h = W * 0.13
    // sarkan uç
    let tail = CGMutablePath()
    tail.move(to: CGPoint(x: R.maxX - W * 0.32, y: y1))
    tail.addLine(to: CGPoint(x: R.maxX - W * 0.20, y: y1))
    tail.addLine(to: CGPoint(x: R.maxX - W * 0.13, y: R.minY - W * 0.08))
    tail.addLine(to: CGPoint(x: R.maxX - W * 0.26, y: R.minY - W * 0.09))
    tail.closeSubpath()
    grad(ctx, tail, [C(main), C(dark)], CGPoint(x: R.maxX - W * 0.32, y: y1), CGPoint(x: R.maxX, y: R.minY), W: W, shadow: 0.45)
    ctx.saveGState()
    ctx.addPath(tail); ctx.clip()
    ctx.setFillColor(C(stripe))
    for k in 0..<3 {
        let yy = y1 - W * 0.07 - CGFloat(k) * W * 0.085
        ctx.fill(CGRect(x: R.maxX - W * 0.4, y: yy, width: W * 0.4, height: W * 0.03))
    }
    ctx.restoreGState()
    // püsküller
    ctx.saveGState()
    ctx.setStrokeColor(C(main)); ctx.setLineWidth(W * 0.012); ctx.setLineCap(.round)
    for k in 0..<5 {
        let x = R.maxX - W * 0.255 + CGFloat(k) * W * 0.03
        let yb = R.minY - W * 0.088 + CGFloat(k) * W * 0.002
        ctx.move(to: CGPoint(x: x, y: yb)); ctx.addLine(to: CGPoint(x: x + W * 0.005, y: yb - W * 0.04))
    }
    ctx.strokePath(); ctx.restoreGState()
    // ana bant
    let band = CGMutablePath()
    band.move(to: CGPoint(x: R.minX - W * 0.03, y: y0 + h / 2))
    band.addQuadCurve(to: CGPoint(x: R.maxX + W * 0.03, y: y1 + h / 2), control: CGPoint(x: R.midX, y: (y0 + y1) / 2 - h * 0.4 + h / 2))
    band.addLine(to: CGPoint(x: R.maxX + W * 0.03, y: y1 - h / 2))
    band.addQuadCurve(to: CGPoint(x: R.minX - W * 0.03, y: y0 - h / 2), control: CGPoint(x: R.midX, y: (y0 + y1) / 2 - h * 0.4 - h / 2))
    band.closeSubpath()
    grad(ctx, band, [C(main), C(dark)], CGPoint(x: 0, y: y0 + h), CGPoint(x: 0, y: y1 - h), W: W, shadow: 0.5)
    ctx.saveGState()
    ctx.addPath(band); ctx.clip()
    ctx.setFillColor(C(stripe))
    var x = R.minX
    while x < R.maxX + W * 0.05 { ctx.fill(CGRect(x: x, y: R.minY, width: W * 0.03, height: W * 0.5)); x += W * 0.1 }
    ctx.restoreGState()
    // düğüm
    let knot = CGMutablePath()
    knot.addRoundedRect(in: CGRect(x: R.maxX - W * 0.33, y: y1 - h * 0.62, width: W * 0.14, height: h * 1.24),
                        cornerWidth: W * 0.05, cornerHeight: W * 0.05)
    grad(ctx, knot, [C(main), C(dark)], CGPoint(x: 0, y: y1 + h), CGPoint(x: 0, y: y1 - h), W: W, shadow: 0.5)
}

// MARK: - Bere
func beanie(_ ctx: CGContext, _ R: CGRect, main: UInt32, dark: UInt32, stripe: UInt32) {
    let W = R.width
    let l = R.minX + W * 0.06, r = R.maxX - W * 0.06, base = R.maxY - W * 0.08
    let dome = CGMutablePath()
    dome.move(to: CGPoint(x: l, y: base))
    dome.addCurve(to: CGPoint(x: r, y: base), control1: CGPoint(x: l + W * 0.04, y: R.maxY + W * 0.17),
                  control2: CGPoint(x: r - W * 0.04, y: R.maxY + W * 0.17))
    dome.closeSubpath()
    grad(ctx, dome, [C(main), C(dark)], CGPoint(x: l, y: R.maxY + W * 0.12), CGPoint(x: r, y: base), W: W, shadow: 0.45)
    ctx.saveGState()
    ctx.addPath(dome); ctx.clip()
    ctx.setFillColor(C(stripe))
    ctx.fill(CGRect(x: l, y: R.maxY + W * 0.015, width: r - l, height: W * 0.035))
    // örgü dokusu
    ctx.setStrokeColor(C(0x000000, 0.12)); ctx.setLineWidth(W * 0.006)
    var x = l
    while x < r { ctx.move(to: CGPoint(x: x, y: base)); ctx.addLine(to: CGPoint(x: R.midX + (x - R.midX) * 0.4, y: R.maxY + W * 0.2)); x += W * 0.045 }
    ctx.strokePath()
    ctx.restoreGState()
    let pp = CGMutablePath()
    pompom(pp, CGPoint(x: R.midX, y: R.maxY + W * 0.15), W * 0.065)
    grad(ctx, pp, [C(stripe), C(stripe), C(0xC9D6E8)], CGPoint(x: 0, y: R.maxY + W * 0.22), CGPoint(x: 0, y: R.maxY + W * 0.08), W: W, shadow: 0.4)
    // kıvrık kenar (ribanalı)
    let cuff = CGMutablePath()
    cuff.addRoundedRect(in: CGRect(x: R.minX + W * 0.02, y: R.maxY - W * 0.15, width: W * 0.96, height: W * 0.11),
                        cornerWidth: W * 0.05, cornerHeight: W * 0.05)
    grad(ctx, cuff, [C(stripe), C(0xD5DEEB)], CGPoint(x: 0, y: R.maxY - W * 0.04), CGPoint(x: 0, y: R.maxY - W * 0.15), W: W, shadow: 0.45)
    ctx.saveGState()
    ctx.addPath(cuff); ctx.clip()
    ctx.setStrokeColor(C(0x000000, 0.10)); ctx.setLineWidth(W * 0.012)
    x = R.minX + W * 0.04
    while x < R.maxX { ctx.move(to: CGPoint(x: x, y: R.maxY - W * 0.16)); ctx.addLine(to: CGPoint(x: x, y: R.maxY)); x += W * 0.04 }
    ctx.strokePath()
    ctx.restoreGState()
}

// MARK: - Çam girlandı
func garland(_ ctx: CGContext, _ R: CGRect) {
    let W = R.width
    let a = CGPoint(x: R.minX - W * 0.02, y: R.maxY + W * 0.01)
    let b = CGPoint(x: R.maxX + W * 0.02, y: R.maxY + W * 0.01)
    let m = CGPoint(x: R.midX, y: R.maxY - W * 0.2)
    func q(_ t: CGFloat) -> CGPoint {
        let u = 1 - t
        return CGPoint(x: u * u * a.x + 2 * u * t * m.x + t * t * b.x, y: u * u * a.y + 2 * u * t * m.y + t * t * b.y)
    }
    // süs topları (girlandın arkasından sarkar)
    let orn: [(CGFloat, CGFloat, UInt32, UInt32)] = [(0.22, 0.10, 0xFF4040, 0x8E0010), (0.5, 0.13, 0xFFD54A, 0xA06A00), (0.78, 0.09, 0x4A9BFF, 0x0B3F8F)]
    for o in orn {
        let p = q(o.0)
        let bc = CGPoint(x: p.x, y: p.y - W * o.1)
        ctx.saveGState()
        ctx.setStrokeColor(C(0xE8C46A)); ctx.setLineWidth(W * 0.006)
        ctx.move(to: p); ctx.addLine(to: bc); ctx.strokePath(); ctx.restoreGState()
        ball(ctx, CGPoint(x: bc.x, y: bc.y - W * 0.05), W * 0.055, o.2, o.3, W: W)
        let cap = CGRect(x: bc.x - W * 0.018, y: bc.y - W * 0.008, width: W * 0.036, height: W * 0.022)
        ctx.setFillColor(C(0xC9A24A)); ctx.fill(cap)
    }
    let pine = CGMutablePath()
    var k = 0
    for i in 0...26 {
        let p = q(CGFloat(i) / 26)
        let rr = W * (0.045 + 0.012 * CGFloat((i * 5) % 3))
        pine.addEllipse(in: CGRect(x: p.x - rr, y: p.y - rr * 0.85, width: rr * 2, height: rr * 1.7))
        k += 1
    }
    grad(ctx, pine, [C(0x3E9E4C), C(0x1C6A2C), C(0x0E3F1A)], CGPoint(x: 0, y: R.maxY + W * 0.05), CGPoint(x: 0, y: R.maxY - W * 0.25), W: W, shadow: 0.5)
    // iğne dokusu
    ctx.saveGState()
    ctx.addPath(pine); ctx.clip()
    ctx.setStrokeColor(C(0x7BD88A, 0.45)); ctx.setLineWidth(W * 0.005); ctx.setLineCap(.round)
    for i in 0..<70 {
        let t = CGFloat(i) / 70
        let p = q(t)
        let ang = CGFloat((i * 47) % 360) * .pi / 180
        let off = W * 0.03 * CGFloat((i * 13) % 7) / 7
        let s = CGPoint(x: p.x + cos(ang) * off, y: p.y + sin(ang) * off)
        ctx.move(to: s); ctx.addLine(to: CGPoint(x: s.x + cos(ang + 0.6) * W * 0.03, y: s.y + sin(ang + 0.6) * W * 0.03))
    }
    ctx.strokePath()
    ctx.restoreGState()
    // biraz kar
    let sn = CGMutablePath()
    for i in stride(from: 1, to: 26, by: 3) {
        let p = q(CGFloat(i) / 26)
        sn.addEllipse(in: CGRect(x: p.x - W * 0.025, y: p.y + W * 0.015, width: W * 0.05, height: W * 0.028))
    }
    grad(ctx, sn, snowCols, CGPoint(x: 0, y: R.maxY + W * 0.05), CGPoint(x: 0, y: R.maxY - W * 0.2), W: W, shadow: 0.15)
    // ortada kırmızı fiyonk
    let bp = q(0.5)
    holly(ctx, R, at: CGPoint(x: bp.x, y: bp.y + W * 0.01), angles: [2.6, 0.55])
}

// MARK: - Silindir şapka
func topHat(_ ctx: CGContext, _ R: CGRect) {
    let W = R.width
    ctx.saveGState()
    ctx.translateBy(x: R.maxX - W * 0.30, y: R.maxY - W * 0.06)
    ctx.rotate(by: -0.22)
    ctx.scaleBy(x: 1.3, y: 1.3)
    let crown = CGMutablePath()
    crown.move(to: CGPoint(x: -W * 0.14, y: 0))
    crown.addLine(to: CGPoint(x: -W * 0.155, y: W * 0.20))
    crown.addQuadCurve(to: CGPoint(x: W * 0.155, y: W * 0.20), control: CGPoint(x: 0, y: W * 0.225))
    crown.addLine(to: CGPoint(x: W * 0.14, y: 0))
    crown.closeSubpath()
    let brim = CGMutablePath()
    brim.addEllipse(in: CGRect(x: -W * 0.25, y: -W * 0.04, width: W * 0.50, height: W * 0.085))
    grad(ctx, brim, [C(0x3A3A44), C(0x0B0B10)], CGPoint(x: 0, y: W * 0.05), CGPoint(x: 0, y: -W * 0.05), W: W, shadow: 0.5)
    grad(ctx, crown, [C(0x4A4A56), C(0x18181F), C(0x08080C)], CGPoint(x: -W * 0.15, y: 0), CGPoint(x: W * 0.15, y: 0), W: W, shadow: 0.3)
    let bandP = CGMutablePath()
    bandP.addRect(CGRect(x: -W * 0.145, y: W * 0.02, width: W * 0.29, height: W * 0.05))
    grad(ctx, bandP, [C(0xE5333A), C(0x8E0B12)], CGPoint(x: 0, y: W * 0.07), CGPoint(x: 0, y: W * 0.02), W: W, shadow: 0)
    ctx.addEllipse(in: CGRect(x: -W * 0.12, y: W * 0.19, width: W * 0.24, height: W * 0.03))
    ctx.setFillColor(C(0xFFFFFF, 0.10)); ctx.fillPath()
    ctx.restoreGState()
    // banttaki çobanpüskülü (dönüşten sonra konumu)
    let ang: CGFloat = -0.22
    let lx = W * 0.09 * 1.3, ly = W * 0.045 * 1.3
    let hp = CGPoint(x: R.maxX - W * 0.30 + lx * cos(ang) - ly * sin(ang), y: R.maxY - W * 0.06 + lx * sin(ang) + ly * cos(ang))
    let small = CGRect(x: R.minX, y: R.minY, width: W * 0.7, height: W * 0.7)
    holly(ctx, small, at: hp, angles: [2.5, 0.3])
}

// MARK: - Ana akış
let args = CommandLine.arguments
guard args.count >= 3 else { print("kullanım: noel_ikon <çıktı> <app>::<stil> ..."); exit(1) }
let outDir = args[1]
try? FileManager.default.createDirectory(atPath: outDir, withIntermediateDirectories: true)

for (idx, spec) in args.dropFirst(2).enumerated() {
    let parts = spec.components(separatedBy: "::")
    let app = parts[0], style = parts.count > 1 ? parts[1] : "santa"
    let src = renderIcon(app)
    let R0 = alphaBBox(src)
    let out = newRep()
    NSGraphicsContext.saveGraphicsState()
    let gctx = NSGraphicsContext(bitmapImageRep: out)!
    NSGraphicsContext.current = gctx
    let ctx = gctx.cgContext
    ctx.clear(CGRect(x: 0, y: 0, width: S, height: S))
    let k: CGFloat = 0.90
    let dst = CGRect(x: (S - S * k) / 2, y: R0.minY * (1 - k), width: S * k, height: S * k)
    ctx.draw(src.cgImage!, in: dst)
    let R = CGRect(x: dst.minX + R0.minX * k, y: dst.minY + R0.minY * k, width: R0.width * k, height: R0.height * k)
    let seed = idx + 1
    switch style {
    case "santa":
        snowCap(ctx, R, seed: seed, puffFrom: 0.58)
        flakes(ctx, R)
        hat(ctx, R, cone: [C(0xFF5C57), C(0xDB1A24), C(0x8C0814)], band: snowCols, bell: false, mirror: false)
    case "elf":
        snowCap(ctx, R, seed: seed, puffFrom: 0.1, puffTo: 0.42, drips: [(0.12, 0.08), (0.26, 0.05)])
        flakes(ctx, R)
        hat(ctx, R, cone: [C(0x5BD66A), C(0x1E9A3A), C(0x0C5A1E)], band: [C(0xFF6B6B), C(0xC8141E)], bell: true, mirror: true)
    case "geyik":
        snowCap(ctx, R, seed: seed, puffFrom: 0.42, puffTo: 0.58, drips: [(0.5, 0.07)])
        flakes(ctx, R)
        reindeer(ctx, R)
    case "hediye":
        gift(ctx, R, light: seed % 2 == 0 ? 0xFFD95A : 0xFF4A4A, dark: seed % 2 == 0 ? 0xB07800 : 0x9A0A14)
    case "hediye2":
        gift(ctx, R, light: 0xFFD95A, dark: 0xB07800)
    case "isik":
        snowCap(ctx, R, seed: seed, drips: [])
        lights(ctx, R, seed: seed)
    case "cobanpuskulu":
        snowCap(ctx, R, seed: seed, puffFrom: 0.1, puffTo: 0.6, drips: [(0.2, 0.08), (0.42, 0.06)])
        flakes(ctx, R)
        holly(ctx, R, at: CGPoint(x: R.maxX - R.width * 0.17, y: R.maxY - R.width * 0.13), angles: [2.7, 3.9, 1.75])
    case "atki":
        snowCap(ctx, R, seed: seed)
        scarf(ctx, R, main: 0xE3262F, dark: 0x8E0A12, stripe: 0xF4F4F4)
    case "atki2":
        snowCap(ctx, R, seed: seed)
        scarf(ctx, R, main: 0x1E8E3E, dark: 0x0C4D1E, stripe: 0xF2D16B)
    case "bere":
        beanie(ctx, R, main: 0x2E6BE6, dark: 0x12357F, stripe: 0xFFFFFF)
        flakes(ctx, R)
    case "bere2":
        beanie(ctx, R, main: 0xE03A3E, dark: 0x8A0E14, stripe: 0xFFFFFF)
        flakes(ctx, R)
    case "girland":
        garland(ctx, R)
    case "silindir":
        snowCap(ctx, R, seed: seed, puffFrom: 0.1, puffTo: 0.5, drips: [(0.15, 0.07), (0.33, 0.1)])
        flakes(ctx, R)
        topHat(ctx, R)
    default:
        print("bilinmeyen stil: \(style)")
    }
    NSGraphicsContext.restoreGraphicsState()
    let name = (app as NSString).lastPathComponent.replacingOccurrences(of: ".app", with: "")
    let path = (outDir as NSString).appendingPathComponent(name + ".png")
    try! out.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: path))
    print("✓ \(name) [\(style)]")
}
