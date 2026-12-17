import SwiftUI
import SceneKit
import simd

// MARK: - 見た目の元データ（装備から作る）

struct HeroLook: Equatable {
    struct Piece: Equatable {
        var tier: Int
        var rarity: Int
        var element: Element
        var unique: String?
    }
    var weapon: Piece?
    var head: Piece?
    var armor: Piece?
    var arms: Piece?
    var legs: Piece?
    var feet: Piece?
    var charm: Piece?
    var setTier: Int?        // 4部位以上そろったシリーズのティア
    var setFull = false      // 6部位以上そろっている

    static let none = HeroLook()
}

extension Progress {
    /// 現在の装備から主人公の見た目を作る
    func look() -> HeroLook {
        func pc(_ s: Slot) -> HeroLook.Piece? {
            guard let g = equipped(s) else { return nil }
            return HeroLook.Piece(tier: min(max(g.tier, 0), 6), rarity: g.rarity, element: g.element, unique: g.uid)
        }
        var l = HeroLook()
        l.weapon = pc(.weapon); l.head = pc(.head); l.armor = pc(.armor)
        l.arms = pc(.arms); l.legs = pc(.legs); l.feet = pc(.feet); l.charm = pc(.charm)
        let sc = setCounts
        l.setTier = sc.filter { $0.value >= 4 }.map { $0.key }.max()
        l.setFull = sc.contains { $0.value >= 6 }
        return l
    }
}

// MARK: - ティアごとの配色（アイコンと同じ系統）

struct TierPal {
    let main: UIColor
    let trim: UIColor
    let glow: UIColor
    let blade: UIColor
    let dark: UIColor

    static func c(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat) -> UIColor { UIColor(red: r, green: g, blue: b, alpha: 1) }
    static let all: [TierPal] = [
        TierPal(main: c(0.58, 0.60, 0.66), trim: c(0.80, 0.64, 0.30), glow: c(1.0, 0.72, 0.30), blade: c(0.80, 0.82, 0.87), dark: c(0.25, 0.26, 0.30)),
        TierPal(main: c(0.50, 0.78, 0.95), trim: c(0.86, 0.96, 1.0), glow: c(0.40, 0.90, 1.0), blade: c(0.72, 0.92, 1.0), dark: c(0.18, 0.30, 0.45)),
        TierPal(main: c(0.34, 0.17, 0.14), trim: c(0.95, 0.50, 0.15), glow: c(1.0, 0.45, 0.10), blade: c(0.42, 0.22, 0.18), dark: c(0.15, 0.07, 0.06)),
        TierPal(main: c(0.24, 0.38, 0.20), trim: c(0.70, 0.95, 0.30), glow: c(0.55, 1.0, 0.25), blade: c(0.52, 0.64, 0.44), dark: c(0.10, 0.18, 0.10)),
        TierPal(main: c(0.32, 0.32, 0.56), trim: c(1.0, 0.88, 0.30), glow: c(1.0, 0.95, 0.40), blade: c(0.82, 0.86, 1.0), dark: c(0.14, 0.14, 0.28)),
        TierPal(main: c(0.22, 0.24, 0.28), trim: c(0.88, 0.86, 0.78), glow: c(0.40, 0.98, 0.85), blade: c(0.56, 0.58, 0.62), dark: c(0.10, 0.10, 0.13)),
        TierPal(main: c(0.15, 0.08, 0.26), trim: c(0.70, 0.35, 1.0), glow: c(0.75, 0.40, 1.0), blade: c(0.14, 0.08, 0.22), dark: c(0.06, 0.03, 0.10))
    ]
    static func of(_ t: Int) -> TierPal { all[min(max(t, 0), 6)] }
}

// MARK: - 形状ヘルパー

private func hbCap(_ r: CGFloat, _ h: CGFloat) -> SCNCapsule {
    let c = SCNCapsule(capRadius: r, height: max(h, r * 2 + 0.01))
    c.radialSegmentCount = 10
    c.capSegmentCount = 4
    return c
}
private func hbBall(_ r: CGFloat, _ seg: Int = 14) -> SCNSphere {
    let s = SCNSphere(radius: r)
    s.segmentCount = seg
    return s
}
private func hbBox(_ w: CGFloat, _ h: CGFloat, _ l: CGFloat, _ ch: CGFloat = 0.012) -> SCNBox {
    SCNBox(width: w, height: h, length: l, chamferRadius: ch)
}
private func hbMetal(_ g: SCNGeometry, _ c: UIColor, _ x: Float, _ y: Float, _ z: Float) -> SCNNode {
    let n = part(g, c, x, y, z)
    g.firstMaterial?.specular.contents = UIColor(white: 0.85, alpha: 1)
    g.firstMaterial?.shininess = 0.5
    return n
}
private func hbEul(_ n: SCNNode, _ x: Float, _ y: Float, _ z: Float) -> SCNNode {
    n.simdEulerAngles = SIMD3<Float>(x, y, z)
    return n
}
private func hbScale(_ n: SCNNode, _ x: Float, _ y: Float, _ z: Float) -> SCNNode {
    n.simdScale = SIMD3<Float>(x, y, z)
    return n
}
private func hbV(_ x: Float, _ y: Float, _ z: Float) -> SIMD3<Float> { SIMD3<Float>(x, y, z) }

/// a→b を結ぶ向きの空ノードと長さ
private func hbSeg(_ a: SIMD3<Float>, _ b: SIMD3<Float>) -> (SCNNode, Float) {
    let d = b - a
    let l = max(0.001, simd_length(d))
    let n = SCNNode()
    n.simdPosition = (a + b) / 2
    n.simdOrientation = simd_quatf(from: SIMD3<Float>(0, 1, 0), to: d / l)
    return (n, l)
}
private func hbLimb(_ a: SIMD3<Float>, _ b: SIMD3<Float>, _ r: CGFloat, _ c: UIColor, metal: Bool = false) -> SCNNode {
    let (n, l) = hbSeg(a, b)
    let g = hbCap(r, CGFloat(l) + r)
    n.addChildNode(metal ? hbMetal(g, c, 0, 0, 0) : part(g, c, 0, 0, 0))
    return n
}
private func hbLerp(_ a: SIMD3<Float>, _ b: SIMD3<Float>, _ t: Float) -> SIMD3<Float> { a + (b - a) * t }

private func hbPoly(_ pts: [(CGFloat, CGFloat)], depth: CGFloat) -> SCNShape {
    let p = UIBezierPath()
    for (i, q) in pts.enumerated() {
        if i == 0 { p.move(to: CGPoint(x: q.0, y: q.1)) } else { p.addLine(to: CGPoint(x: q.0, y: q.1)) }
    }
    p.close()
    let s = SCNShape(path: p, extrusionDepth: depth)
    s.chamferRadius = 0
    return s
}
private func hbSym(_ half: [(CGFloat, CGFloat)]) -> [(CGFloat, CGFloat)] {
    var out = half
    for q in half.dropLast().reversed() { out.append((-q.0, q.1)) }
    return out
}
private func hbCenterZ(_ n: SCNNode) {
    if let g = n.geometry {
        let bb = g.boundingBox
        n.pivot = SCNMatrix4MakeTranslation(0, 0, (bb.min.z + bb.max.z) / 2)
    }
}

