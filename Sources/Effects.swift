import SwiftUI
import SceneKit
import simd

// MARK: - 派手な演出

extension Game {
    /// 三日月形の斬撃メッシュ（+z方向へ膨らむ）
    func crescent(_ R: Float, _ w: Float, _ a: Float, _ color: UIColor) -> SCNNode {
        let segs = 16
        var verts: [SCNVector3] = []
        var idx: [Int32] = []
        for i in 0...segs {
            let t = -a + 2 * a * Float(i) / Float(segs)
            let k = cos(t / a * Float.pi / 2)
            let r2 = R - w * k
            verts.append(SCNVector3(R * sin(t), 0, R * cos(t)))
            verts.append(SCNVector3(r2 * sin(t), 0, r2 * cos(t)))
        }
        for i in 0..<segs {
            let o = Int32(i * 2)
            idx += [o, o + 1, o + 2, o + 1, o + 3, o + 2]
        }
        let g = SCNGeometry(sources: [SCNGeometrySource(vertices: verts)], elements: [SCNGeometryElement(indices: idx, primitiveType: .triangles)])
        let m = SCNMaterial()
        m.diffuse.contents = color
        m.lightingModel = .constant
        m.isDoubleSided = true
        m.blendMode = .add
        m.writesToDepthBuffer = false
        g.materials = [m]
        let n = SCNNode(geometry: g)
        n.name = "glow"
        return n
    }

    func slashFX(_ p: SIMD3<Float>, _ big: Bool) {
        let heading = player.simdEulerAngles.y
        let col = stats.element == .plain ? UIColor.white : stats.element.color
        let c = SCNNode()
        c.simdPosition = SIMD3<Float>(p.x, 1.0, p.z)
        c.simdEulerAngles.y = heading
        scene.rootNode.addChildNode(c)
        if big {
            for k in 0..<3 {
                let a = crescent(2.6 + Float(k) * 0.4, 0.9, 1.5, k == 0 ? UIColor.white : col)
                a.simdEulerAngles.y = Float(k) * 2.1
                a.opacity = 0.9
                c.addChildNode(a)
            }
            c.runAction(.sequence([.group([.rotateBy(x: 0, y: 6.28, z: 0, duration: 0.2), .fadeOut(duration: 0.26)]), .removeFromParentNode()]))
            ring(p, 3.4, col, 0.3)
        } else {
            let flip: Float = combo == 1 ? -1 : 1
            let a1 = crescent(2.3, 0.8, 1.15, UIColor.white)
            let a2 = crescent(2.7, 0.5, 1.2, col)
            c.addChildNode(a1); c.addChildNode(a2)
            c.simdEulerAngles.z = combo == 1 ? 0.5 : -0.2
            c.simdEulerAngles.y = heading - flip * 0.9
            c.runAction(.sequence([.group([.rotateBy(x: 0, y: CGFloat(flip) * 1.8, z: 0, duration: 0.1), .fadeOut(duration: 0.2)]), .removeFromParentNode()]))
        }
        let f = fwd()
        spark(p + f * 1.8 + SIMD3<Float>(0, 1, 0), col, big ? 24 : 12, 0.12, 7)
        if big { fovKick = 3; shake = max(shake, 0.25) }
    }

    func hitFX(_ at: SIMD3<Float>, _ color: UIColor, _ crit: Bool) {
        let p = SIMD3<Float>(at.x, 1.0, at.z)
        spark(p, color, crit ? 28 : 10, crit ? 0.2 : 0.12, crit ? 9 : 5)
        let star = SCNNode()
        star.simdPosition = p
        star.constraints = [SCNBillboardConstraint()]
        let n = crit ? 3 : 2
        for k in 0..<n {
            let b = glow(box(crit ? 2.8 : 1.5, 0.08, 0.02), crit ? UIColor.yellow : color, 0, 0, 0)
            b.simdEulerAngles.z = Float(k) * Float.pi / Float(n)
            star.addChildNode(b)
        }
        star.simdScale = SIMD3<Float>(repeating: 0.3)
        scene.rootNode.addChildNode(star)
        star.runAction(.sequence([.group([.scale(to: 1.2, duration: 0.14), .fadeOut(duration: 0.2)]), .removeFromParentNode()]))
        if crit {
            ring(at, 1.8, UIColor.yellow, 0.25)
            hitStop = 0.05
            fovKick = 2.5
            screenFlash(Color.yellow.opacity(0.18))
        }
    }

