import SwiftUI
import SceneKit
import simd

// MARK: - 商人・連鎖雷

extension Game {
    func addShop() {
        let n = SCNNode()
        n.addChildNode(part(box(2.8, 0.9, 1.1), UIColor.brown, 0, 0.45, 0))
        for x: Float in [-1.3, 1.3] { n.addChildNode(part(box(0.15, 2.5, 0.15), UIColor.brown, x, 1.25, -0.45)) }
        n.addChildNode(part(box(3.2, 0.15, 1.8), UIColor(red: 0.7, green: 0.15, blue: 0.2, alpha: 1), 0, 2.5, -0.2))
        for i in 0..<6 { n.addChildNode(glow(ball(0.12), UIColor(red: 1, green: 0.8, blue: 0.4, alpha: 1), Float(i) * 0.55 - 1.4, 2.35, 0.55)) }
        n.addChildNode(part(box(0.5, 0.35, 0.4), goldUI, -0.8, 1.05, 0.1))
        n.addChildNode(glow(ball(0.2), UIColor.cyan, 0.2, 1.1, 0.1))
        n.addChildNode(glow(ball(0.18), UIColor.green, 0.8, 1.1, 0.1))
        n.addChildNode(part(cone(0.2, 0.55, 1.3), UIColor(red: 0.5, green: 0.35, blue: 0.15, alpha: 1), 0, 0.65, -0.6))
        n.addChildNode(part(ball(0.32), UIColor(red: 0.9, green: 0.75, blue: 0.6, alpha: 1), 0, 1.55, -0.6))
        n.addChildNode(part(cone(0, 0.42, 0.5), UIColor(red: 0.5, green: 0.15, blue: 0.2, alpha: 1), 0, 1.95, -0.6))
        n.simdPosition = SIMD3<Float>(0, 0, -3.5)
        scene.rootNode.addChildNode(n)
        props.append(Prop(n, .merchant, 1))
    }

    func closeShop() {
        shopOpen = false
        shopCool = 4
    }

    /// 連鎖雷：hit経由なので弱点・耐性・状態異常・会心判定を受ける（再連鎖はしない）
    func chainLightning(from f: Foe, _ mult: Float) {
        let near = foes.filter { $0 !== f && $0.hp > 0 && dist2($0.pos, f.pos) < 6.5 }.sorted { dist2($0.pos, f.pos) < dist2($1.pos, f.pos) }.prefix(2)
        for t in near {
            let a = f.pos, b = t.pos
            let mid = SIMD3<Float>((a.x + b.x) / 2, 1.2, (a.z + b.z) / 2)
            let len = dist2(a, b)
            let bolt = glow(box(0.12, 0.12, CGFloat(len)), UIColor.yellow, mid.x, mid.y, mid.z)
            bolt.simdEulerAngles.y = atan2(b.x - a.x, b.z - a.z)
            scene.rootNode.addChildNode(bolt)
            bolt.runAction(.sequence([.fadeOut(duration: 0.25), .removeFromParentNode()]))
            hit(t, mult * 0.6, .bolt, false, 0, chain: false)
        }
    }

    // MARK: 新ボスのAI