private func hbBladePts(_ t: Int) -> [(CGFloat, CGFloat)] {
    switch t {
    case 0: return hbSym([(0.065, 0), (0.07, 0.45), (0.055, 0.55), (0.075, 0.62), (0.04, 0.88), (0, 0.95)])
    case 1: return hbSym([(0.06, 0), (0.10, 0.30), (0.07, 0.52), (0.11, 0.80), (0.045, 1.18), (0, 1.32)])
    case 2: return hbSym([(0.10, 0), (0.17, 0.55), (0.16, 1.0), (0.09, 1.38), (0, 1.48)])
    case 3: return [(0.05, 0), (0.085, 0.22), (0.045, 0.42), (0.095, 0.66), (0.05, 0.9), (0.10, 1.15), (0.0, 1.42),
                    (-0.07, 1.1), (-0.03, 0.9), (-0.085, 0.62), (-0.04, 0.4), (-0.08, 0.2), (-0.05, 0)]
    case 4: return hbSym([(0.075, 0), (0.11, 0.38), (0.05, 0.48), (0.125, 0.82), (0.05, 0.92), (0.10, 1.22), (0, 1.52)])
    case 5: return [(-0.04, 0), (0.04, 0), (0.05, 0.78), (0.20, 0.96), (0.42, 0.95), (0.62, 0.70), (0.36, 0.84), (0.18, 0.80), (-0.04, 0.90)]
    default: return hbSym([(0.055, 0), (0.08, 0.5), (0.15, 0.72), (0.075, 0.82), (0.06, 1.3), (0, 1.68)])
    }
}
private let hbBladeLen: [Float] = [0.95, 1.32, 1.48, 1.42, 1.52, 0.96, 1.68]

/// 属性ごとの粒子（火＝炎、氷＝きらめき、雷＝火花）
private func hbElemFX(_ el: Element, _ c: UIColor) -> SCNParticleSystem {
    let ps = flameSystem(c)
    switch el {
    case .fire:
        ps.birthRate = 30
    case .ice:
        ps.birthRate = 16
        ps.particleVelocity = 0.5
        ps.acceleration = SCNVector3(0, -0.5, 0)
        ps.particleSize = 0.09
    case .bolt:
        ps.birthRate = 26
        ps.particleLifeSpan = 0.25
        ps.particleVelocity = 2.4
        ps.spreadingAngle = 180
        ps.particleSize = 0.07
        ps.acceleration = SCNVector3(0, 0, 0)
    case .plain:
        ps.birthRate = 8
        ps.particleVelocity = 0.4
        ps.particleSize = 0.06
    }
    return ps
}

// MARK: - 主人公モデル本体

func hero(_ job: Job, look: HeroLook = .none) -> SCNNode {
    let n = SCNNode(), body = SCNNode(), wpn = SCNNode()
    body.name = "body"; wpn.name = "wpn"
    n.addChildNode(body)
    let b = HeroBuilder(job: job, look: look, root: n, body: body, wpn: wpn)
    b.build()
    (body.childNode(withName: "armR", recursively: false) ?? body).addChildNode(wpn)
    return n
}

private struct HeroBuilder {
    let job: Job
    let look: HeroLook
    let root: SCNNode
    let body: SCNNode
    let wpn: SCNNode

    let skin = TierPal.c(0.96, 0.78, 0.64)
    let leather = TierPal.c(0.32, 0.20, 0.11)

    var cloth: UIColor {
        switch job {
        case .sword: return TierPal.c(0.62, 0.15, 0.15)
        case .bow: return TierPal.c(0.20, 0.45, 0.28)
        case .mage: return TierPal.c(0.38, 0.20, 0.64)
        case .priest: return TierPal.c(0.94, 0.94, 0.90)
        }
    }
    var clothDark: UIColor {
        switch job {
        case .sword: return TierPal.c(0.36, 0.08, 0.09)
        case .bow: return TierPal.c(0.12, 0.28, 0.17)
        case .mage: return TierPal.c(0.22, 0.10, 0.42)
        case .priest: return TierPal.c(0.80, 0.74, 0.50)
        }
    }
    var trousers: UIColor {
        switch job {
        case .sword: return TierPal.c(0.16, 0.16, 0.20)
        case .bow: return TierPal.c(0.34, 0.25, 0.15)
        case .mage: return TierPal.c(0.18, 0.10, 0.30)
        case .priest: return TierPal.c(0.86, 0.84, 0.76)
        }
    }
    var hair: UIColor {
        switch job {
        case .sword: return TierPal.c(0.20, 0.11, 0.09)
        case .bow: return TierPal.c(0.88, 0.68, 0.26)
        case .mage: return TierPal.c(0.62, 0.52, 0.95)
        case .priest: return TierPal.c(0.95, 0.93, 0.85)
        }
    }
    var eyeC: UIColor {
        switch job {
        case .sword: return TierPal.c(0.80, 0.25, 0.20)
        case .bow: return TierPal.c(0.25, 0.80, 0.40)
        case .mage: return TierPal.c(0.30, 0.90, 1.0)
        case .priest: return TierPal.c(1.0, 0.85, 0.30)
        }
    }

    func build() {
        legsAndFeet()
        torso()
        arms()
        head()
        cape()
        charm()
        switch job {
        case .sword: sword()
        case .bow: bow()
        case .mage: staff()
        case .priest: mace()
        }
        aura()
    }

    // MARK: 脚・足