    func deathFX(_ f: Foe) {
        let p = f.pos
        let col = f.boss ? UIColor.orange : f.frail.color
        for _ in 0..<(f.boss ? 18 : 8) {
            let c = part(box(0.22, 0.22, 0.22), UIColor(white: CGFloat.random(in: 0.2...0.7), alpha: 1), p.x, 0.8, p.z)
            scene.rootNode.addChildNode(c)
            let dx = CGFloat(Float.random(in: -2.5...2.5)), dz = CGFloat(Float.random(in: -2.5...2.5))
            c.runAction(.sequence([
                .group([.moveBy(x: dx, y: 1.4, z: dz, duration: 0.3), .rotateBy(x: 5, y: 4, z: 3, duration: 0.5)]),
                .group([.moveBy(x: dx * 0.4, y: -1.4, z: dz * 0.4, duration: 0.25), .fadeOut(duration: 0.25)]),
                .removeFromParentNode()]))
        }
        let orb = glow(ball(0.2), col, p.x, 0.8, p.z)
        scene.rootNode.addChildNode(orb)
        orb.runAction(.sequence([.group([.moveBy(x: 0, y: 3.5, z: 0, duration: 0.9), .fadeOut(duration: 0.9)]), .removeFromParentNode()]))
        ring(p, f.boss ? 6 : 2, col, f.boss ? 0.6 : 0.3)
        if f.boss {
            for i in 1...3 { after(Float(i) * 0.25) { self.ring(p, 3 + Float(i) * 2.5, UIColor.orange, 0.5) } }
            spark(SIMD3<Float>(p.x, 1.5, p.z), UIColor.orange, 60, 0.25, 10)
            screenFlash(Color.white.opacity(0.5))
            hitStop = 0.15
            shake = 1.0
        }
    }

    func levelFX() {
        let p = player.simdPosition
        let col = UIColor.systemYellow
        let g = cyl(0.9, 14)
        g.firstMaterial?.transparency = 0.5
        let pl = glow(g, col, p.x, 7, p.z)
        scene.rootNode.addChildNode(pl)
        pl.runAction(.sequence([.group([.scale(to: 0.1, duration: 0.8), .fadeOut(duration: 0.8)]), .removeFromParentNode()]))
        for i in 0..<4 {
            let r = glow(SCNTorus(ringRadius: 1.3, pipeRadius: 0.07), col, p.x, 0.2, p.z)
            scene.rootNode.addChildNode(r)
            r.runAction(.sequence([.wait(duration: Double(i) * 0.15), .group([.moveBy(x: 0, y: 5, z: 0, duration: 0.7), .fadeOut(duration: 0.7), .scale(to: 0.4, duration: 0.7)]), .removeFromParentNode()]))
        }
        spark(p + SIMD3<Float>(0, 1, 0), col, 50, 0.2, 9)
        screenFlash(Color.yellow.opacity(0.3))
        showBanner("LEVEL UP!", "Lv \(pro.level)")
    }

    func castCircle(_ at: SIMD3<Float>, _ color: UIColor) {
        let n = SCNNode()
        n.simdPosition = SIMD3<Float>(at.x, 0.12, at.z)
        let a = glow(SCNTorus(ringRadius: 1.5, pipeRadius: 0.05), color, 0, 0, 0)
        let b = glow(SCNTorus(ringRadius: 1.0, pipeRadius: 0.04), color, 0, 0, 0)
        let rot1 = SCNNode(), rot2 = SCNNode()
        rot1.addChildNode(a); rot2.addChildNode(b)
        for i in 0..<8 {
            let t = Float(i) / 8 * 2 * Float.pi
            rot1.addChildNode(glow(box(0.25, 0.04, 0.25), color, sin(t) * 1.25, 0, cos(t) * 1.25))
        }
        rot1.runAction(.repeatForever(.rotateBy(x: 0, y: 6.28, z: 0, duration: 1.2)))
        rot2.runAction(.repeatForever(.rotateBy(x: 0, y: -6.28, z: 0, duration: 0.9)))
        n.addChildNode(rot1); n.addChildNode(rot2)
        n.simdScale = SIMD3<Float>(repeating: 0.2)
        scene.rootNode.addChildNode(n)
        n.runAction(.sequence([.scale(to: 1.2, duration: 0.15), .wait(duration: 0.3), .fadeOut(duration: 0.35), .removeFromParentNode()]))
    }

    func meteorFX(_ at: SIMD3<Float>, _ color: UIColor) {
        let m = glow(ball(0.9), color, at.x + 5, 14, at.z - 3)
        m.addParticleSystem(flameSystem(color))
        scene.rootNode.addChildNode(m)
        m.runAction(.sequence([.move(to: SCNVector3(at.x, 0.6, at.z), duration: 0.35), .removeFromParentNode()]))
        after(0.35) {
            self.ring(at, 4.2, color, 0.6)
            self.ring(at, 2.5, UIColor.white, 0.4)
            self.spark(SIMD3<Float>(at.x, 0.6, at.z), color, 50, 0.22, 9)
            self.pillar(at, color, 8, 0.5)
            self.shake = max(self.shake, 0.6)
            self.screenFlash(Color.orange.opacity(0.25))
        }
    }

