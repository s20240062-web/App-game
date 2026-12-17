import SwiftUI
import SceneKit
import simd

// MARK: - ジオメトリ補助

func part(_ g: SCNGeometry, _ c: UIColor, _ x: Float, _ y: Float, _ z: Float) -> SCNNode {
    g.firstMaterial?.diffuse.contents = c
    let n = SCNNode(geometry: g)
    n.simdPosition = SIMD3<Float>(x, y, z)
    return n
}
/// 発光パーツ（ライティング無効・ブルームで光る）
func glow(_ g: SCNGeometry, _ c: UIColor, _ x: Float, _ y: Float, _ z: Float) -> SCNNode {
    g.firstMaterial?.diffuse.contents = c
    g.firstMaterial?.lightingModel = .constant
    let n = SCNNode(geometry: g)
    n.simdPosition = SIMD3<Float>(x, y, z)
    n.name = "glow"
    return n
}
func box(_ w: CGFloat, _ h: CGFloat, _ l: CGFloat) -> SCNBox { SCNBox(width: w, height: h, length: l, chamferRadius: 0.05) }
func cone(_ top: CGFloat, _ bottom: CGFloat, _ h: CGFloat) -> SCNCone {
    let c = SCNCone(topRadius: top, bottomRadius: bottom, height: h)
    c.radialSegmentCount = 7
    return c
}
func ball(_ r: CGFloat) -> SCNSphere {
    let s = SCNSphere(radius: r)
    s.isGeodesic = true
    s.segmentCount = 8
    return s
}
func cyl(_ r: CGFloat, _ h: CGFloat) -> SCNCylinder {
    let c = SCNCylinder(radius: r, height: h)
    c.radialSegmentCount = 12
    return c
}

func setFlash(_ n: SCNNode, _ color: UIColor?) {
    n.enumerateHierarchy { node, _ in
        if node.name == "glow" { return }
        guard let m = node.geometry?.firstMaterial else { return }
        m.emission.contents = color ?? UIColor.black
    }
}

func flameSystem(_ c: UIColor) -> SCNParticleSystem {
    let ps = SCNParticleSystem()
    ps.birthRate = 20
    ps.particleLifeSpan = 0.6
    ps.particleLifeSpanVariation = 0.2
    ps.particleVelocity = 1.2
    ps.particleVelocityVariation = 0.5
    ps.emitterShape = SCNSphere(radius: 0.08)
    ps.spreadingAngle = 15
    ps.particleSize = 0.16
    ps.particleSizeVariation = 0.05
    ps.particleColor = c
    ps.blendMode = .additive
    ps.isLightingEnabled = false
    ps.acceleration = SCNVector3(0, 1.5, 0)
    return ps
}

// MARK: - 主人公