    func legsAndFeet() {
        let lp = look.legs, fp = look.feet
        for s: Float in [-1, 1] {
            let hip = hbV(s * 0.15, 0.80, 0), ankle = hbV(s * 0.15, 0.16, 0.02)
            // 歩行モーション用：股関節を支点に回る脚ノード（子は従来どおり体の座標で配置）
            let leg = SCNNode()
            leg.name = s < 0 ? "legL" : "legR"
            leg.simdPosition = hip
            leg.pivot = SCNMatrix4MakeTranslation(hip.x, hip.y, hip.z)
            body.addChildNode(leg)
            leg.addChildNode(hbLimb(hip, ankle, 0.105, trousers))
            if let p = lp {
                let pal = TierPal.of(p.tier)
                let kneeP = hbV(s * 0.15, 0.50, 0.04)
                leg.addChildNode(hbLimb(hbV(s * 0.15, 0.80, 0), kneeP, 0.13, pal.main, metal: true))
                leg.addChildNode(hbMetal(hbBall(0.10, 10), pal.trim, s * 0.15, 0.50, 0.11))
                leg.addChildNode(hbLimb(hbV(s * 0.15, 0.44, 0.04), hbV(s * 0.15, 0.20, 0.02), 0.115, pal.main, metal: true))
                leg.addChildNode(hbMetal(hbBox(0.26, 0.05, 0.24), pal.trim, s * 0.15, 0.78, 0.0))
                switch p.tier {
                case 1:
                    leg.addChildNode(glow(cone(0, 0.045, 0.2), pal.glow, s * 0.27, 0.5, 0.02))
                case 2:
                    leg.addChildNode(glow(hbBox(0.02, 0.3, 0.02, 0.005), pal.glow, s * 0.15, 0.62, 0.135))
                case 3:
                    leg.addChildNode(hbEul(part(cone(0, 0.04, 0.2), pal.trim, s * 0.27, 0.55, 0.02), 0, 0, -s * 1.2))
                case 4:
                    leg.addChildNode(hbEul(hbMetal(hbBox(0.02, 0.28, 0.12), pal.trim, s * 0.28, 0.45, -0.02), 0, 0, s * 0.35))
                case 5:
                    leg.addChildNode(hbEul(part(cone(0, 0.05, 0.18), pal.trim, s * 0.15, 0.5, 0.2), Float.pi / 2, 0, 0))
                case 6:
                    leg.addChildNode(glow(hbBall(0.045, 8), pal.glow, s * 0.15, 0.5, 0.2))
                default:
                    break
                }
                if p.rarity >= 3 { leg.addChildNode(glow(hbBox(0.02, 0.18, 0.02, 0.005), pal.glow, s * 0.15, 0.30, 0.125)) }
            }
            // 足
            if let p = fp {
                let pal = TierPal.of(p.tier)
                leg.addChildNode(hbLimb(hbV(s * 0.15, 0.34, 0.02), hbV(s * 0.15, 0.12, 0.02), 0.125, pal.main, metal: true))
                leg.addChildNode(hbMetal(hbBox(0.25, 0.17, 0.42, 0.04), pal.main, s * 0.15, 0.085, 0.07))
                leg.addChildNode(hbMetal(hbBall(0.10, 10), pal.trim, s * 0.15, 0.10, 0.27))
                leg.addChildNode(hbMetal(hbBox(0.26, 0.04, 0.26), pal.trim, s * 0.15, 0.36, 0.02))
                switch p.tier {
                case 1:
                    leg.addChildNode(hbEul(glow(cone(0, 0.045, 0.22), pal.glow, s * 0.15, 0.2, -0.16), -2.0, 0, 0))
                case 2:
                    leg.addChildNode(glow(hbBox(0.2, 0.018, 0.34, 0.004), pal.glow, s * 0.15, 0.012, 0.07))
                case 3:
                    for k: Float in [-1, 0, 1] {
                        leg.addChildNode(hbEul(part(cone(0, 0.025, 0.14), pal.trim, s * 0.15 + k * 0.06, 0.07, 0.34), Float.pi / 2, 0, 0))
                    }
                case 4:
                    leg.addChildNode(hbEul(hbMetal(hbBox(0.02, 0.16, 0.1), pal.trim, s * 0.29, 0.30, -0.02), 0, 0, s * 0.5))
                case 5:
                    leg.addChildNode(hbEul(part(cone(0, 0.045, 0.2), pal.trim, s * 0.15, 0.14, -0.2), -2.0, 0, 0))
                case 6:
                    leg.addChildNode(glow(cone(0, 0.04, 0.2), pal.glow, s * 0.28, 0.26, 0.0))
                default:
                    break
                }
            } else {
                leg.addChildNode(hbMetal(hbBox(0.22, 0.16, 0.38, 0.045), leather, s * 0.15, 0.08, 0.07))
                leg.addChildNode(part(hbBox(0.25, 0.07, 0.25, 0.02), TierPal.c(0.22, 0.14, 0.08), s * 0.15, 0.2, 0.02))
            }
        }
    }

    // MARK: 胴体

    func torso() {
        let a = look.armor
        // 腰まわり・胴の布
        body.addChildNode(hbScale(part(hbBall(0.27), trousers, 0, 0.80, 0), 1.0, 0.62, 0.8))
        let t = hbLimb(hbV(0, 0.84, 0), hbV(0, 1.28, 0), 0.24, cloth)
        t.simdScale = SIMD3<Float>(1.0, 1.0, 0.78)
        body.addChildNode(t)
        // ベルト
        let belt = part(cyl(0.265, 0.09), leather, 0, 0.84, 0)
        belt.simdScale = SIMD3<Float>(1, 1, 0.8)
        body.addChildNode(belt)
        body.addChildNode(hbMetal(hbBox(0.1, 0.09, 0.04, 0.01), goldUI, 0, 0.84, 0.215))
        // 首
        body.addChildNode(part(cyl(0.08, 0.14), skin, 0, 1.43, 0))

        if let p = a {
            let pal = TierPal.of(p.tier)
            // 胸当て
            let plate = hbLimb(hbV(0, 0.92, 0), hbV(0, 1.30, 0), 0.275, pal.main, metal: true)
            plate.simdScale = SIMD3<Float>(1.0, 1.0, 0.8)
            body.addChildNode(plate)
            // 腰草摺（スカート）
            let skirt = part(cone(0.27, 0.38, 0.26), pal.main, 0, 0.68, 0)
            skirt.simdScale = SIMD3<Float>(1, 1, 0.8)
            body.addChildNode(skirt)
            body.addChildNode(hbMetal(hbBox(0.30, 0.05, 0.05, 0.01), pal.trim, 0, 0.86, 0.22))
            // 襟
            let ring = hbMetal(SCNTorus(ringRadius: 0.17, pipeRadius: 0.045), pal.trim, 0, 1.40, 0)
            body.addChildNode(ring)
            // 胸の紋章
            let emblem = glow(hbBall(0.06, 8), pal.glow, 0, 1.18, 0.225)
            emblem.simdScale = SIMD3<Float>(1, 1.4, 0.5)
            body.addChildNode(emblem)
            // 肩当て
            for s: Float in [-1, 1] {
                body.addChildNode(hbScale(hbMetal(hbBall(0.2, 12), pal.main, s * 0.46, 1.38, 0), 1.0, 0.66, 1.0))
                body.addChildNode(hbMetal(SCNTorus(ringRadius: 0.17, pipeRadius: 0.025), pal.trim, s * 0.46, 1.34, 0))
                switch p.tier {
                case 1:
                    body.addChildNode(hbEul(glow(cone(0, 0.06, 0.34), pal.glow, s * 0.5, 1.6, 0), 0, 0, -s * 0.3))
                case 2:
                    body.addChildNode(glow(hbBox(0.02, 0.36, 0.02, 0.005), pal.glow, s * 0.12, 1.1, 0.235))
                case 3:
                    body.addChildNode(hbEul(part(cone(0, 0.05, 0.26), pal.trim, s * 0.5, 1.55, 0), 0, 0, -s * 0.4))
                    body.addChildNode(hbEul(part(cone(0, 0.04, 0.2), pal.trim, s * 0.55, 1.5, -0.1), -0.6, 0, -s * 0.8))
                case 4:
                    body.addChildNode(hbEul(hbMetal(hbBox(0.04, 0.3, 0.16), pal.trim, s * 0.62, 1.48, -0.05), 0, 0, -s * 0.5))
                case 5:
                    body.addChildNode(hbEul(part(cone(0, 0.05, 0.3), pal.trim, s * 0.52, 1.58, 0), 0, 0, -s * 0.2))
                    body.addChildNode(hbMetal(hbBox(0.34, 0.03, 0.08, 0.005), pal.trim, 0, 1.08, 0.23))
                    body.addChildNode(hbMetal(hbBox(0.30, 0.03, 0.08, 0.005), pal.trim, 0, 0.98, 0.22))
                case 6:
                    body.addChildNode(hbEul(glow(cone(0, 0.06, 0.4), pal.glow, s * 0.5, 1.64, -0.05), 0, 0, -s * 0.35))
                default:
                    break
                }
            }
            if p.tier == 4 { body.addChildNode(glow(hbBox(0.07, 0.3, 0.02, 0.004), pal.glow, 0.0, 1.1, 0.235)) }
            if p.tier == 6 {
                for i in 0..<4 {
                    let ang = Float(i) / 4 * 2 * Float.pi + 0.4
                    body.addChildNode(glow(cone(0, 0.05, 0.3), pal.glow, sin(ang) * 0.4, 0.62, cos(ang) * 0.4))
                }
            }
            if p.rarity >= 3 { body.addChildNode(glow(hbBox(0.34, 0.015, 0.02, 0.003), pal.glow, 0, 1.28, 0.24)) }
        } else {
            // 防具なし：職業ごとの普段着
            for s: Float in [-1, 1] {
                body.addChildNode(hbScale(part(hbBall(0.15, 10), cloth, s * 0.43, 1.36, 0), 1.0, 0.7, 1.0))
            }
            body.addChildNode(hbMetal(hbBox(0.5, 0.05, 0.40, 0.01), goldUI, 0, 1.30, 0.0))
            switch job {
            case .sword, .bow:
                body.addChildNode(part(SCNTorus(ringRadius: 0.19, pipeRadius: 0.06), clothDark, 0, 1.40, 0))
                body.addChildNode(hbEul(part(hbBox(0.14, 0.5, 0.04), clothDark, -0.1, 1.15, -0.2), 0.25, 0, 0))
            case .mage:
                let skirt = part(cone(0.28, 0.46, 0.5), cloth, 0, 0.62, 0)
                skirt.simdScale = SIMD3<Float>(1, 1, 0.9)
                body.addChildNode(skirt)
            case .priest:
                body.addChildNode(part(hbBox(0.26, 0.7, 0.04), clothDark, 0, 0.9, 0.2))
                let skirt = part(cone(0.27, 0.42, 0.55), cloth, 0, 0.6, 0)
                body.addChildNode(skirt)
            }
        }
    }