    func pillar(_ at: SIMD3<Float>, _ color: UIColor, _ h: CGFloat, _ t: Double) {
        let g = cyl(0.7, h)
        g.firstMaterial?.transparency = 0.6
        let n = glow(g, color, at.x, Float(h) / 2, at.z)
        scene.rootNode.addChildNode(n)
        n.runAction(.sequence([.group([.scale(to: 0.2, duration: t), .fadeOut(duration: t)]), .removeFromParentNode()]))
    }

    func dust(_ at: SIMD3<Float>) {
        spark(SIMD3<Float>(at.x, 0.1, at.z), UIColor(white: 0.6, alpha: 1), 2, 0.12, 1.2)
    }

    func trailSystem(_ c: UIColor) -> SCNParticleSystem {
        let ps = SCNParticleSystem()
        ps.birthRate = 90
        ps.particleLifeSpan = 0.28
        ps.particleVelocity = 0.2
        ps.particleSize = 0.16
        ps.particleColor = c
        ps.blendMode = .additive
        ps.isLightingEnabled = false
        ps.isLocal = false
        return ps
    }

    func screenFlash(_ c: Color) {
        flashGen += 1
        let id = flashGen
        flashColor = c
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 90_000_000)
            if id == self.flashGen { self.flashColor = nil }
        }
    }

    func showBanner(_ t: String, _ sub: String) {
        bannerID += 1
        let id = bannerID
        banner = t; bannerSub = sub
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 2_300_000_000)
            if id == self.bannerID { self.banner = nil }
        }
    }

    func squash(_ f: Foe) {
        guard let b = f.node.childNode(withName: "body", recursively: false) else { return }
        b.removeAction(forKey: "sq")
        b.runAction(.sequence([.scale(to: 1.18, duration: 0.04), .scale(to: 0.92, duration: 0.05), .scale(to: 1, duration: 0.06)]), forKey: "sq")
    }
}

// MARK: - 新モンスターのモデル

func orbiter(_ n: SCNNode, _ y: Float, _ sec: Double) -> SCNNode {
    let h = SCNNode()
    h.simdPosition = SIMD3<Float>(0, y, 0)
    h.addChildNode(n)
    h.runAction(.repeatForever(.rotateBy(x: 0, y: 6.28, z: 0, duration: sec)))
    return h
}