    func bossNew(_ f: Foe, _ to: SIMD3<Float>, _ dist: Float, _ dt: Float, _ sp: Float) {
        let p = player.simdPosition
        let enraged = f.phase >= 2
        if f.state == 0 { f.node.simdEulerAngles.y = atan2(to.x, to.z) }
        let side = SIMD3<Float>(-to.z, 0, to.x)
        switch f.kind {
        case .broodmother:
            if f.state == 0 && dist > 4 { f.pos += to * sp * dt }
        case .stormlord:
            if f.state == 0 {
                if dist > 6 { f.pos += to * sp * dt } else if dist < 3 { f.pos -= to * sp * dt } else { f.pos += side * sp * dt * 0.7 }
            }
        case .lich:
            f.node.simdPosition.y = 0.4 + sin(time * 2) * 0.2
            if dist < 7 { f.pos -= to * sp * dt } else if dist > 11 { f.pos += to * sp * dt } else { f.pos += side * sp * dt * 0.4 }
        default:
            f.node.simdPosition.y = 0.5 + sin(time * 1.5) * 0.3
            if f.state == 0 && dist > 5 { f.pos += to * sp * dt }
        }
        if f.spiral > 0 {
            f.spiral -= dt; f.spiralT -= dt
            if f.spiralT <= 0 {
                f.spiralT = 0.09; f.spiralA += 0.5
                for k in 0..<3 {
                    let a = f.spiralA + Float(k) * 2.094
                    bullet(f.pos, SIMD3<Float>(sin(a), 0, cos(a)), 6.5, f.dmg * 0.55, UIColor.magenta)
                }
            }
        }
        if (f.kind == .stormlord || f.kind == .voidking) && f.state != 0 {
            switch f.state {
            case 1:
                f.stateT -= dt
                if f.stateT <= 0 { f.state = 2; f.stateT = 0.55; f.struck = false }
            case 2:
                f.stateT -= dt
                f.pos += f.dir * 19 * dt
                if !f.struck && dist < f.radius + 1.0 { f.struck = true; hurt(f.dmg * 1.5) }
                if f.stateT <= 0 { f.state = 3; f.stateT = 1.0 }
            default:
                f.stateT -= dt
                if f.stateT <= 0 { f.state = 0 }
            }
            return
        }
        guard f.cool <= 0 else { return }
        let k = f.pattern
        f.pattern += 1
        let mc: Float = f.phase == 3 ? 0.55 : (enraged ? 0.7 : 1)
        switch f.kind {
        case .broodmother:
            switch k % 4 {
            case 0:
                for i in 0..<(enraged ? 7 : 5) { danger(i == 0 ? p : p + rnd(5.5), 2.0, f.dmg * 0.8, time: 1.0, linger: 4, color: UIColor.green) }
                popup("毒液！", f.pos, UIColor.green, 1.4)
                f.cool = 3.0 * mc
            case 1:
                for v in 0..<(enraged ? 3 : 2) {
                    after(Float(v) * 0.5) {
                        let o = f.pos
                        self.fan(o, dirTo(o, self.player.simdPosition), 9, 1.2, 9, f.dmg * 0.6, UIColor.green)
                    }
                }
                f.cool = 3.2 * mc
            case 2:
                if foes.count < 9 { for _ in 0..<(enraged ? 3 : 2) { spawnFoe(.spider, f.pos + rnd(3)) } }
                castCircle(f.pos, UIColor.green)
                popup("子蜘蛛！", f.pos, UIColor.green, 1.3)
                f.cool = 4.0 * mc
            default:
                danger(p, 3.2, f.dmg * 1.4, time: 0.9)
                let target = p
                after(0.9) { if f.hp > 0 { f.pos = target; self.ring(target, 4, UIColor.green, 0.4); self.shake = max(self.shake, 0.4) } }
                f.cool = 3.0 * mc
            }
        case .stormlord:
            switch k % 4 {
            case 0:
                for i in 0..<(enraged ? 12 : 8) {
                    after(Float(i) * 0.12) {
                        let t = self.player.simdPosition + rnd(4.5)
                        self.danger(t, 1.6, f.dmg, time: 0.7, color: UIColor.yellow)
                        self.after(0.7) { self.pillar(t, UIColor.yellow, 10, 0.3); self.shake = max(self.shake, 0.2) }
                    }
                }
                popup("落雷！", f.pos, UIColor.yellow, 1.5)
                f.cool = 3.4 * mc
            case 1:
                f.state = 1; f.stateT = 0.8; f.dir = to
                lineTele(f.pos, to, 16, 2.6, 0.8)
                popup("突進！", f.pos, UIColor.red, 1.6)
                f.cool = 3.0 * mc
            case 2:
                radial(f.pos, enraged ? 20 : 14, 8, f.dmg * 0.6, UIColor.yellow)
                f.cool = 2.6 * mc
            default:
                for _ in 0..<6 { danger(p + rnd(7), 2.2, f.dmg * 0.9, time: 1.0, linger: 3, color: UIColor.yellow) }
                f.cool = 3.2 * mc
            }
        case .lich:
            switch k % 4 {
            case 0:
                if foes.count < 9 { for _ in 0..<2 { spawnFoe(.ghost, f.pos + rnd(3)) } }
                castCircle(f.pos, UIColor.green)
                popup("亡者召喚！", f.pos, UIColor.green, 1.4)
                f.cool = 4.0 * mc
            case 1:
                if enraged { f.spiral = 3.5; popup("呪いの螺旋！", f.pos, UIColor.magenta, 1.4) } else { radial(f.pos, 16, 7, f.dmg * 0.6, UIColor.magenta) }
                f.cool = 3.6 * mc
            case 2:
                for i in 0..<6 { danger(i == 0 ? p : p + rnd(6), 2.0, f.dmg * 0.9, time: 1.0, linger: 3, color: UIColor.green) }
                f.cool = 3.0 * mc
            default:
                fan(f.pos, to, enraged ? 13 : 9, 1.3, 9, f.dmg * 0.65, UIColor.green)
                f.cool = 2.4 * mc
            }
        default:
            switch k % 5 {
            case 0:
                for i in 0..<(enraged ? 10 : 7) {
                    after(Float(i) * 0.13) { self.danger(self.player.simdPosition + rnd(6), 2.0, f.dmg * 1.2, time: 1.1, color: UIColor.magenta) }
                }
                popup("虚空の雨！", f.pos, UIColor.magenta, 1.5)
                f.cool = 3.4 * mc
            case 1:
                radial(f.pos, 18, 7, f.dmg * 0.6, UIColor.magenta)
                if enraged { let o = f.pos; after(0.5) { self.radial(o, 18, 7, f.dmg * 0.6, UIColor.cyan, 0.17) } }
                f.cool = 3.0 * mc
            case 2:
                f.state = 1; f.stateT = 0.8; f.dir = to
                lineTele(f.pos, to, 16, 2.8, 0.8)
                f.cool = 3.0 * mc
            case 3:
                for i in 0..<3 { danger(i == 0 ? p : p + rnd(6), 3.4, f.dmg * 1.3, time: 1.2, linger: 4, color: UIColor.purple) }
                popup("黒き渦！", f.pos, UIColor.purple, 1.5)
                f.cool = 3.2 * mc
            default:
                if enraged { f.spiral = 3.5 } else { fan(f.pos, to, 11, 1.4, 9, f.dmg * 0.6, UIColor.magenta) }
                if foes.count < 8 { spawnFoe(.wisp, f.pos + rnd(3)) }
                f.cool = 3.4 * mc
            }
        }
    }