    // MARK: 腕

    func arms() {
        let p = look.arms
        for s: Float in [-1, 1] {
            let sh = hbV(s * 0.44, 1.34, 0)
            let arm = SCNNode()
            arm.name = s < 0 ? "armL" : "armR"
            arm.simdPosition = sh
            arm.pivot = SCNMatrix4MakeTranslation(sh.x, sh.y, sh.z)
            body.addChildNode(arm)
            let elbow = s > 0 ? hbV(0.46, 0.97, 0.10) : hbV(-0.46, 0.97, -0.03)
            let hand = s > 0 ? hbV(0.46, 0.72, 0.42) : hbV(-0.46, 0.62, 0.17)
            arm.addChildNode(hbLimb(sh, elbow, 0.085, look.armor == nil ? cloth : TierPal.of(look.armor?.tier ?? 0).dark))
            if let ap = p {
                let pal = TierPal.of(ap.tier)
                let a = hbLerp(elbow, hand, 0.05), b = hbLerp(elbow, hand, 0.9)
                let (fa, l) = hbSeg(a, b)
                fa.addChildNode(hbMetal(hbCap(0.105, CGFloat(l) + 0.1), pal.main, 0, 0, 0))
                fa.addChildNode(hbMetal(SCNTorus(ringRadius: 0.105, pipeRadius: 0.025), pal.trim, 0, l * 0.38, 0))
                switch ap.tier {
                case 1:
                    fa.addChildNode(hbEul(glow(cone(0, 0.045, 0.22), pal.glow, s * 0.12, 0, 0), 0, 0, -s * 1.3))
                case 2:
                    fa.addChildNode(glow(hbBox(0.02, CGFloat(l * 0.7), 0.02, 0.004), pal.glow, 0, 0, 0.105))
                case 3:
                    fa.addChildNode(hbEul(part(cone(0, 0.035, 0.18), pal.trim, s * 0.12, 0.06, 0), 0, 0, -s * 1.2))
                    fa.addChildNode(glow(hbBall(0.03, 6), pal.glow, 0, -0.1, 0.1))
                case 4:
                    fa.addChildNode(hbEul(hbMetal(hbBox(0.02, 0.24, 0.12), pal.trim, s * 0.14, 0.05, -0.04), 0, 0, s * 0.35))
                case 5:
                    for k: Float in [-1, 0, 1] {
                        fa.addChildNode(part(cone(0, 0.02, 0.14), pal.trim, k * 0.04, -l * 0.5 - 0.06, 0.06))
                    }
                case 6:
                    fa.addChildNode(hbEul(glow(cone(0, 0.04, 0.26), pal.glow, s * 0.13, 0.02, 0), 0, 0, -s * 1.1))
                default:
                    break
                }
                arm.addChildNode(fa)
                arm.addChildNode(hbMetal(hbBall(0.095, 10), pal.main, hand.x, hand.y, hand.z))
                if ap.rarity >= 3 { arm.addChildNode(glow(hbBall(0.03, 6), pal.glow, hand.x, hand.y + 0.06, hand.z + 0.06)) }
            } else {
                arm.addChildNode(hbLimb(hbLerp(elbow, hand, 0.0), hbLerp(elbow, hand, 0.9), 0.07, skin))
                arm.addChildNode(part(hbBall(0.075, 10), skin, hand.x, hand.y, hand.z))
                // 手首の布
                arm.addChildNode(hbLimb(hbLerp(elbow, hand, 0.55), hbLerp(elbow, hand, 0.85), 0.085, leather))
            }
        }
        // 剣士は左手に盾
        if job == .sword {
            let armLNode = body.childNode(withName: "armL", recursively: false) ?? body
            let pal = TierPal.of(look.armor?.tier ?? look.arms?.tier ?? 0)
            let shield = hbEul(hbMetal(cyl(0.3, 0.06), pal.main, -0.62, 0.9, 0.18), 0, 0, Float.pi / 2)
            armLNode.addChildNode(shield)
            armLNode.addChildNode(hbEul(hbMetal(SCNTorus(ringRadius: 0.29, pipeRadius: 0.03), pal.trim, -0.62, 0.9, 0.18), 0, 0, Float.pi / 2))
            armLNode.addChildNode(glow(hbBall(0.06, 8), look.armor == nil ? eyeC : pal.glow, -0.66, 0.9, 0.18))
        }
    }

    // MARK: 頭

    func head() {
        let hy: Float = 1.68
        body.addChildNode(part(hbBall(0.28, 16), skin, 0, hy, 0))
        // 耳
        for s: Float in [-1, 1] { body.addChildNode(hbScale(part(hbBall(0.05, 8), skin, s * 0.275, hy - 0.02, 0), 0.6, 1.0, 1.0)) }
        // 目
        for s: Float in [-1, 1] {
            let eye = hbScale(part(hbBall(0.05, 10), UIColor.black, s * 0.1, hy - 0.02, 0.245), 0.75, 1.15, 0.5)
            body.addChildNode(eye)
            body.addChildNode(glow(hbBall(0.028, 8), eyeC, s * 0.1, hy - 0.03, 0.262))
            body.addChildNode(glow(hbBall(0.012, 6), UIColor.white, s * 0.1 + 0.015, hy + 0.0, 0.272))
            let brow = hbEul(part(hbBox(0.1, 0.022, 0.03, 0.004), hair.blended(-0.1), s * 0.1, hy + 0.07, 0.25), 0, 0, -s * (job == .sword ? 0.28 : 0.08))
            body.addChildNode(brow)
        }
        body.addChildNode(part(hbBox(0.06, 0.012, 0.02, 0.003), TierPal.c(0.7, 0.35, 0.3), 0, hy - 0.13, 0.268))

        let h = look.head
        // 髪（兜があると後ろ髪だけ見える）
        hairStyle(hy, covered: h != nil)
        if let p = h { helm(p, hy) } else { hat(hy) }
    }