func foeModel2(_ k: Kind, _ tint: UIColor) -> SCNNode {
    let n = SCNNode()
    let body = SCNNode()
    body.name = "body"
    n.addChildNode(body)
    let dark = UIColor(white: 0.12, alpha: 1)
    let bone = UIColor(red: 0.9, green: 0.88, blue: 0.8, alpha: 1)
    switch k {
    case .spider, .broodmother:
        let big = k == .broodmother
        let abd = ball(0.6)
        let ab = part(abd, tint.blended(-0.25), 0, 0.7, -0.5)
        ab.simdScale = SIMD3<Float>(1.1, 0.8, 1.4)
        body.addChildNode(ab)
        body.addChildNode(part(ball(0.4), dark, 0, 0.65, 0.5))
        for i in 0..<4 {
            let x = Float(i % 2) * 0.2 - 0.1
            body.addChildNode(glow(ball(0.06), UIColor.red, x - 0.1 + Float(i / 2) * 0.2, 0.8, 0.85))
        }
        for s: Float in [-1, 1] {
            for j in 0..<4 {
                let z = Float(j) * 0.35 - 0.2
                let leg = part(box(0.8, 0.07, 0.07), dark, s * 0.7, 0.55, z)
                leg.simdEulerAngles.z = s * -0.5
                body.addChildNode(leg)
                let low = part(box(0.07, 0.6, 0.07), dark, s * 1.05, 0.25, z)
                body.addChildNode(low)
            }
        }
        if big {
            for i in 0..<5 {
                body.addChildNode(glow(ball(0.16), tint, Float(i) * 0.3 - 0.6, 1.15, -0.5 - Float(i % 2) * 0.3))
            }
            n.simdScale = SIMD3<Float>(repeating: 2.2)
        }
        body.runAction(.repeatForever(.sequence([.moveBy(x: 0, y: 0.06, z: 0, duration: 0.2), .moveBy(x: 0, y: -0.06, z: 0, duration: 0.2)])))
    case .bomber:
        body.addChildNode(part(box(0.7, 0.8, 0.5), UIColor(red: 0.3, green: 0.5, blue: 0.2, alpha: 1), 0, 0.7, 0))
        body.addChildNode(part(box(0.2, 0.4, 0.22), dark, -0.18, 0.2, 0))
        body.addChildNode(part(box(0.2, 0.4, 0.22), dark, 0.18, 0.2, 0))
        body.addChildNode(part(box(0.62, 0.55, 0.55), UIColor(red: 0.4, green: 0.6, blue: 0.25, alpha: 1), 0, 1.4, 0))
        body.addChildNode(glow(box(0.1, 0.08, 0.04), UIColor.red, -0.14, 1.45, 0.28))
        body.addChildNode(glow(box(0.1, 0.08, 0.04), UIColor.red, 0.14, 1.45, 0.28))
        let bomb = part(ball(0.4), UIColor(white: 0.05, alpha: 1), 0, 0.9, -0.5)
        body.addChildNode(bomb)
        let fuse = glow(ball(0.08), UIColor.orange, 0, 1.4, -0.5)
        fuse.addParticleSystem(flameSystem(UIColor.orange))
        body.addChildNode(fuse)
        body.runAction(.repeatForever(.sequence([.scale(to: 1.1, duration: 0.25), .scale(to: 0.95, duration: 0.25)])))
    case .ghost:
        let g = cone(0.35, 0.7, 1.6)
        g.firstMaterial?.transparency = 0.6
        body.addChildNode(part(g, UIColor(red: 0.8, green: 0.9, blue: 1, alpha: 1), 0, 1.0, 0))
        let h = ball(0.38)
        h.firstMaterial?.transparency = 0.7
        body.addChildNode(part(h, UIColor(red: 0.85, green: 0.95, blue: 1, alpha: 1), 0, 1.95, 0))
        body.addChildNode(glow(box(0.12, 0.16, 0.04), UIColor.cyan, -0.14, 1.98, 0.33))
        body.addChildNode(glow(box(0.12, 0.16, 0.04), UIColor.cyan, 0.14, 1.98, 0.33))
        for i in 0..<5 {
            let t = Float(i) / 5 * 2 * Float.pi
            let w = cone(0, 0.12, 0.4)
            w.firstMaterial?.transparency = 0.6
            body.addChildNode(part(w, UIColor(red: 0.8, green: 0.9, blue: 1, alpha: 1), sin(t) * 0.55, 0.2, cos(t) * 0.55))
        }
        body.runAction(.repeatForever(.sequence([.moveBy(x: 0, y: 0.2, z: 0, duration: 0.8), .moveBy(x: 0, y: -0.2, z: 0, duration: 0.8)])))
    case .summoner:
        let robe = UIColor(red: 0.4, green: 0.2, blue: 0.55, alpha: 1)
        body.addChildNode(part(cone(0.22, 0.65, 1.4), robe, 0, 0.7, 0))
        body.addChildNode(part(ball(0.3), UIColor(red: 0.8, green: 0.8, blue: 0.75, alpha: 1), 0, 1.6, 0))
        body.addChildNode(part(cone(0, 0.45, 0.6), robe, 0, 2.05, 0))
        body.addChildNode(part(box(0.1, 0.08, 0.2), goldUI, 0, 1.95, 0.3))
        body.addChildNode(glow(box(0.1, 0.07, 0.04), UIColor.yellow, -0.1, 1.62, 0.27))
        body.addChildNode(glow(box(0.1, 0.07, 0.04), UIColor.yellow, 0.1, 1.62, 0.27))
        body.addChildNode(part(box(0.07, 1.8, 0.07), UIColor.brown, 0.6, 0.9, 0.2))
        body.addChildNode(glow(ball(0.2), tint, 0.6, 1.9, 0.2))
        for i in 0..<3 {
            let t = Float(i) / 3 * 2 * Float.pi
            body.addChildNode(orbiter(part(box(0.3, 0.05, 0.4), UIColor(red: 0.5, green: 0.2, blue: 0.2, alpha: 1), sin(t) * 0.9, 0, cos(t) * 0.9), 1.2, 3))
        }
    case .golem:
        let stone = UIColor(red: 0.45, green: 0.42, blue: 0.4, alpha: 1)
        body.addChildNode(part(box(0.5, 0.6, 0.5), stone, -0.3, 0.3, 0))
        body.addChildNode(part(box(0.5, 0.6, 0.5), stone, 0.3, 0.3, 0))
        body.addChildNode(part(box(1.2, 1.0, 0.8), stone, 0, 1.1, 0))
        body.addChildNode(part(box(0.5, 1.0, 0.5), stone, -0.9, 1.0, 0.1))
        body.addChildNode(part(box(0.5, 1.0, 0.5), stone, 0.9, 1.0, 0.1))
        body.addChildNode(part(box(0.55, 0.5, 0.55), stone, 0, 1.85, 0))
        body.addChildNode(glow(box(0.4, 0.07, 0.04), tint, 0, 1.88, 0.29))
        body.addChildNode(glow(box(0.5, 0.07, 0.04), tint, 0, 1.2, 0.41))
        body.addChildNode(glow(box(0.07, 0.5, 0.04), tint, 0, 1.1, 0.41))
    case .wisp:
        body.addChildNode(glow(ball(0.28), tint, 0, 1.2, 0))
        let sh = ball(0.45)
        sh.firstMaterial?.transparency = 0.35
        body.addChildNode(glow(sh, tint, 0, 1.2, 0))
        body.addChildNode(orbiter(glow(ball(0.1), UIColor.white, 0.6, 0, 0), 1.2, 1.2))
        body.addChildNode(orbiter(glow(ball(0.08), tint, -0.7, 0.2, 0), 1.2, 1.8))
        let f = SCNNode()
        f.simdPosition = SIMD3<Float>(0, 1.3, 0)
        f.addParticleSystem(flameSystem(tint))
        body.addChildNode(f)
        body.runAction(.repeatForever(.sequence([.moveBy(x: 0, y: 0.25, z: 0, duration: 0.7), .moveBy(x: 0, y: -0.25, z: 0, duration: 0.7)])))
    case .stormlord:
        let armor = UIColor(red: 0.18, green: 0.18, blue: 0.3, alpha: 1)
        body.addChildNode(part(box(0.55, 0.9, 0.5), armor, -0.35, 0.45, 0))
        body.addChildNode(part(box(0.55, 0.9, 0.5), armor, 0.35, 0.45, 0))
        body.addChildNode(part(box(1.5, 1.4, 0.8), armor, 0, 1.6, 0))
        body.addChildNode(part(box(0.6, 1.3, 0.6), armor, -1.1, 1.5, 0.1))
        body.addChildNode(part(box(0.6, 1.3, 0.6), armor, 1.1, 1.5, 0.1))
        body.addChildNode(part(box(0.8, 0.8, 0.8), UIColor(white: 0.25, alpha: 1), 0, 2.65, 0))
        body.addChildNode(glow(box(0.5, 0.08, 0.05), UIColor.yellow, 0, 2.7, 0.41))
        body.addChildNode(glow(box(1.1, 0.07, 0.05), UIColor.yellow, 0, 1.9, 0.41))
        for i in 0..<5 {
            let x = Float(i) * 0.3 - 0.6
            body.addChildNode(glow(cone(0, 0.1, 0.6 + CGFloat(i % 2) * 0.3), UIColor.yellow, x, 3.3, 0))
        }
        body.addChildNode(part(box(1.4, 1.8, 0.08), UIColor(red: 0.3, green: 0.1, blue: 0.5, alpha: 1), 0, 1.4, -0.5))
        for i in 0..<3 {
            let t = Float(i) / 3 * 2 * Float.pi
            body.addChildNode(orbiter(glow(ball(0.2), UIColor.yellow, sin(t) * 1.7, 0, cos(t) * 1.7), 1.8, 2))
        }
        n.simdScale = SIMD3<Float>(repeating: 1.4)
    case .lich:
        let robe = UIColor(red: 0.1, green: 0.2, blue: 0.22, alpha: 1)
        body.addChildNode(part(cone(0.3, 0.95, 2.0), robe, 0, 1.0, 0))
        body.addChildNode(part(box(0.7, 0.8, 0.5), robe, 0, 2.2, 0))
        body.addChildNode(part(ball(0.4), bone, 0, 2.9, 0))
        body.addChildNode(glow(box(0.14, 0.18, 0.04), UIColor.green, -0.15, 2.95, 0.34))
        body.addChildNode(glow(box(0.14, 0.18, 0.04), UIColor.green, 0.15, 2.95, 0.34))
        for i in 0..<5 {
            let t = Float(i) / 5 * Float.pi - Float.pi / 2
            body.addChildNode(glow(cone(0, 0.1, 0.5), tint, sin(t) * 0.4, 3.4, 0))
        }
        for i in 0..<4 {
            let t = Float(i) / 4 * 2 * Float.pi
            body.addChildNode(orbiter(part(ball(0.2), bone, sin(t) * 1.4, 0, cos(t) * 1.4), 1.8, 3))
        }
        body.addChildNode(part(box(0.08, 2.6, 0.08), UIColor.brown, 0.9, 1.3, 0.2))
        body.addChildNode(glow(ball(0.25), UIColor.green, 0.9, 2.7, 0.2))
        body.runAction(.repeatForever(.sequence([.moveBy(x: 0, y: 0.25, z: 0, duration: 1), .moveBy(x: 0, y: -0.25, z: 0, duration: 1)])))
        n.simdScale = SIMD3<Float>(repeating: 1.3)
    case .voidking:
        let crystal = UIColor(red: 0.25, green: 0.1, blue: 0.4, alpha: 1)
        body.addChildNode(part(cone(0, 1.1, 1.8), crystal, 0, 2.6, 0))
        let low = part(cone(1.1, 0, 1.8), crystal, 0, 0.9, 0)
        body.addChildNode(low)
        body.addChildNode(glow(ball(0.5), UIColor(red: 0.9, green: 0.4, blue: 1, alpha: 1), 0, 1.75, 0.5))
        body.addChildNode(part(ball(0.22), UIColor.black, 0, 1.75, 0.95))
        for i in 0..<6 {
            let t = Float(i) / 6 * 2 * Float.pi
            body.addChildNode(orbiter(glow(cone(0, 0.18, 0.9), tint, sin(t) * 2.0, 0, cos(t) * 2.0), 1.8, 4))
        }
        let f = SCNNode()
        f.simdPosition = SIMD3<Float>(0, 3.4, 0)
        f.addParticleSystem(flameSystem(tint))
        body.addChildNode(f)
        body.runAction(.repeatForever(.sequence([.moveBy(x: 0, y: 0.35, z: 0, duration: 1.1), .moveBy(x: 0, y: -0.35, z: 0, duration: 1.1)])))
        n.simdScale = SIMD3<Float>(repeating: 1.5)
    default: break
    }
    return n
}