    // MARK: 通信対戦

    func attach(_ n: Net) {
        net = n
        n.onPacket = { [weak self] p in self?.recv(p) }
    }

    func challenge(norm: Bool) {
        guard let n = net, !n.connected.isEmpty, phase == .hub || (pvp && phase != .play) else { return }
        job = Job(rawValue: pro.job) ?? .sword
        stats = norm ? Stats() : pro.stats()
        let mh = norm ? job.hp * 3 : pro.maxHP(job, stats)
        n.send(Packet(t: "start", s: n.myName, a: mh, b: norm ? 1 : 0, i: job.rawValue))
        beginPvP(norm: norm)
    }

    func beginPvP(norm: Bool) {
        resetRunState()
        pvp = true; pvpNorm = norm
        net?.busy = true
        lastSeq = 0
        job = Job(rawValue: pro.job) ?? .sword
        stats = norm ? Stats() : pro.stats()
        maxHP = norm ? job.hp * 3 : pro.maxHP(job, stats)
        hp = maxHP
        shield = 0; streak = 0; guardianUsed = false
        skillCool = 0; artCool = 0; rollCool = 0; invuln = 1.5; combo = 0
        runStart = time; damageF = 0; takenF = 0; dpsLog = []; feed = []; kills = 0
        areaIdx = 2; roomNo = 0
        ghost = nil
        oppHP = 1; oppMax = 1
        phase = .play
        room = .battle; portalOpen = true; choices = []; altarOpen = false; shopOpen = false
        foes = []; zones = []; shots = []; props = []; timers = []
        stick = .zero
        buildEnv()
        spawnPlayer(SIMD3<Float>(0, 0, 6.2))
        message = ""
        showBanner("DUEL", "対戦開始！")
    }