    func hairStyle(_ hy: Float, covered: Bool) {
        let hc = hair
        if !covered {
            body.addChildNode(hbScale(part(hbBall(0.30, 14), hc, 0, hy + 0.045, -0.025), 1.0, 0.9, 1.0))
        } else {
            body.addChildNode(hbScale(part(hbBall(0.29, 12), hc, 0, hy - 0.02, -0.07), 1.0, 0.9, 0.85))
        }
        switch job {
        case .sword:
            if !covered {
                for i in 0..<6 {
                    let ang = Float(i) / 6 * 2 * Float.pi
                    let sx = sin(ang) * 0.17, sz = cos(ang) * 0.17
                    body.addChildNode(hbEul(part(cone(0, 0.07, 0.22), hc, sx, hy + 0.27, sz), cos(ang) * 0.6, 0, -sin(ang) * 0.6))
                }
                body.addChildNode(hbEul(part(cone(0, 0.07, 0.2), hc, -0.1, hy + 0.14, 0.25), 1.9, 0, 0.2))
                body.addChildNode(hbEul(part(cone(0, 0.07, 0.2), hc, 0.08, hy + 0.15, 0.26), 1.9, 0, -0.2))
            }
        case .bow:
            body.addChildNode(hbEul(part(hbCap(0.06, 0.55), hc, 0, hy - 0.12, -0.36), -0.55, 0, 0))
            body.addChildNode(part(SCNTorus(ringRadius: 0.285, pipeRadius: 0.022), cloth, 0, hy + 0.06, 0))
        case .mage:
            body.addChildNode(part(hbCap(0.2, 0.8), hc, 0, hy - 0.38, -0.2))
            for s: Float in [-1, 1] { body.addChildNode(part(hbCap(0.05, 0.4), hc, s * 0.25, hy - 0.2, 0.1)) }
        case .priest:
            body.addChildNode(part(hbCap(0.19, 0.7), hc, 0, hy - 0.32, -0.2))
        }
    }

    /// 兜なしのときの職業ごとの帽子・飾り
    func hat(_ hy: Float) {
        switch job {
        case .mage:
            body.addChildNode(part(cyl(0.40, 0.04), clothDark, 0, hy + 0.14, 0))
            let tip = hbEul(part(cone(0, 0.27, 0.7), clothDark, 0, hy + 0.5, -0.06), -0.25, 0, 0)
            body.addChildNode(tip)
            body.addChildNode(glow(hbBall(0.04, 8), eyeC, 0, hy + 0.2, 0.27))
        case .priest:
            body.addChildNode(glow(SCNTorus(ringRadius: 0.3, pipeRadius: 0.03), UIColor.systemYellow, 0, hy + 0.58, 0))
            body.addChildNode(hbMetal(SCNTorus(ringRadius: 0.28, pipeRadius: 0.02), goldUI, 0, hy + 0.1, 0))
        case .sword:
            body.addChildNode(part(SCNTorus(ringRadius: 0.285, pipeRadius: 0.025), cloth, 0, hy + 0.1, 0))
        case .bow:
            break
        }
    }

    func helm(_ p: HeroLook.Piece, _ hy: Float) {
        let pal = TierPal.of(p.tier)
        let g = SCNNode()
        g.simdPosition = hbV(0, hy, 0)
        body.addChildNode(g)
        // 兜の本体（顔は見えるよう後ろ上にずらす）
        g.addChildNode(hbScale(hbMetal(hbBall(0.315, 14), pal.main, 0, 0.11, -0.06), 1.0, 0.62, 1.0))
        g.addChildNode(hbMetal(SCNTorus(ringRadius: 0.27, pipeRadius: 0.025), pal.trim, 0, 0.1, -0.02))
        switch p.tier {
        case 0:
            g.addChildNode(hbMetal(hbBox(0.045, 0.2, 0.04, 0.008), pal.main, 0, -0.01, 0.285))
            g.addChildNode(hbEul(part(hbBox(0.07, 0.22, 0.34, 0.02), TierPal.c(0.75, 0.15, 0.12), 0, 0.3, -0.04), 0.2, 0, 0))
        case 1:
            for i in 0..<5 {
                let a = Float(i) / 4 * Float.pi - Float.pi / 2
                g.addChildNode(hbEul(glow(cone(0, 0.06, 0.32 + 0.06 * (i == 2 ? 1 : 0)), pal.glow, sin(a) * 0.22, 0.3, 0), 0, 0, -sin(a) * 0.5))
            }
        case 2:
            for s: Float in [-1, 1] {
                g.addChildNode(hbEul(part(cone(0, 0.07, 0.5), pal.trim, s * 0.3, 0.3, -0.02), 0, 0, -s * 0.9))
                g.addChildNode(hbEul(glow(cone(0, 0.035, 0.18), pal.glow, s * 0.5, 0.5, -0.02), 0, 0, -s * 0.5))
            }
            g.addChildNode(glow(hbBox(0.3, 0.02, 0.02, 0.004), pal.glow, 0, 0.19, 0.25))
        case 3:
            g.addChildNode(hbEul(part(cone(0, 0.3, 0.62), pal.main, 0, 0.3, -0.12), -0.35, 0, 0))
            for s: Float in [-1, 1] {
                g.addChildNode(hbEul(glow(cone(0, 0.025, 0.16), pal.glow, s * 0.07, 0.1, 0.285), Float.pi, 0, 0))
            }
        case 4:
            for s: Float in [-1, 1] {
                g.addChildNode(hbEul(hbMetal(hbBox(0.03, 0.34, 0.14), pal.trim, s * 0.32, 0.2, -0.06), 0, 0, -s * 0.5))
                g.addChildNode(hbEul(hbMetal(hbBox(0.03, 0.26, 0.12), pal.trim, s * 0.4, 0.3, -0.06), 0, 0, -s * 0.75))
            }
            g.addChildNode(glow(cone(0, 0.05, 0.3), pal.glow, 0, 0.36, 0))
        case 5:
            g.addChildNode(hbMetal(hbBox(0.3, 0.16, 0.06, 0.02), TierPal.c(0.88, 0.86, 0.78), 0, -0.16, 0.24))
            for s: Float in [-1, 1] {
                g.addChildNode(glow(hbBall(0.04, 8), pal.glow, s * 0.1, -0.02, 0.29))
                g.addChildNode(hbEul(part(cone(0, 0.045, 0.28), pal.trim, s * 0.14, 0.34, 0.0), 0, 0, -s * 0.25))
            }
            g.addChildNode(part(cone(0, 0.05, 0.32), pal.trim, 0, 0.4, -0.04))
        default:
            for i in 0..<5 {
                let a = Float(i) / 4 * Float.pi - Float.pi / 2
                g.addChildNode(hbEul(glow(cone(0, 0.05, 0.5), pal.glow, sin(a) * 0.3, 0.32 + cos(a) * 0.1, -0.08), -0.25, 0, -sin(a) * 0.8))
            }
            g.addChildNode(glow(hbBall(0.045, 8), pal.glow, 0, 0.17, 0.28))
        }
        if p.rarity >= 3 { g.addChildNode(glow(SCNTorus(ringRadius: 0.275, pipeRadius: 0.008), pal.glow, 0, 0.14, -0.02)) }
    }

    // MARK: マント・護符