func hero(_ job: Job) -> SCNNode {
    let n = SCNNode(), body = SCNNode(), wpn = SCNNode()
    body.name = "body"; wpn.name = "wpn"
    n.addChildNode(body)
    let skin = UIColor(red: 0.95, green: 0.77, blue: 0.62, alpha: 1)
    let dark = UIColor(white: 0.16, alpha: 1)
    let cloth = job.color
    let leather = UIColor(red: 0.35, green: 0.22, blue: 0.12, alpha: 1)
    body.addChildNode(part(box(0.22, 0.5, 0.26), dark, -0.2, 0.25, 0))
    body.addChildNode(part(box(0.22, 0.5, 0.26), dark, 0.2, 0.25, 0))
    body.addChildNode(part(box(0.72, 0.75, 0.44), cloth, 0, 0.88, 0))
    body.addChildNode(part(box(0.78, 0.12, 0.48), leather, 0, 0.55, 0))
    body.addChildNode(part(box(0.76, 0.08, 0.46), goldUI, 0, 1.23, 0))
    body.addChildNode(part(box(0.2, 0.6, 0.22), cloth, -0.48, 0.88, 0))
    body.addChildNode(part(box(0.2, 0.6, 0.22), cloth, 0.48, 0.88, 0))
    body.addChildNode(part(box(0.52, 0.5, 0.5), skin, 0, 1.52, 0))
    body.addChildNode(part(box(0.09, 0.12, 0.04), UIColor.black, -0.13, 1.55, 0.26))
    body.addChildNode(part(box(0.09, 0.12, 0.04), UIColor.black, 0.13, 1.55, 0.26))
    wpn.simdPosition = SIMD3<Float>(0.62, 0.85, 0.15)
    switch job {
    case .sword:
        body.addChildNode(part(box(0.58, 0.18, 0.56), UIColor(red: 0.3, green: 0.18, blue: 0.1, alpha: 1), 0, 1.8, 0))
        wpn.addChildNode(part(box(0.1, 0.12, 1.2), UIColor(white: 0.85, alpha: 1), 0, 0, 0.7))
        wpn.addChildNode(part(box(0.34, 0.08, 0.1), goldUI, 0, 0, 0.08))
        body.addChildNode(part(box(0.1, 0.75, 0.55), UIColor.gray, -0.62, 0.9, 0.12))
        body.addChildNode(part(box(0.12, 0.3, 0.3), goldUI, -0.65, 0.95, 0.12))
    case .bow:
        body.addChildNode(part(cone(0.0, 0.46, 0.5), UIColor(red: 0.12, green: 0.4, blue: 0.2, alpha: 1), 0, 1.95, 0))
        wpn.addChildNode(part(box(0.07, 1.25, 0.12), UIColor.brown, 0, 0.1, 0.35))
        wpn.addChildNode(part(box(0.02, 1.15, 0.02), UIColor.white, 0, 0.1, 0.2))
        body.addChildNode(part(box(0.22, 0.6, 0.2), leather, 0.12, 1.0, -0.34))
    case .mage:
        body.addChildNode(part(cone(0.0, 0.55, 0.85), UIColor(red: 0.3, green: 0.12, blue: 0.5, alpha: 1), 0, 2.15, 0))
        body.addChildNode(part(box(0.9, 0.08, 0.9), UIColor(red: 0.3, green: 0.12, blue: 0.5, alpha: 1), 0, 1.78, 0))
        wpn.addChildNode(part(box(0.08, 1.6, 0.08), UIColor.brown, 0, 0.35, 0.2))
        wpn.addChildNode(glow(ball(0.17), UIColor.cyan, 0, 1.2, 0.2))
    case .priest:
        body.addChildNode(part(cone(0.18, 0.4, 0.5), UIColor.white, 0, 1.95, 0))
        let halo = glow(SCNTorus(ringRadius: 0.3, pipeRadius: 0.03), UIColor.systemYellow, 0, 2.25, 0)
        body.addChildNode(halo)
        wpn.addChildNode(part(box(0.08, 1.5, 0.08), UIColor.systemYellow, 0, 0.3, 0.2))
        wpn.addChildNode(part(box(0.45, 0.1, 0.08), UIColor.systemYellow, 0, 0.85, 0.2))
    }
    body.addChildNode(wpn)
    return n
}

// MARK: - 敵モデル