    func setOpp(_ p: Packet) {
        oppName = p.s
        oppJob = Job(rawValue: p.i) ?? .sword
        oppMax = max(1, p.a); oppHP = oppMax
        ghost?.removeFromParentNode()
        let g = hero(oppJob)
        g.simdPosition = SIMD3<Float>(0, 0, -6)
        scene.rootNode.addChildNode(g)
        ghost = g
        ghostTarget = SIMD3<Float>(0, 0, -6)
    }

    func recv(_ p: Packet) {
        switch p.t {
        case "start":
            guard phase == .hub || (pvp && phase != .play), net?.connected.isEmpty == false else { return }
            beginPvP(norm: p.b > 0)
            setOpp(p)
            net?.send(Packet(t: "hello", s: net?.myName ?? "", a: maxHP, i: job.rawValue))
        case "hello":
            setOpp(p)
        case "pos":
            guard pvp, p.n > lastSeq else { return }
            lastSeq = p.n
            ghostTarget = clampArena(SIMD3<Float>(p.a, 0, p.b))
            ghostYaw = p.c
            if p.d != oppHP { oppHP = p.d }
        case "atk":
            let d = SIMD3<Float>(p.a, 0, p.b)
            guard pvp, ghost != nil, simd_length(d) > 0.01, simd_length(d) < 1.5 else { return }
            ghostAttack(simd_normalize(d), Job(rawValue: p.i) ?? .sword)
        case "hit":
            guard pvp, phase == .play, p.a.isFinite, p.a >= 0 else { return }
            hurt(min(p.a, maxHP * 0.8))
            hitFX(player.simdPosition, (Element(rawValue: p.i) ?? .plain).color, false)
        case "dead":
            if pvp && phase == .play { pvpEnd(true) }
        case "lost":
            if pvp && phase == .play { pvpEnd(true) }
        default: break
        }
    }

    func pvpTick(_ dt: Float) {
        sendT -= dt
        if sendT <= 0 {
            sendT = 0.066
            let p = player.simdPosition
            net?.send(Packet(t: "pos", a: p.x, b: p.z, c: player.simdEulerAngles.y, d: hp), reliable: false)
        }
        if let g = ghost {
            g.simdPosition += (ghostTarget - g.simdPosition) * min(1, dt * 14)
            g.simdEulerAngles.y = ghostYaw
            if let b = g.childNode(withName: "body", recursively: false) {
                let moving = simd_length(ghostTarget - g.simdPosition) > 0.05
                b.simdPosition.y = moving ? abs(sin(time * 13)) * 0.12 : sin(time * 2) * 0.03
            }
        }
    }

    func pvpFlow() {
        if hp <= 0 && phase == .play {
            hp = 0
            net?.send(Packet(t: "dead"))
            pvpEnd(false)
        }
    }

    func pvpEnd(_ win: Bool) {
        guard phase == .play else { return }
        if win { pro.pvpWins += 1; pro.gold += 100 } else { pro.pvpLosses += 1 }
        phase = win ? .win : .lose
        shake = 0.5
        if win { screenFlash(Color.yellow.opacity(0.3)) }
    }