    func cape() {
        let a = look.armor
        let pal = TierPal.of(a?.tier ?? 0)
        let c: UIColor
        switch job {
        case .sword: c = a == nil ? TierPal.c(0.5, 0.09, 0.10) : pal.dark.blended(0.12)
        case .bow: c = a == nil ? TierPal.c(0.13, 0.32, 0.18) : pal.dark.blended(0.12)
        case .mage: c = a == nil ? TierPal.c(0.22, 0.10, 0.42) : pal.dark.blended(0.12)
        case .priest: c = a == nil ? TierPal.c(0.9, 0.84, 0.58) : pal.dark.blended(0.2)
        }
        let top = SCNNode()
        top.simdPosition = hbV(0, 1.38, -0.24)
        top.simdEulerAngles = SIMD3<Float>(0.15, 0, 0)
        let len: CGFloat = job == .mage ? 1.15 : 0.95
        top.addChildNode(part(hbBox(0.66, len, 0.03, 0.006), c, 0, Float(-len / 2), 0))
        if let p = a, p.rarity >= 2 {
            top.addChildNode(glow(hbBox(0.66, 0.02, 0.035, 0.004), pal.glow, 0, Float(-len), 0))
        } else {
            top.addChildNode(part(hbBox(0.66, 0.04, 0.035, 0.006), goldUI, 0, Float(-len), 0))
        }
        top.runAction(.repeatForever(.sequence([
            .rotateTo(x: 0.08, y: 0, z: 0, duration: 1.0, usesShortestUnitArc: true),
            .rotateTo(x: 0.24, y: 0, z: 0, duration: 1.2, usesShortestUnitArc: true)
        ])))
        body.addChildNode(top)
    }

    func charm() {
        guard let p = look.charm else { return }
        let pal = TierPal.of(p.tier)
        let uniq = p.unique != nil
        body.addChildNode(hbMetal(SCNTorus(ringRadius: 0.2, pipeRadius: 0.012), pal.trim, 0, 1.30, 0.04))
        body.addChildNode(glow(hbBall(uniq ? 0.085 : 0.065, 10), pal.glow, 0, 1.12, 0.25))
        body.addChildNode(hbMetal(SCNTorus(ringRadius: 0.075, pipeRadius: 0.014), pal.trim, 0, 1.12, 0.245))
        if p.rarity >= 3 || uniq {
            let orbit = SCNNode()
            orbit.simdPosition = hbV(0, 1.0, 0)
            for k in 0..<(uniq ? 3 : 2) {
                let ang = Float(k) / Float(uniq ? 3 : 2) * 2 * Float.pi
                orbit.addChildNode(glow(hbBall(0.04, 6), pal.glow, sin(ang) * 0.62, 0, cos(ang) * 0.62))
            }
            orbit.runAction(.repeatForever(.rotateBy(x: 0, y: 6.28, z: 0, duration: uniq ? 2.4 : 3.6)))
            body.addChildNode(orbit)
        }
    }

    // MARK: セット効果の光輪

    func aura() {
        guard let t = look.setTier else { return }
        let pal = TierPal.of(t)
        let ring = glow(SCNTorus(ringRadius: 0.85, pipeRadius: 0.025), pal.glow, 0, 0.04, 0)
        ring.runAction(.repeatForever(.rotateBy(x: 0, y: 6.28, z: 0, duration: 6)))
        root.addChildNode(ring)
        let ring2 = glow(SCNTorus(ringRadius: 0.62, pipeRadius: 0.015), pal.trim, 0, 0.05, 0)
        root.addChildNode(ring2)
        let em = SCNNode()
        em.simdPosition = hbV(0, 0.1, 0)
        let ps = flameSystem(pal.glow)
        ps.emitterShape = SCNTorus(ringRadius: 0.85, pipeRadius: 0.02)
        ps.birthRate = 14
        ps.particleSize = 0.07
        ps.particleVelocity = 0.5
        em.addParticleSystem(ps)
        root.addChildNode(em)
        if look.setFull {
            let orbit = SCNNode()
            orbit.simdPosition = hbV(0, 1.7, 0)
            for k in 0..<4 {
                let ang = Float(k) / 4 * 2 * Float.pi
                orbit.addChildNode(glow(cone(0, 0.07, 0.3), pal.glow, sin(ang) * 0.75, 0.0, cos(ang) * 0.75))
            }
            orbit.runAction(.repeatForever(.rotateBy(x: 0, y: -6.28, z: 0, duration: 4)))
            root.addChildNode(orbit)
            let em2 = SCNNode()
            em2.simdPosition = hbV(0, 1.0, 0)
            let ps2 = flameSystem(pal.trim)
            ps2.birthRate = 22
            ps2.emitterShape = SCNSphere(radius: 0.5)
            ps2.particleSize = 0.06
            em2.addParticleSystem(ps2)
            root.addChildNode(em2)
        }
    }

    // MARK: 武器（職業ごとの形 × ティアの意匠 × 属性の発光）

    func weaponInfo() -> (Int, TierPal, UIColor, Int, Bool, Element) {
        let p = look.weapon
        let t = p?.tier ?? 0
        let pal = TierPal.of(t)
        let el = p?.element ?? .plain
        let gc = el == .plain ? pal.glow : el.color
        return (t, pal, gc, p?.rarity ?? 0, p?.unique != nil, el)
    }

    func sword() {
        wpn.simdPosition = hbV(0.46, 0.72, 0.42)
        let (t, pal, gc, r, uniq, el) = weaponInfo()
        // 柄・柄頭
        wpn.addChildNode(hbEul(part(hbCap(0.035, 0.36), leather, 0, 0, -0.04), Float.pi / 2, 0, 0))
        wpn.addChildNode(hbMetal(hbBall(0.055, 10), pal.trim, 0, 0, -0.24))
        // 鍔
        let w = CGFloat(0.34 + Double(t) * 0.02)
        wpn.addChildNode(hbMetal(hbBox(w, 0.06, 0.07, 0.015), pal.trim, 0, 0, 0.16))
        for sx: Float in [-1, 1] {
            let ex = sx * Float(w) / 2
            switch t {
            case 1:
                wpn.addChildNode(hbEul(glow(cone(0, 0.05, 0.22), pal.glow, ex, 0, 0.16), 0, 0, -sx * 1.3))
            case 2:
                wpn.addChildNode(hbEul(part(cone(0, 0.05, 0.2), pal.dark, ex, 0, 0.16), 0, 0, -sx * 1.4))
                wpn.addChildNode(glow(hbBall(0.03, 6), pal.glow, ex, 0, 0.16))
            case 3:
                wpn.addChildNode(hbEul(part(cone(0, 0.04, 0.26), pal.trim, ex, 0, 0.26), Float.pi / 2, 0, 0))
            case 4:
                wpn.addChildNode(hbEul(hbMetal(hbBox(0.24, 0.02, 0.1), pal.trim, ex * 1.2, 0, 0.12), 0, sx * 0.4, 0))
            case 5:
                wpn.addChildNode(hbMetal(hbBall(0.05, 8), pal.trim, ex, 0, 0.16))
                wpn.addChildNode(hbEul(part(cone(0, 0.03, 0.16), pal.trim, ex, 0, 0.1), -Float.pi / 2, 0, 0))
            case 6:
                wpn.addChildNode(glow(hbBall(0.045, 8), pal.glow, ex, 0, 0.16))
            default:
                wpn.addChildNode(hbMetal(hbBall(0.04, 8), pal.trim, ex, 0, 0.16))
            }
        }
        // 刃
        let bn = hbMetal(hbPoly(hbBladePts(t), depth: 0.035), pal.blade, 0, 0, 0.19)
        hbCenterZ(bn)
        bn.simdEulerAngles = SIMD3<Float>(Float.pi / 2, 0, 0)
        wpn.addChildNode(bn)
        let L = hbBladeLen[min(max(t, 0), 6)]
        // 刃の発光（ティア1以上・属性付き・高レア）
        if t >= 1 || el != .plain || r >= 2 {
            wpn.addChildNode(glow(hbBox(0.022, 0.014, CGFloat(L) * (t == 5 ? 0.8 : 0.82), 0.003), gc, 0, 0.02, 0.19 + L * (t == 5 ? 0.42 : 0.45)))
        }
        if t == 2 {
            for (i, zz) in [Float(0.55), 0.85, 1.15].enumerated() {
                wpn.addChildNode(hbEul(glow(hbBox(0.1, 0.012, 0.015, 0.002), gc, i % 2 == 0 ? 0.04 : -0.04, 0.02, zz), 0, i % 2 == 0 ? 0.5 : -0.5, 0))
            }
        }
        if t == 5 {
            wpn.addChildNode(glow(hbBox(0.3, 0.012, 0.02, 0.003), gc, 0.33, 0.02, 0.19 + 0.86))
        }
        // 粒子（属性・高レア・激レア）
        if el != .plain || r >= 4 || uniq {
            let em = SCNNode()
            em.simdPosition = hbV(0, 0.03, 0.19 + L * 0.6)
            em.addParticleSystem(hbElemFX(el, gc))
            wpn.addChildNode(em)
        }
        if uniq {
            let tip = glow(hbBall(0.06, 8), gc, 0, 0.03, 0.19 + L)
            tip.runAction(.repeatForever(.sequence([.scale(to: 1.5, duration: 0.5), .scale(to: 0.8, duration: 0.5)])))
            wpn.addChildNode(tip)
        }
    }