func foeModel(_ k: Kind, _ tint: UIColor) -> SCNNode {
    if k.isNew { return foeModel2(k, tint) }
    let n = SCNNode()
    let body = SCNNode()
    body.name = "body"
    n.addChildNode(body)
    let dark = UIColor(white: 0.14, alpha: 1)
    let bone = UIColor(red: 0.9, green: 0.88, blue: 0.8, alpha: 1)
    switch k {
    case .slime, .mini:
        let g = ball(0.66)
        let b = part(g, tint, 0, 0.5, 0)
        g.firstMaterial?.transparency = 0.88
        b.simdScale = SIMD3<Float>(1, 0.78, 1)
        body.addChildNode(b)
        body.addChildNode(part(ball(0.28), tint.withAlphaComponent(1), 0, 0.35, 0))
        body.addChildNode(glow(ball(0.1), UIColor.white, -0.22, 0.68, 0.5))
        body.addChildNode(glow(ball(0.1), UIColor.white, 0.22, 0.68, 0.5))
        body.addChildNode(part(ball(0.05), UIColor.black, -0.22, 0.68, 0.59))
        body.addChildNode(part(ball(0.05), UIColor.black, 0.22, 0.68, 0.59))
        body.runAction(.repeatForever(.sequence([.scale(to: 1.07, duration: 0.45), .scale(to: 0.94, duration: 0.45)])))
        if k == .mini { n.simdScale = SIMD3<Float>(repeating: 0.55) }
    case .archer:
        body.addChildNode(part(cone(0.25, 0.55, 1.2), UIColor(red: 0.7, green: 0.4, blue: 0.15, alpha: 1), 0, 0.6, 0))
        body.addChildNode(part(ball(0.28), UIColor(red: 0.9, green: 0.75, blue: 0.6, alpha: 1), 0, 1.4, 0))
        body.addChildNode(part(cone(0, 0.38, 0.5), UIColor(red: 0.35, green: 0.2, blue: 0.1, alpha: 1), 0, 1.8, 0))
        body.addChildNode(glow(box(0.08, 0.06, 0.04), UIColor.red, -0.1, 1.42, 0.26))
        body.addChildNode(glow(box(0.08, 0.06, 0.04), UIColor.red, 0.1, 1.42, 0.26))
        body.addChildNode(part(box(0.07, 1.1, 0.1), UIColor.brown, 0.55, 0.9, 0.3))
    case .charger:
        body.addChildNode(part(box(1.0, 0.85, 1.5), UIColor(red: 0.45, green: 0.28, blue: 0.18, alpha: 1), 0, 0.75, 0))
        body.addChildNode(part(box(0.8, 0.7, 0.6), UIColor(red: 0.4, green: 0.24, blue: 0.15, alpha: 1), 0, 0.85, 0.85))
        for x: Float in [-0.35, 0.35] {
            body.addChildNode(part(cone(0, 0.14, 0.7), bone, x, 0.6, 1.25))
            body.addChildNode(glow(box(0.1, 0.08, 0.04), UIColor.red, x * 0.7, 1.05, 1.16))
            body.addChildNode(part(box(0.22, 0.4, 0.22), dark, x, 0.2, -0.45))
            body.addChildNode(part(box(0.22, 0.4, 0.22), dark, x, 0.2, 0.45))
        }
        body.addChildNode(part(box(0.5, 0.2, 1.3), UIColor(red: 0.3, green: 0.17, blue: 0.1, alpha: 1), 0, 1.25, -0.1))
    case .bat:
        body.addChildNode(part(ball(0.28), UIColor(red: 0.28, green: 0.12, blue: 0.35, alpha: 1), 0, 0, 0))
        body.addChildNode(glow(ball(0.06), UIColor.red, -0.1, 0.06, 0.24))
        body.addChildNode(glow(ball(0.06), UIColor.red, 0.1, 0.06, 0.24))
        body.addChildNode(part(cone(0, 0.08, 0.2), dark, -0.12, 0.3, 0))
        body.addChildNode(part(cone(0, 0.08, 0.2), dark, 0.12, 0.3, 0))
        for s: Float in [-1, 1] {
            let w = SCNNode()
            w.simdPosition = SIMD3<Float>(s * 0.2, 0, 0)
            w.addChildNode(part(box(0.9, 0.04, 0.45), UIColor(red: 0.22, green: 0.08, blue: 0.3, alpha: 1), s * 0.45, 0, 0))
            w.runAction(.repeatForever(.sequence([.rotateBy(x: 0, y: 0, z: CGFloat(s) * 0.9, duration: 0.11), .rotateBy(x: 0, y: 0, z: CGFloat(s) * -0.9, duration: 0.11)])))
            body.addChildNode(w)
        }
    case .mage:
        body.addChildNode(part(cone(0.2, 0.6, 1.3), UIColor(red: 0.25, green: 0.1, blue: 0.4, alpha: 1), 0, 0.65, 0))
        body.addChildNode(part(ball(0.3), UIColor(red: 0.2, green: 0.2, blue: 0.25, alpha: 1), 0, 1.5, 0))
        body.addChildNode(part(cone(0, 0.42, 0.7), UIColor(red: 0.2, green: 0.08, blue: 0.32, alpha: 1), 0, 1.95, 0))
        body.addChildNode(glow(box(0.1, 0.07, 0.04), UIColor.magenta, -0.1, 1.5, 0.27))
        body.addChildNode(glow(box(0.1, 0.07, 0.04), UIColor.magenta, 0.1, 1.5, 0.27))
        let orbit = SCNNode()
        orbit.simdPosition = SIMD3<Float>(0, 1.1, 0)
        orbit.addChildNode(glow(ball(0.16), UIColor.magenta, 0.8, 0, 0))
        orbit.runAction(.repeatForever(.rotateBy(x: 0, y: 6.28, z: 0, duration: 2)))
        body.addChildNode(orbit)
    case .knight:
        let armor = UIColor(white: 0.5, alpha: 1)
        body.addChildNode(part(box(0.22, 0.6, 0.24), bone, -0.2, 0.3, 0))
        body.addChildNode(part(box(0.22, 0.6, 0.24), bone, 0.2, 0.3, 0))
        body.addChildNode(part(box(0.85, 0.9, 0.5), armor, 0, 1.05, 0))
        body.addChildNode(part(box(0.35, 0.25, 0.55), armor, -0.55, 1.45, 0))
        body.addChildNode(part(box(0.35, 0.25, 0.55), armor, 0.55, 1.45, 0))
        body.addChildNode(part(box(0.5, 0.5, 0.5), bone, 0, 1.85, 0))
        body.addChildNode(glow(box(0.1, 0.1, 0.04), UIColor.cyan, -0.12, 1.88, 0.26))
        body.addChildNode(glow(box(0.1, 0.1, 0.04), UIColor.cyan, 0.12, 1.88, 0.26))
        body.addChildNode(part(box(0.12, 0.9, 0.7), UIColor(white: 0.35, alpha: 1), -0.72, 1.0, 0.2))
        body.addChildNode(part(box(0.1, 0.1, 1.2), UIColor(white: 0.7, alpha: 1), 0.7, 1.0, 0.6))
    case .warden:
        let stone = UIColor(red: 0.42, green: 0.40, blue: 0.38, alpha: 1)
        body.addChildNode(part(box(0.5, 0.7, 0.5), stone, -0.3, 0.35, 0))
        body.addChildNode(part(box(0.5, 0.7, 0.5), stone, 0.3, 0.35, 0))
        body.addChildNode(part(box(1.3, 1.1, 0.8), stone, 0, 1.25, 0))
        body.addChildNode(part(box(0.55, 1.1, 0.55), stone, -0.95, 1.1, 0.1))
        body.addChildNode(part(box(0.55, 1.1, 0.55), stone, 0.95, 1.1, 0.1))
        body.addChildNode(part(box(0.75, 0.55, 0.75), UIColor(red: 0.36, green: 0.34, blue: 0.32, alpha: 1), -0.95, 0.4, 0.2))
        body.addChildNode(part(box(0.75, 0.55, 0.75), UIColor(red: 0.36, green: 0.34, blue: 0.32, alpha: 1), 0.95, 0.4, 0.2))
        body.addChildNode(part(box(0.65, 0.55, 0.6), stone, 0, 2.15, 0))
        body.addChildNode(glow(box(0.45, 0.07, 0.05), UIColor.cyan, 0, 2.2, 0.31))
        body.addChildNode(glow(box(0.7, 0.07, 0.05), UIColor.cyan, 0, 1.4, 0.41))
        body.addChildNode(glow(box(0.07, 0.6, 0.05), UIColor.cyan, 0, 1.2, 0.41))
        n.simdScale = SIMD3<Float>(repeating: 1.5)
    case .queen:
        let ice = UIColor(red: 0.6, green: 0.85, blue: 1, alpha: 1)
        body.addChildNode(part(cone(0.3, 0.9, 1.9), UIColor(red: 0.45, green: 0.7, blue: 0.95, alpha: 1), 0, 1.05, 0))
        body.addChildNode(part(box(0.55, 0.7, 0.4), ice, 0, 2.1, 0))
        body.addChildNode(part(ball(0.3), UIColor(red: 0.85, green: 0.92, blue: 1, alpha: 1), 0, 2.7, 0))
        body.addChildNode(glow(box(0.1, 0.07, 0.04), UIColor.blue, -0.1, 2.72, 0.27))
        body.addChildNode(glow(box(0.1, 0.07, 0.04), UIColor.blue, 0.1, 2.72, 0.27))
        for i in 0..<5 {
            let a = Float(i) / 5 * Float.pi - Float.pi / 2
            body.addChildNode(glow(cone(0, 0.1, 0.55), UIColor.cyan, sin(a) * 0.32, 3.1 + cos(a) * 0.1, 0))
        }
        let shards = SCNNode()
        shards.simdPosition = SIMD3<Float>(0, 1.6, 0)
        for i in 0..<6 {
            let a = Float(i) / 6 * 2 * Float.pi
            shards.addChildNode(glow(cone(0, 0.14, 0.7), UIColor(red: 0.7, green: 0.95, blue: 1, alpha: 1), cos(a) * 1.5, 0, sin(a) * 1.5))
        }
        shards.runAction(.repeatForever(.rotateBy(x: 0, y: 6.28, z: 0, duration: 5)))
        body.addChildNode(shards)
        n.simdScale = SIMD3<Float>(repeating: 1.2)
    case .lord:
        let rock = UIColor(red: 0.16, green: 0.1, blue: 0.09, alpha: 1)
        let lava = UIColor(red: 1, green: 0.45, blue: 0.1, alpha: 1)
        body.addChildNode(part(box(0.6, 0.9, 0.6), rock, -0.4, 0.45, 0))
        body.addChildNode(part(box(0.6, 0.9, 0.6), rock, 0.4, 0.45, 0))
        body.addChildNode(part(box(1.5, 1.3, 0.9), rock, 0, 1.5, 0))
        body.addChildNode(part(box(0.65, 1.3, 0.65), rock, -1.1, 1.3, 0.1))
        body.addChildNode(part(box(0.65, 1.3, 0.65), rock, 1.1, 1.3, 0.1))
        body.addChildNode(part(box(0.8, 0.7, 0.8), UIColor(red: 0.2, green: 0.12, blue: 0.1, alpha: 1), 0, 2.5, 0))
        body.addChildNode(glow(box(0.9, 0.08, 0.06), lava, 0, 1.6, 0.47))
        body.addChildNode(glow(box(0.08, 0.8, 0.06), lava, 0.2, 1.4, 0.47))
        body.addChildNode(glow(box(0.5, 0.1, 0.05), lava, 0, 2.5, 0.41))
        for s: Float in [-1, 1] {
            body.addChildNode(part(cone(0, 0.14, 0.8), UIColor.black, s * 0.4, 3.1, 0))
            body.addChildNode(glow(box(0.14, 0.4, 0.06), lava, s * 1.1, 1.2, 0.46))
        }
        let fire = SCNNode()
        fire.simdPosition = SIMD3<Float>(0, 2.9, 0)
        fire.addParticleSystem(flameSystem(lava))
        body.addChildNode(fire)
        n.simdScale = SIMD3<Float>(repeating: 1.4)
    default:
        break
    }
    return n
}