    func pvpDamage(_ mult: Float, _ el: Element?) {
        guard let g = ghost, phase == .play else { return }
        let e = el ?? stats.element
        var d = power * mult * Float.random(in: 0.92...1.08)
        if e != .plain && !pvpNorm { d *= 1 + stats[.elem] / 100 }
        let cc: Float = pvpNorm ? 0.1 : 0.05 + stats[.crit] / 100
        let crit = Float.random(in: 0..<1) < cc
        if crit { d *= 1.5 + (pvpNorm ? 0 : stats[.critDmg] / 100) }
        damageF += d
        dpsLog.append((time, d))
        net?.send(Packet(t: "hit", a: d, i: e.rawValue))
        popup("\(Int(d))" + (crit ? "!" : ""), g.simdPosition, crit ? UIColor.systemYellow : UIColor.white, crit ? 1.6 : 1)
        hitFX(g.simdPosition, e == .plain ? UIColor.white : e.color, crit)
    }

    func pvpMelee(_ p: SIMD3<Float>, _ fw: SIMD3<Float>, _ reach: Float, _ cosv: Float, _ mult: Float) {
        guard let g = ghost else { return }
        let gp = g.simdPosition
        if dist2(gp, p) <= reach + 0.7 && simd_dot(dirTo(p, gp), fw) >= cosv { pvpDamage(mult, nil) }
    }

    func pvpArea(_ center: SIMD3<Float>, _ radius: Float, _ mult: Float, _ el: Element?) {
        guard let g = ghost else { return }
        if dist2(g.simdPosition, center) < radius + 0.7 { pvpDamage(mult, el) }
    }

    func pvpSkill() {
        let p = player.simdPosition
        switch job {
        case .sword: pvpArea(p, 4.6, 3.2, nil)
        case .mage: if let g = ghost { pvpArea(g.simdPosition, 4.2, 4.0, .fire) }
        case .priest: pvpArea(p, 3.8, 2.4, nil)
        case .bow: break   // 弓の五連射は矢(Shot)がupdateShotsで対戦相手に当たる
        }
    }

    func pvpArt(_ e: Element) {
        let p = player.simdPosition
        switch e {
        case .plain: pvpArea(p, 6.5, 3.0, .plain)
        case .fire: pvpArea(p, 5.8, 3.4, .fire)
        case .ice: pvpArea(p, 6.3, 2.8, .ice)
        case .bolt: if let g = ghost, dist2(g.simdPosition, p) < 12 { pvpDamage(3.4, .bolt) }
        }
    }

    func ghostAttack(_ dir: SIMD3<Float>, _ j: Job) {
        guard let g = ghost else { return }
        let gp = g.simdPosition
        if let w = g.childNode(withName: "wpn", recursively: true) {
            w.removeAllActions()
            w.simdEulerAngles = SIMD3<Float>(0, 0, 0)
            w.runAction(.sequence([.rotateBy(x: 1.3, y: 0, z: 0, duration: 0.06), .rotateBy(x: -1.3, y: 0, z: 0, duration: 0.1)]))
        }
        if j == .sword {
            let c = SCNNode()
            c.simdPosition = SIMD3<Float>(gp.x, 1.0, gp.z)
            c.simdEulerAngles.y = atan2(dir.x, dir.z) - 0.9
            c.addChildNode(crescent(2.3, 0.8, 1.15, UIColor.white))
            scene.rootNode.addChildNode(c)
            c.runAction(.sequence([.group([.rotateBy(x: 0, y: 1.8, z: 0, duration: 0.1), .fadeOut(duration: 0.2)]), .removeFromParentNode()]))
        } else {
            let col = j.color
            let n = glow(ball(j == .mage ? 0.3 : 0.2), col, gp.x + dir.x, 1.1, gp.z + dir.z)
            n.addParticleSystem(trailSystem(col))
            scene.rootNode.addChildNode(n)
            let to = gp + dir * 14
            n.runAction(.sequence([.move(to: SCNVector3(to.x, 1.1, to.z), duration: 0.6), .removeFromParentNode()]))
        }
    }
}