    func bow() {
        wpn.simdPosition = hbV(0.46, 0.80, 0.42)
        let (t, pal, gc, r, uniq, el) = weaponInfo()
        let len = 1.35 + CGFloat(t) * 0.05
        let h = len / 2
        let path = UIBezierPath()
        path.move(to: CGPoint(x: 0, y: -h))
        path.addQuadCurve(to: CGPoint(x: 0, y: h), controlPoint: CGPoint(x: 0.6, y: 0))
        path.addQuadCurve(to: CGPoint(x: 0, y: -h), controlPoint: CGPoint(x: 0.44, y: 0))
        path.close()
        let shape = SCNShape(path: path, extrusionDepth: 0.07)
        shape.chamferRadius = 0
        let wood = t == 0 ? TierPal.c(0.45, 0.28, 0.14) : pal.main
        let bn = hbMetal(shape, wood, 0, 0.0, 0)
        hbCenterZ(bn)
        bn.simdEulerAngles = SIMD3<Float>(0, -Float.pi / 2, 0)
        wpn.addChildNode(bn)
        // 弦
        wpn.addChildNode(part(hbBox(0.012, CGFloat(len), 0.012, 0.002), UIColor(white: 0.92, alpha: 1), 0, 0, 0))
        // 握り
        wpn.addChildNode(hbMetal(hbBox(0.09, 0.2, 0.11, 0.02), leather, 0, 0, 0.22))
        wpn.addChildNode(glow(hbBall(0.04, 8), gc, 0, 0.13, 0.24))
        // 先端の意匠
        for sy: Float in [-1, 1] {
            let ty = sy * Float(h)
            switch t {
            case 1: wpn.addChildNode(glow(cone(0, 0.04, 0.2), pal.glow, 0, ty, 0.0))
            case 2: wpn.addChildNode(glow(hbBall(0.045, 8), pal.glow, 0, ty, 0.0))
            case 3: wpn.addChildNode(hbEul(part(cone(0, 0.035, 0.24), pal.trim, 0, ty, -0.05), sy * 2.2, 0, 0))
            case 4:
                wpn.addChildNode(hbEul(hbMetal(hbBox(0.02, 0.22, 0.14), pal.trim, 0, ty - sy * 0.08, -0.04), -sy * 0.5, 0, 0))
            case 5: wpn.addChildNode(hbEul(part(cone(0, 0.04, 0.22), pal.trim, 0, ty, -0.03), sy * 2.5, 0, 0))
            case 6:
                wpn.addChildNode(glow(cone(0, 0.045, 0.28), pal.glow, 0, ty + sy * 0.1, -0.02))
            default: wpn.addChildNode(hbMetal(hbBall(0.03, 6), pal.trim, 0, ty, 0.0))
            }
        }
        // つがえた矢
        let arrowC = el == .plain ? pal.glow : gc
        wpn.addChildNode(part(hbBox(0.018, 0.018, 0.85, 0.003), TierPal.c(0.7, 0.55, 0.35), 0, 0.0, 0.25))
        wpn.addChildNode(hbEul(glow(cone(0, 0.04, 0.16), arrowC, 0, 0, 0.74), Float.pi / 2, 0, 0))
        if el != .plain || r >= 4 || uniq {
            let em = SCNNode()
            em.simdPosition = hbV(0, 0, 0.1)
            em.addParticleSystem(hbElemFX(el, gc))
            wpn.addChildNode(em)
        }
    }