// MARK: - ダンジョン環境

extension Game {
    func buildEnv() {
        let a = Area.all[areaIdx]
        let root = scene.rootNode
        for c in root.childNodes where c !== camera { c.removeFromParentNode() }
        scene.background.contents = a.fog
        scene.fogColor = a.fog
        scene.fogStartDistance = 16
        scene.fogEndDistance = 44

        let sun = SCNNode()
        let sl = SCNLight()
        sl.type = .directional
        sl.color = a.sun
        sl.intensity = 1000
        sl.castsShadow = true
        sl.shadowRadius = 3
        sl.shadowColor = UIColor(white: 0, alpha: 0.55)
        sl.shadowMapSize = CGSize(width: 1024, height: 1024)
        sl.orthographicScale = 24
        sl.zNear = 1
        sl.zFar = 70
        sun.light = sl
        sun.simdPosition = SIMD3<Float>(5.7, 18.5, 10.4)
        sun.simdEulerAngles = SIMD3<Float>(-1.0, 0.5, 0)
        root.addChildNode(sun)

        let amb = SCNNode()
        let al = SCNLight()
        al.type = .ambient
        al.color = a.sun
        al.intensity = 380
        amb.light = al
        root.addChildNode(amb)

        let env = SCNNode()
        let ga = box(1.98, 0.4, 1.98), gb = box(1.98, 0.4, 1.98), gc = box(1.98, 0.4, 1.98)
        ga.firstMaterial?.diffuse.contents = a.floorA
        gb.firstMaterial?.diffuse.contents = a.floorB
        gc.firstMaterial?.diffuse.contents = a.floorA.withAlphaComponent(1).blended(0.12)
        let tiles = [ga, gb, gc]
        for ix in 0..<9 {
            for iz in 0..<8 {
                let g = (ix + iz) % 2 == 0 ? tiles[0] : (Int.random(in: 0..<5) == 0 ? tiles[2] : tiles[1])
                let t = SCNNode(geometry: g)
                t.simdPosition = SIMD3<Float>(Float(ix * 2 - 8), -0.2, Float(iz * 2 - 7))
                env.addChildNode(t)
            }
        }
        let wc = a.wall
        env.addChildNode(part(box(7.5, 2.8, 1), wc, -6.75, 1.4, -9))
        env.addChildNode(part(box(7.5, 2.8, 1), wc, 6.75, 1.4, -9))
        env.addChildNode(part(box(6, 3, 0.6), UIColor(white: 0.02, alpha: 1), 0, 1.5, -10.6))
        env.addChildNode(part(box(22, 0.9, 1), wc, 0, 0.45, 9))
        env.addChildNode(part(box(1, 2.8, 20), wc, -10, 1.4, 0))
        env.addChildNode(part(box(1, 2.8, 20), wc, 10, 1.4, 0))
        env.addChildNode(part(box(7.7, 0.25, 1.2), a.wall.blended(0.2), -6.75, 2.9, -9))
        env.addChildNode(part(box(7.7, 0.25, 1.2), a.wall.blended(0.2), 6.75, 2.9, -9))
        env.addChildNode(part(box(1.2, 0.25, 20.2), a.wall.blended(0.2), -10, 2.9, 0))
        env.addChildNode(part(box(1.2, 0.25, 20.2), a.wall.blended(0.2), 10, 2.9, 0))
        let cap = wc.blended(0.2)
        let dark = UIColor(white: 0.04, alpha: 1)
        env.addChildNode(part(box(70, 0.2, 60), dark, 0, -1.6, -8))
        env.addChildNode(part(box(18.4, 1.2, 16.4), wc, 0, -1.0, 0))
        for x in [Float(-9.4), 9.4] {
            for z in [Float(-8.4), -3, 2.5, 7.8] {
                env.addChildNode(part(box(1.3, 3.8, 1.3), wc, x, 1.9, z))
                env.addChildNode(part(box(1.6, 0.35, 1.6), cap, x, 3.95, z))
                env.addChildNode(part(box(1.6, 0.4, 1.6), cap, x, 0.2, z))
            }
        }
        for x in [Float(-6.75), 6.75] {
            for y in [Float(0.7), 1.5, 2.3] {
                env.addChildNode(part(box(7.5, 0.08, 0.1), dark, x, y, -8.47))
            }
        }
        for i in -4...4 {
            let x = Float(i) * 4.5
            let h: Float = i % 2 == 0 ? 8 : 5.5
            env.addChildNode(part(box(1.6, CGFloat(h), 1.6), wc, x, h / 2 - 1.5, -15))
            env.addChildNode(part(box(2.4, CGFloat(h + 3), 2.4), wc, x + 2.2, h / 2 - 1.5, -22))
        }
        decorate(env, a)
        root.addChildNode(env.flattenedClone())

        // 松明
        let spots: [(Float, Float)] = [(-9.3, -6), (9.3, -6), (-9.3, 0), (9.3, 0), (-9.3, 6), (9.3, 6)]
        for (i, s) in spots.enumerated() {
            let t = SCNNode()
            t.simdPosition = SIMD3<Float>(s.0, 0, s.1)
            t.addChildNode(part(box(0.3, 1.7, 0.3), UIColor(white: 0.15, alpha: 1), 0, 0.85, 0))
            t.addChildNode(glow(ball(0.2), a.glow, 0, 1.85, 0))
            let f = SCNNode()
            f.simdPosition = SIMD3<Float>(0, 1.95, 0)
            f.addParticleSystem(flameSystem(a.glow))
            t.addChildNode(f)
            if i < 2 {
                let l = SCNLight()
                l.type = .omni
                l.color = a.glow
                l.intensity = 500
                l.attenuationStartDistance = 1
                l.attenuationEndDistance = 12
                let ln = SCNNode()
                ln.light = l
                ln.simdPosition = SIMD3<Float>(s.0 * 0.8, 2.6, s.1)
                t.addChildNode(ln)
            }
            root.addChildNode(t)
        }

        // 北の扉
        let gt = SCNNode()
        gt.simdPosition = SIMD3<Float>(0, 0, -8.7)
        gt.addChildNode(part(box(6, 0.3, 0.5), UIColor(white: 0.12, alpha: 1), 0, 2.45, 0))
        for i in 0..<7 {
            let x = Float(i) * 0.9 - 2.7
            gt.addChildNode(part(box(0.18, 2.5, 0.18), UIColor(white: 0.18, alpha: 1), x, 1.2, 0))
            gt.addChildNode(glow(box(0.06, 0.5, 0.06), UIColor.red, x, 1.9, 0.1))
        }
        root.addChildNode(gt)
        gate = gt
        portal = nil

        // 環境パーティクル
        let ps = SCNParticleSystem()
        ps.birthRate = 16
        ps.particleLifeSpan = 8
        ps.warmupDuration = 6
        ps.particleVelocity = 0.8
        ps.particleVelocityVariation = 0.5
        ps.particleSize = 0.07
        ps.blendMode = .additive
        ps.isLightingEnabled = false
        ps.emitterShape = SCNBox(width: 20, height: 0.1, length: 18, chamferRadius: 0)
        let holder = SCNNode()
        switch a.element {
        case .ice:
            ps.particleColor = UIColor.white
            ps.emittingDirection = SCNVector3(0, -1, 0)
            holder.simdPosition = SIMD3<Float>(0, 9, 0)
        case .fire:
            ps.particleColor = UIColor(red: 1, green: 0.5, blue: 0.15, alpha: 1)
            ps.emittingDirection = SCNVector3(0, 1, 0)
            ps.acceleration = SCNVector3(0, 0.6, 0)
            holder.simdPosition = SIMD3<Float>(0, 0.3, 0)
        default:
            ps.particleColor = UIColor(red: 0.8, green: 0.7, blue: 0.5, alpha: 1)
            ps.emittingDirection = SCNVector3(0, 1, 0)
            ps.birthRate = 8
            holder.simdPosition = SIMD3<Float>(0, 1.5, 0)
        }
        holder.addParticleSystem(ps)
        root.addChildNode(holder)
    }