// MARK: - 拠点の3Dシーン

func makeHubScene() -> (SCNScene, SCNNode) {
    let sc = SCNScene()
    sc.background.contents = UIColor(red: 0.03, green: 0.03, blue: 0.07, alpha: 1)
    sc.fogColor = UIColor(red: 0.03, green: 0.03, blue: 0.07, alpha: 1)
    sc.fogStartDistance = 14
    sc.fogEndDistance = 40
    let root = sc.rootNode
    let pivot = SCNNode()
    root.addChildNode(pivot)
    let cam = SCNNode()
    let cc = SCNCamera()
    cc.fieldOfView = 42
    cc.wantsHDR = true
    cc.bloomIntensity = 1.0
    cc.bloomThreshold = 0.7
    cc.vignettingIntensity = 0.6
    cc.vignettingPower = 1.2
    cam.camera = cc
    cam.simdPosition = SIMD3<Float>(0, 3.4, 9)
    cam.simdEulerAngles = SIMD3<Float>(-0.2, 0, 0)
    pivot.addChildNode(cam)
    pivot.runAction(.repeatForever(.sequence([.rotateBy(x: 0, y: 0.35, z: 0, duration: 9), .rotateBy(x: 0, y: -0.7, z: 0, duration: 18), .rotateBy(x: 0, y: 0.35, z: 0, duration: 9)])))

    let amb = SCNNode(); let al = SCNLight(); al.type = .ambient; al.intensity = 260; al.color = UIColor(red: 0.5, green: 0.55, blue: 0.8, alpha: 1); amb.light = al
    root.addChildNode(amb)
    let moon = SCNNode(); let ml = SCNLight(); ml.type = .directional; ml.intensity = 600; ml.color = UIColor(red: 0.7, green: 0.8, blue: 1, alpha: 1); moon.light = ml
    moon.simdEulerAngles = SIMD3<Float>(-0.9, 0.6, 0)
    root.addChildNode(moon)

    let ground = part(cyl(14, 0.5), UIColor(red: 0.14, green: 0.16, blue: 0.12, alpha: 1), 0, -0.25, 0)
    root.addChildNode(ground)
    let path = part(cyl(4.2, 0.52), UIColor(red: 0.28, green: 0.24, blue: 0.2, alpha: 1), 0, -0.25, 0)
    root.addChildNode(path)
    for i in 0..<12 {
        let t = Float(i) / 12 * 2 * Float.pi
        let s = part(box(0.7, CGFloat.random(in: 0.4...0.9), 0.7), UIColor(white: 0.3, alpha: 1), sin(t) * 4.4, 0.3, cos(t) * 4.4)
        s.simdEulerAngles.y = t
        root.addChildNode(s)
    }
    // 焚き火
    let fire = SCNNode()
    fire.simdPosition = SIMD3<Float>(0, 0, 0)
    for i in 0..<5 {
        let t = Float(i) / 5 * 2 * Float.pi
        let log = part(box(0.15, 0.15, 1.0), UIColor.brown, sin(t) * 0.35, 0.12, cos(t) * 0.35)
        log.simdEulerAngles = SIMD3<Float>(0.4, t, 0)
        fire.addChildNode(log)
    }
    let fl = SCNNode()
    fl.simdPosition = SIMD3<Float>(0, 0.4, 0)
    let fps = flameSystem(UIColor.orange)
    fps.birthRate = 60; fps.particleSize = 0.3; fps.particleVelocity = 2
    fl.addParticleSystem(fps)
    fire.addChildNode(fl)
    let flight = SCNLight(); flight.type = .omni; flight.color = UIColor.orange; flight.intensity = 1400
    flight.attenuationStartDistance = 1; flight.attenuationEndDistance = 14
    let fln = SCNNode(); fln.light = flight; fln.simdPosition = SIMD3<Float>(0, 1.5, 0)
    fln.runAction(.repeatForever(.sequence([.customAction(duration: 0.2) { n, t in n.light?.intensity = CGFloat(1200 + Int.random(in: 0...400)) }])))
    fire.addChildNode(fln)
    root.addChildNode(fire)
    // テント
    for (x, z, c) in [(-6.0 as Float, -3.0 as Float, UIColor(red: 0.5, green: 0.2, blue: 0.2, alpha: 1)), (6.5, -4.0, UIColor(red: 0.2, green: 0.3, blue: 0.5, alpha: 1)), (-3.0, -7.0, UIColor(red: 0.3, green: 0.4, blue: 0.2, alpha: 1))] {
        let t = part(cone(0, 2.2, 3.2), c, x, 1.6, z)
        t.geometry?.firstMaterial?.diffuse.contents = c
        root.addChildNode(t)
        root.addChildNode(glow(ball(0.12), UIColor.orange, x + 1.5, 1.4, z + 1.2))
    }
    // 商人の屋台
    let stall = SCNNode()
    stall.simdPosition = SIMD3<Float>(5.0, 0, 1.0)
    stall.simdEulerAngles.y = -0.7
    stall.addChildNode(part(box(2.6, 0.9, 1.0), UIColor.brown, 0, 0.45, 0))
    for x: Float in [-1.2, 1.2] { stall.addChildNode(part(box(0.15, 2.4, 0.15), UIColor.brown, x, 1.2, -0.4)) }
    stall.addChildNode(part(box(3.0, 0.15, 1.6), UIColor(red: 0.7, green: 0.15, blue: 0.2, alpha: 1), 0, 2.4, -0.2))
    for i in 0..<5 { stall.addChildNode(glow(ball(0.12), UIColor(red: 1, green: 0.8, blue: 0.4, alpha: 1), Float(i) * 0.6 - 1.2, 2.25, 0.5)) }
    stall.addChildNode(part(box(0.5, 0.35, 0.4), goldUI, -0.7, 1.05, 0.1))
    stall.addChildNode(glow(ball(0.2), UIColor.cyan, 0.2, 1.1, 0.1))
    stall.addChildNode(part(cone(0.18, 0.5, 1.2), UIColor(red: 0.5, green: 0.35, blue: 0.15, alpha: 1), 0, 0.6, -0.5))
    stall.addChildNode(part(ball(0.3), UIColor(red: 0.9, green: 0.75, blue: 0.6, alpha: 1), 0, 1.45, -0.5))
    root.addChildNode(stall)
    // 星と蛍
    let st = SCNParticleSystem()
    st.birthRate = 12; st.particleLifeSpan = 12; st.warmupDuration = 10; st.particleVelocity = 0.2
    st.particleSize = 0.12; st.particleColor = UIColor(red: 1, green: 0.95, blue: 0.7, alpha: 1)
    st.blendMode = .additive; st.isLightingEnabled = false
    st.emitterShape = SCNBox(width: 24, height: 1, length: 24, chamferRadius: 0)
    let sn = SCNNode(); sn.simdPosition = SIMD3<Float>(0, 2, 0); sn.addParticleSystem(st)
    root.addChildNode(sn)
    let holder = SCNNode()
    holder.simdPosition = SIMD3<Float>(-1.8, 0, 2.2)
    holder.simdEulerAngles.y = 0.5
    root.addChildNode(holder)
    return (sc, holder)
}