    func staff() {
        wpn.simdPosition = hbV(0.46, 0.72, 0.42)
        let (t, pal, gc, r, uniq, el) = weaponInfo()
        let wood = t == 0 ? TierPal.c(0.42, 0.27, 0.14) : pal.dark.blended(0.18)
        wpn.addChildNode(part(hbCap(0.04, 1.9), wood, 0, 0.35, 0.05))
        wpn.addChildNode(hbMetal(SCNTorus(ringRadius: 0.05, pipeRadius: 0.014), pal.trim, 0, 0.9, 0.05))
        let top = SCNNode()
        top.simdPosition = hbV(0, 1.3, 0.05)
        wpn.addChildNode(top)
        switch t {
        case 0:
            top.addChildNode(glow(hbBall(0.15, 12), gc, 0, 0.12, 0))
            for k in 0..<4 {
                let a = Float(k) / 4 * 2 * Float.pi
                top.addChildNode(hbEul(hbMetal(cone(0, 0.025, 0.34), pal.trim, sin(a) * 0.1, 0.06, cos(a) * 0.1), cos(a) * 0.4, 0, -sin(a) * 0.4))
            }
        case 1:
            top.addChildNode(glow(cone(0, 0.1, 0.55), pal.glow, 0, 0.3, 0))
            top.addChildNode(hbEul(glow(cone(0, 0.07, 0.38), pal.glow, -0.1, 0.18, 0), 0, 0, 0.6))
            top.addChildNode(hbEul(glow(cone(0, 0.07, 0.38), pal.glow, 0.1, 0.18, 0.02), 0, 0, -0.6))
        case 2:
            top.addChildNode(glow(hbBall(0.17, 12), gc, 0, 0.18, 0))
            top.addChildNode(hbMetal(hbBox(0.3, 0.04, 0.3, 0.01), pal.trim, 0, 0.0, 0))
            let em = SCNNode()
            em.simdPosition = hbV(0, 0.2, 0)
            em.addParticleSystem(flameSystem(pal.glow))
            top.addChildNode(em)
        case 3:
            for s: Float in [-1, 1] {
                top.addChildNode(hbEul(part(cone(0, 0.06, 0.5), pal.trim, s * 0.13, 0.2, 0), 0, 0, -s * 0.5))
            }
            top.addChildNode(glow(hbBall(0.12, 10), gc, 0, 0.2, 0))
        case 4:
            top.addChildNode(glow(hbBall(0.1, 10), gc, 0, 0.2, 0))
            let ring = glow(SCNTorus(ringRadius: 0.2, pipeRadius: 0.025), pal.glow, 0, 0.2, 0)
            ring.runAction(.repeatForever(.rotateBy(x: 3.14, y: 6.28, z: 0, duration: 2.5)))
            top.addChildNode(ring)
            for k in 0..<4 {
                let a = Float(k) / 4 * 2 * Float.pi
                top.addChildNode(hbEul(hbMetal(cone(0, 0.03, 0.24), pal.trim, sin(a) * 0.16, 0.2, cos(a) * 0.16), cos(a) * 1.2, 0, -sin(a) * 1.2))
            }
        case 5:
            top.addChildNode(hbMetal(hbBall(0.17, 12), TierPal.c(0.88, 0.86, 0.78), 0, 0.2, 0))
            top.addChildNode(hbMetal(hbBox(0.18, 0.1, 0.14, 0.02), TierPal.c(0.88, 0.86, 0.78), 0, 0.06, 0.04))
            for s: Float in [-1, 1] { top.addChildNode(glow(hbBall(0.04, 8), gc, s * 0.07, 0.22, 0.14)) }
        default:
            top.addChildNode(part(hbBall(0.15, 12), UIColor.black, 0, 0.22, 0))
            for k in 0..<2 {
                let ring = glow(SCNTorus(ringRadius: 0.26, pipeRadius: 0.02), pal.glow, 0, 0.22, 0)
                ring.simdEulerAngles = SIMD3<Float>(Float(k) * 1.1, 0, Float(k) * 0.6)
                ring.runAction(.repeatForever(.rotateBy(x: 0, y: 6.28, z: 0, duration: 3 + Double(k))))
                top.addChildNode(ring)
            }
            top.addChildNode(glow(hbBall(0.07, 8), gc, 0, 0.22, 0))
        }
        if el != .plain || r >= 4 || uniq {
            let em = SCNNode()
            em.simdPosition = hbV(0, 0.2, 0)
            em.addParticleSystem(hbElemFX(el, gc))
            top.addChildNode(em)
        }
    }

    func mace() {
        wpn.simdPosition = hbV(0.46, 0.72, 0.42)
        let (t, pal, gc, r, uniq, el) = weaponInfo()
        wpn.addChildNode(hbMetal(hbCap(0.04, 1.5), t == 0 ? TierPal.c(0.55, 0.4, 0.2) : pal.main, 0, 0.15, 0.05))
        wpn.addChildNode(hbMetal(SCNTorus(ringRadius: 0.055, pipeRadius: 0.014), goldUI, 0, -0.3, 0.05))
        let top = SCNNode()
        top.simdPosition = hbV(0, 0.95, 0.05)
        wpn.addChildNode(top)
        top.addChildNode(hbMetal(hbBall(0.13, 12), pal.trim, 0, 0.1, 0))
        let flanges = 6
        for k in 0..<flanges {
            let a = Float(k) / Float(flanges) * 2 * Float.pi
            let fh = CGFloat(0.22 + Double(t) * 0.015)
            top.addChildNode(hbEul(hbMetal(hbBox(0.05, fh, 0.09, 0.008), pal.main, sin(a) * 0.15, 0.1, cos(a) * 0.15), 0, a, 0))
        }
        top.addChildNode(glow(hbBall(0.07, 8), gc, 0, 0.3, 0))
        if t >= 2 {
            let burst = SCNNode()
            burst.simdPosition = hbV(0, 0.3, 0)
            for k in 0..<(4 + t) {
                let a = Float(k) / Float(4 + t) * 2 * Float.pi
                burst.addChildNode(hbEul(glow(cone(0, 0.025, 0.2), pal.glow, sin(a) * 0.16, 0, cos(a) * 0.16), cos(a) * 1.3, 0, -sin(a) * 1.3))
            }
            burst.runAction(.repeatForever(.rotateBy(x: 0, y: 6.28, z: 0, duration: 5)))
            top.addChildNode(burst)
        }
        if t >= 4 {
            for s: Float in [-1, 1] {
                top.addChildNode(hbEul(hbMetal(hbBox(0.03, 0.3, 0.14), pal.trim, s * 0.2, 0.3, -0.02), 0, 0, -s * 0.6))
            }
        }
        if el != .plain || r >= 4 || uniq {
            let em = SCNNode()
            em.simdPosition = hbV(0, 0.3, 0)
            em.addParticleSystem(hbElemFX(el, gc))
            top.addChildNode(em)
        }
    }
}

// MARK: - 歩行・攻撃・回避のモーション（手足の関節ノードを毎フレーム回す）

extension Game {
    func poseHero(_ dt: Float, moving: Bool, rolling: Bool) {
        walkAmp += ((moving || rolling ? 1 : 0) - walkAmp) * min(1, dt * 12)
        if moving || rolling { walkPh += dt * (rolling ? 18 : 12) }
        let amp = walkAmp
        let sw = sin(walkPh)
        var legL = sw * 0.85 * amp, legR = -sw * 0.85 * amp
        var armL = -sw * 0.7 * amp, armR = sw * 0.4 * amp
        var lean = 0.1 * amp
        var twist: Float = 0
        var roll = sin(walkPh) * 0.05 * amp
        var lunge: Float = 0
        // 待機のゆるい呼吸
        let br = sin(time * 2) * 0.05 * (1 - amp)
        armL += br; armR -= br

        if rolling {
            legL = -1.2; legR = -0.9
            armL = -1.3; armR = -1.3
            lean = 0.75
            roll = 0
        } else if atkAnimT > 0 {
            atkAnimT = max(0, atkAnimT - dt)
            let p = 1 - atkAnimT / 0.34
            let pulse = sin(min(1, p) * Float.pi)
            if job == .sword {
                if p < 0.3 {
                    let u = p / 0.3
                    armR = 1.1 * u; twist = -0.45 * u; lean = -0.05 * u
                } else if p < 0.6 {
                    let u = (p - 0.3) / 0.3
                    armR = 1.1 - 2.9 * u; twist = -0.45 + 0.95 * u; lean = 0.2 * u; lunge = 0.18 * u
                } else {
                    let u = (p - 0.6) / 0.4
                    armR = -1.8 * (1 - u); twist = 0.5 * (1 - u); lean = 0.2 * (1 - u); lunge = 0.18 * (1 - u)
                }
                armL = -0.5 * pulse
            } else {
                armR = -1.3 * pulse
                armL = (job == .bow ? -1.1 : -0.6) * pulse
                lean = -0.08 * pulse
                lunge = -0.06 * pulse
            }
        }
        limbs["legL"]?.simdEulerAngles.x = legL
        limbs["legR"]?.simdEulerAngles.x = legR
        limbs["armL"]?.simdEulerAngles.x = armL
        limbs["armR"]?.simdEulerAngles.x = armR
        if let b = playerBody {
            b.simdEulerAngles = SIMD3<Float>(lean, twist, roll)
            let bob: Float = (moving || rolling) ? abs(sin(walkPh)) * 0.12 : sin(time * 2) * 0.03
            b.simdPosition = SIMD3<Float>(0, bob, lunge)
        }
    }
}