    func decorate(_ env: SCNNode, _ a: Area) {
        switch areaIdx {
        case 0:
            let wood = UIColor(red: 0.35, green: 0.22, blue: 0.12, alpha: 1)
            for z: Float in [-6, 0, 6] {
                for s: Float in [-9.3, 9.3] {
                    env.addChildNode(part(box(0.4, 2.8, 0.4), wood, s, 1.4, z))
                    env.addChildNode(part(box(0.5, 0.4, 3), wood, s, 2.7, z))
                }
            }
            for _ in 0..<12 {
                let r = CGFloat.random(in: 0.15...0.4)
                let rock = part(ball(r), UIColor(white: CGFloat.random(in: 0.25...0.4), alpha: 1), Float.random(in: -8.6...8.6), Float(r) * 0.4, Float.random(in: -7.5...7.5))
                rock.simdScale = SIMD3<Float>(1, 0.6, 1)
                env.addChildNode(rock)
            }
            env.addChildNode(part(box(0.2, 0.08, 14), UIColor(white: 0.2, alpha: 1), -3.5, 0.04, 0))
            env.addChildNode(part(box(0.2, 0.08, 14), UIColor(white: 0.2, alpha: 1), 3.5, 0.04, 0))
        case 1:
            for _ in 0..<9 {
                let side: Float = Bool.random() ? -1 : 1
                let x = side * Float.random(in: 8.0...9.3), z = Float.random(in: -8...8)
                for k in 0..<3 {
                    let h = CGFloat.random(in: 0.8...2.4)
                    let c = cone(0, 0.28, h)
                    let cr = glow(c, UIColor(red: 0.55, green: 0.85, blue: 1, alpha: 1), x + Float(k) * 0.35 * side, Float(h) / 2, z + Float(k) * 0.2)
                    c.firstMaterial?.transparency = 0.8
                    env.addChildNode(cr)
                }
            }
            for _ in 0..<8 {
                env.addChildNode(part(box(CGFloat.random(in: 0.6...1.6), 0.06, CGFloat.random(in: 0.6...1.6)), UIColor(white: 0.92, alpha: 1), Float.random(in: -8...8), 0.02, Float.random(in: -7...7)))
            }
        case 2:
            let lava = UIColor(red: 1, green: 0.4, blue: 0.08, alpha: 1)
            env.addChildNode(glow(box(1.4, 0.05, 15), lava, -8.2, 0.03, 0))
            env.addChildNode(glow(box(1.4, 0.05, 15), lava, 8.2, 0.03, 0))
            for _ in 0..<7 {
                let side: Float = Bool.random() ? -1 : 1
                let h = CGFloat.random(in: 1.0...2.6)
                env.addChildNode(part(cone(0, 0.3, h), UIColor(white: 0.05, alpha: 1), side * Float.random(in: 7.5...9.2), Float(h) / 2, Float.random(in: -8...8)))
            }
        case 3:
            // 毒沼：苔の塚、枯れ木、光る毒キノコ、毒だまり
            for _ in 0..<10 {
                let m = part(ball(CGFloat.random(in: 0.4...0.9)), UIColor(red: 0.2, green: 0.35, blue: 0.15, alpha: 1), Float.random(in: -9...9), 0.1, Float.random(in: -8...8))
                m.simdScale = SIMD3<Float>(1, 0.4, 1)
                env.addChildNode(m)
            }
            for _ in 0..<6 {
                let side: Float = Bool.random() ? -1 : 1
                let x = side * Float.random(in: 8.2...9.4), z = Float.random(in: -8...8)
                env.addChildNode(part(cone(0.08, 0.25, 3.2), UIColor(red: 0.25, green: 0.18, blue: 0.1, alpha: 1), x, 1.6, z))
                let br = part(box(1.2, 0.1, 0.1), UIColor(red: 0.25, green: 0.18, blue: 0.1, alpha: 1), x - side * 0.5, 2.4, z)
                br.simdEulerAngles.z = side * 0.5
                env.addChildNode(br)
            }
            for _ in 0..<9 {
                let x = Float.random(in: -9...9), z = Float.random(in: -8...8)
                env.addChildNode(part(cyl(0.05, 0.4), UIColor(white: 0.8, alpha: 1), x, 0.2, z))
                env.addChildNode(glow(ball(0.22), UIColor(red: 0.5, green: 1, blue: 0.3, alpha: 1), x, 0.45, z))
            }
            for _ in 0..<5 {
                env.addChildNode(glow(box(CGFloat.random(in: 1...2.4), 0.03, CGFloat.random(in: 1...2.4)), UIColor(red: 0.3, green: 0.6, blue: 0.2, alpha: 1), Float.random(in: -7...7), 0.02, Float.random(in: -6...6)))
            }
        case 4:
            // 雷鳴の塔：石柱、避雷針、床の魔法陣
            for z: Float in [-6, -1.5, 3, 7] {
                for s: Float in [-9.2, 9.2] {
                    env.addChildNode(part(box(0.9, 3.4, 0.9), UIColor(red: 0.25, green: 0.25, blue: 0.4, alpha: 1), s, 1.7, z))
                    env.addChildNode(glow(box(0.5, 0.15, 0.5), UIColor.yellow, s, 3.5, z))
                }
            }
            for k in 0..<3 {
                let x = Float(k) * 5 - 5
                env.addChildNode(part(box(0.06, 6, 0.06), UIColor(white: 0.7, alpha: 1), x, 3, -8.3))
                env.addChildNode(glow(ball(0.15), UIColor.yellow, x, 6.1, -8.3))
            }
            env.addChildNode(glow(SCNTorus(ringRadius: 5.5, pipeRadius: 0.04), UIColor.yellow, 0, 0.03, 0))
            env.addChildNode(glow(SCNTorus(ringRadius: 3.8, pipeRadius: 0.03), UIColor.yellow, 0, 0.03, 0))
            for i in 0..<8 {
                let t = Float(i) / 8 * 2 * Float.pi
                env.addChildNode(glow(box(0.35, 0.03, 0.35), UIColor.yellow, sin(t) * 4.6, 0.03, cos(t) * 4.6))
            }
        case 5:
            // 亡者の墓所：棺、墓石、ドクロ、青白い蝋燭
            for z: Float in [-6, -2, 2, 6] {
                for s: Float in [-8.6, 8.6] {
                    let c = part(box(1.0, 0.6, 2.2), UIColor(red: 0.2, green: 0.16, blue: 0.13, alpha: 1), s, 0.3, z)
                    c.simdEulerAngles.y = Float.random(in: -0.15...0.15)
                    env.addChildNode(c)
                }
            }
            for _ in 0..<8 {
                let g = part(box(0.6, 1.0, 0.2), UIColor(white: 0.35, alpha: 1), Float.random(in: -7...7), 0.5, Float.random(in: -7...6))
                g.simdEulerAngles.z = Float.random(in: -0.2...0.2)
                env.addChildNode(g)
            }
            for _ in 0..<8 {
                let x = Float.random(in: -8...8), z = Float.random(in: -7...7)
                env.addChildNode(part(ball(0.18), UIColor(red: 0.9, green: 0.88, blue: 0.8, alpha: 1), x, 0.15, z))
                env.addChildNode(part(ball(0.18), UIColor(red: 0.9, green: 0.88, blue: 0.8, alpha: 1), x + 0.25, 0.15, z + 0.1))
            }
            for _ in 0..<8 {
                let x = Float.random(in: -8.5...8.5), z = Float.random(in: -7.5...7.5)
                env.addChildNode(part(cyl(0.06, 0.4), UIColor(white: 0.85, alpha: 1), x, 0.2, z))
                env.addChildNode(glow(cone(0, 0.06, 0.18), UIColor(red: 0.4, green: 0.95, blue: 0.9, alpha: 1), x, 0.5, z))
            }
        default:
            // 虚空：浮遊水晶、裂け目、光球
            for _ in 0..<10 {
                let h = CGFloat.random(in: 0.8...2.2)
                let c = cone(0, 0.3, h)
                c.firstMaterial?.transparency = 0.8
                let n = glow(c, UIColor(red: 0.7, green: 0.3, blue: 1, alpha: 1), Float.random(in: -9...9), Float.random(in: 1.5...4), Float.random(in: -9...8))
                n.simdEulerAngles.x = Float.pi
                env.addChildNode(n)
            }
            for _ in 0..<5 {
                let l = glow(box(0.08, 0.03, CGFloat.random(in: 2...5)), UIColor(red: 0.8, green: 0.4, blue: 1, alpha: 1), Float.random(in: -8...8), 0.03, Float.random(in: -7...6))
                l.simdEulerAngles.y = Float.random(in: 0...3.14)
                env.addChildNode(l)
            }
            env.addChildNode(glow(SCNTorus(ringRadius: 6, pipeRadius: 0.05), UIColor(red: 0.7, green: 0.3, blue: 1, alpha: 1), 0, 0.03, 0))
            env.addChildNode(glow(SCNTorus(ringRadius: 3.2, pipeRadius: 0.04), UIColor(red: 0.7, green: 0.3, blue: 1, alpha: 1), 0, 0.03, 0))
        }
    }