struct HubSceneView: UIViewRepresentable {
    let job: Job
    var look: HeroLook = .none
    final class Box {
        var scene: SCNScene
        var holder: SCNNode
        var last = -1
        var lastLook: HeroLook? = nil
        init() { let r = makeHubScene(); scene = r.0; holder = r.1 }
    }
    func makeCoordinator() -> Box { Box() }
    func makeUIView(context: Context) -> SCNView {
        let v = SCNView()
        v.scene = context.coordinator.scene
        v.antialiasingMode = .multisampling4X
        v.isPlaying = true
        v.backgroundColor = UIColor.black
        return v
    }
    func updateUIView(_ v: SCNView, context: Context) {
        let b = context.coordinator
        if b.last != job.rawValue || b.lastLook != look {
            b.last = job.rawValue
            b.lastLook = look
            b.holder.childNodes.forEach { $0.removeFromParentNode() }
            let h = hero(job, look: look)
            b.holder.addChildNode(h)
            if let body = h.childNode(withName: "body", recursively: false) {
                body.runAction(.repeatForever(.sequence([.moveBy(x: 0, y: 0.05, z: 0, duration: 0.9), .moveBy(x: 0, y: -0.05, z: 0, duration: 0.9)])))
            }
        }
    }
}

// MARK: - エリア選択のダンジョン3Dプレビュー

struct DungeonPreview: UIViewRepresentable {
    let area: Int
    final class Coordinator { var area = -1 }
    func makeCoordinator() -> Coordinator { Coordinator() }
    func makeUIView(context: Context) -> SCNView {
        let v = SCNView()
        v.backgroundColor = .clear
        v.antialiasingMode = .multisampling2X
        v.isUserInteractionEnabled = false
        return v
    }
    func updateUIView(_ v: SCNView, context: Context) {
        guard context.coordinator.area != area else { return }
        context.coordinator.area = area
        v.scene = Self.make(Area.all[area])
    }
    static func make(_ a: Area) -> SCNScene {
        let scene = SCNScene()
        let root = SCNNode()
        scene.rootNode.addChildNode(root)
        let rooms: [(Float, Float, Float)] = [(-5, 3, 4), (0, 0, 3.4), (4.5, -3.5, 5.4)]
        for (i, r) in rooms.enumerated() {
            let w = CGFloat(r.2)
            root.addChildNode(part(box(w, 0.5, w), i == 1 ? a.floorB : a.floorA, r.0, -0.25, r.1))
            root.addChildNode(part(box(w, 1.3, 0.3), a.wall, r.0, 0.65, r.1 - r.2 / 2))
            root.addChildNode(part(box(0.3, 0.8, w), a.wall, r.0 - r.2 / 2, 0.4, r.1))
            for dx in [-r.2 / 2, r.2 / 2] {
                root.addChildNode(part(box(0.5, 2, 0.5), a.wall.blended(0.2), r.0 + dx, 1, r.1 - r.2 / 2))
            }
        }
        for (x, z) in [(Float(-2.5), Float(1.5)), (2.1, -1.6)] {
            let bridge = part(box(1, 0.3, 3), a.floorB, x, -0.3, z)
            bridge.eulerAngles.y = .pi / 3.4
            root.addChildNode(bridge)
        }
        let spots: [(Float, Float)] = [(-5.6, 2.6), (-4.2, 3.8), (0.4, 0.2)]
        for (i, p) in spots.enumerated() where !a.pool.isEmpty {
            let m = foeModel(a.pool[i % a.pool.count], a.tint)
            m.simdPosition = SIMD3<Float>(p.0, 0, p.1)
            m.simdScale = SIMD3<Float>(repeating: 0.8)
            root.addChildNode(m)
        }
        let boss = foeModel(a.boss, a.tint)
        boss.simdPosition = SIMD3<Float>(4.5, 0, -3.5)
        root.addChildNode(boss)
        let glow = SCNNode()
        glow.light = SCNLight()
        glow.light?.type = .omni
        glow.light?.color = a.glow
        glow.light?.intensity = 900
        glow.simdPosition = SIMD3<Float>(4.5, 3, -3)
        root.addChildNode(glow)
        let sun = SCNNode()
        sun.light = SCNLight()
        sun.light?.type = .directional
        sun.light?.color = a.sun
        sun.eulerAngles = SCNVector3(-1.0, 0.5, 0)
        scene.rootNode.addChildNode(sun)
        let amb = SCNNode()
        amb.light = SCNLight()
        amb.light?.type = .ambient
        amb.light?.intensity = 450
        scene.rootNode.addChildNode(amb)
        let cam = SCNNode()
        cam.camera = SCNCamera()
        cam.camera?.fieldOfView = 40
        cam.camera?.projectionDirection = .horizontal
        cam.simdPosition = SIMD3<Float>(0, 14, 17)
        cam.eulerAngles.x = -0.69
        scene.rootNode.addChildNode(cam)
        root.runAction(.repeatForever(.sequence([.rotateTo(x: 0, y: 0.5, z: 0, duration: 4), .rotateTo(x: 0, y: -0.5, z: 0, duration: 4)])))
        return scene
    }
}