    func buildPortal() {
        let a = Area.all[areaIdx]
        let n = SCNNode()
        n.simdPosition = SIMD3<Float>(0, 0.08, -7.4)
        let ring = glow(SCNTorus(ringRadius: 1.3, pipeRadius: 0.1), UIColor.white, 0, 0, 0)
        let disc = glow(cyl(1.25, 0.03), a.glow.withAlphaComponent(0.55), 0, 0, 0)
        disc.geometry?.firstMaterial?.transparency = 0.55
        n.addChildNode(ring)
        n.addChildNode(disc)
        let ps = SCNParticleSystem()
        ps.birthRate = 30
        ps.particleLifeSpan = 1.2
        ps.particleVelocity = 2
        ps.particleSize = 0.08
        ps.particleColor = UIColor.white
        ps.blendMode = .additive
        ps.isLightingEnabled = false
        ps.emitterShape = SCNCylinder(radius: 1.2, height: 0.01)
        n.addParticleSystem(ps)
        ring.runAction(.repeatForever(.sequence([.scale(to: 1.1, duration: 0.6), .scale(to: 0.95, duration: 0.6)])))
        scene.rootNode.addChildNode(n)
        portal = n
    }
}

extension UIColor {
    /// 少し明るく/暗くした色
    func blended(_ amount: CGFloat) -> UIColor {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, al: CGFloat = 0
        getRed(&r, green: &g, blue: &b, alpha: &al)
        return UIColor(red: min(1, r + amount), green: min(1, g + amount), blue: min(1, b + amount), alpha: 1)
    }
}
