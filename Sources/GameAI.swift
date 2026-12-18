import SwiftUI
import SceneKit
import simd

// MARK: - 敵AI・衝突・危険範囲

extension Game {
    func updateFoes(_ dt: Float) {
        tickArtifacts(dt)
        let p = player.simdPosition
        for f in foes {
            if f.hp <= 0 { continue }
            if netGuest {
                if f.flash > 0 { f.flash -= dt; if f.flash <= 0 { setFlash(f.node, nil) } }
                if let t = f.tgt {
                    let d = t - f.pos
                    f.pos += d * min(1, dt * 9)
                    if simd_length(d) > 0.05 { f.dir = simd_normalize(d); f.node.simdEulerAngles.y = atan2(f.dir.x, f.dir.z) }
                }
                f.node.simdPosition = f.pos
                continue
            }
            if f.spawnT > 0 { f.spawnT -= dt; continue }
            if f.flash > 0 { f.flash -= dt; if f.flash <= 0 { setFlash(f.node, nil) } }
            if f.burn > 0 {
                f.burn -= dt; f.burnT -= dt
                if f.burnT <= 0 { f.burnT = 0.5; dot(f) }
            }
            if f.slow > 0 { f.slow -= dt }
            if f.mod == 3 && f.hp < f.full {
                f.hp = min(f.full, f.hp + f.full * 0.02 * dt)
                if !f.boss { f.fill.simdScale.x = max(0.001, min(1, f.hp / f.full)) }
            }
            if f.stun > 0 { f.stun -= dt; continue }
            if simd_length(f.knock) > 0.05 {
                f.pos += f.knock * dt
                f.knock *= max(0, 1 - 9 * dt)
            } else {
                f.knock = SIMD3<Float>(0, 0, 0)
            }
            f.pos = clampArena(f.pos)
            let to = dirTo(f.pos, p)
            let dist = dist2(f.pos, p)
            f.cool -= dt
            let sp = f.speed * (f.slow > 0 ? 0.45 : 1)
            let side = SIMD3<Float>(-to.z, 0, to.x)
            switch f.kind {
            case .slime, .mini:
                f.node.simdEulerAngles.y = atan2(to.x, to.z)
                if dist > f.radius + 0.9 {
                    f.pos += to * sp * dt
                } else if f.cool <= 0 {
                    f.cool = 1.3
                    hurt(f.dmg)
                }
            case .archer:
                f.node.simdEulerAngles.y = atan2(to.x, to.z)
                if dist < 5 { f.pos -= to * sp * dt } else if dist > 9 { f.pos += to * sp * dt } else { f.pos += side * sp * dt * (f.angle > 3.14 ? 0.4 : -0.4) }
                if f.cool <= 0 && dist < 14 {
                    f.cool = f.elite ? 1.8 : 2.5
                    let n = areaIdx == 0 ? 1 : 3
                    fan(f.pos, to, f.elite ? n + 2 : n, 0.5, 11, f.dmg, UIColor.orange)
                }
            case .charger:
                switch f.state {
                case 0:
                    f.node.simdEulerAngles.y = atan2(to.x, to.z)
                    if dist > 2 { f.pos += to * sp * dt }
                    if f.cool <= 0 && dist < 10 {
                        f.state = 1; f.stateT = 0.85; f.dir = to
                        lineTele(f.pos, to, 10, 1.5, 0.85)
                        popup("!", f.pos, UIColor.red, 1.6)
                    }
                case 1:
                    f.stateT -= dt
                    if f.stateT <= 0 { f.state = 2; f.stateT = 0.5; f.struck = false }
                case 2:
                    f.stateT -= dt
                    f.pos += f.dir * 15 * dt
                    if !f.struck && dist < f.radius + 1.0 { f.struck = true; hurt(f.dmg * 1.2) }
                    if f.stateT <= 0 { f.state = 3; f.stateT = 1.0; popup("隙！", f.pos, UIColor.systemYellow, 1.0) }
                default:
                    f.stateT -= dt
                    if f.stateT <= 0 { f.state = 0; f.cool = 2.2 }
                }
            case .bat:
                f.node.simdPosition.y = 1.4 + sin(time * 5 + f.angle) * 0.25
                if f.state == 0 {
                    f.angle += dt * 1.6
                    let target = p + SIMD3<Float>(cos(f.angle), 0, sin(f.angle)) * 3.6
                    f.pos += dirTo(f.pos, target) * sp * dt
                    f.node.simdEulerAngles.y = atan2(to.x, to.z)
                    if f.cool <= 0 { f.state = 2; f.stateT = 0.5; f.dir = to; f.struck = false }
                } else {
                    f.stateT -= dt
                    f.pos += f.dir * 13 * dt
                    if !f.struck && dist < f.radius + 0.9 { f.struck = true; hurt(f.dmg) }
                    if f.stateT <= 0 { f.state = 0; f.cool = 2.2 }
                }
            case .mage:
                f.node.simdEulerAngles.y = atan2(to.x, to.z)
                if dist < 6 { f.pos -= to * sp * dt } else if dist > 10 { f.pos += to * sp * dt }
                if f.cool <= 0 && dist < 15 {
                    f.cool = f.elite ? 2.6 : 3.4
                    let n = f.elite ? 5 : 3
                    for i in 0..<n { danger(i == 0 ? p : p + rnd(3), 1.8, f.dmg, time: 1.1) }
                    popup("詠唱", f.pos, UIColor.magenta, 1.0)
                }
            case .knight:
                if f.state == 0 {
                    f.node.simdEulerAngles.y = atan2(to.x, to.z)
                    if dist > f.radius + 1.7 { f.pos += to * sp * dt } else if f.cool <= 0 {
                        f.state = 1; f.stateT = 0.7
                        danger(f.pos + to * 0.8, 2.6, f.dmg, time: 0.7)
                    }
                } else {
                    f.stateT -= dt
                    if f.stateT <= 0 { f.state = 0; f.cool = 1.8 }
                }
            case .spider:
                f.node.simdEulerAngles.y = atan2(to.x, to.z)
                if dist < 4 { f.pos -= to * sp * dt } else if dist > 8 { f.pos += to * sp * dt } else { f.pos += side * sp * dt * (f.angle > 3.14 ? 0.6 : -0.6) }
                if f.cool <= 0 && dist < 12 {
                    f.cool = f.elite ? 2.4 : 3.2
                    bullet(f.pos, to, 9, f.dmg, UIColor.green)
                    danger(p, 1.7, f.dmg * 0.5, time: 0.9, linger: 3, color: UIColor.green)
                }
            case .bomber:
                f.node.simdEulerAngles.y = atan2(to.x, to.z)
                if f.state == 0 {
                    f.pos += to * sp * dt
                    if dist < 1.8 {
                        f.state = 1; f.stateT = 0.5
                        danger(f.pos, 3.2, f.dmg, time: 0.5, color: UIColor.orange)
                        popup("!", f.pos, UIColor.red, 1.6)
                    }
                } else {
                    f.stateT -= dt
                    if f.stateT <= 0 {
                        spark(f.pos + SIMD3<Float>(0, 0.8, 0), UIColor.orange, 24, 0.2, 7)
                        f.noLoot = true
                        f.hp = 0
                    }
                }
            case .ghost:
                if f.state == 0 {
                    f.node.simdEulerAngles.y = atan2(to.x, to.z)
                    if dist > 3 { f.pos += to * sp * dt }
                    if f.cool <= 0 {
                        f.state = 1; f.stateT = 0.8; f.phased = true
                        f.node.opacity = 0.15
                    }
                } else {
                    f.stateT -= dt
                    if f.stateT <= 0 {
                        f.pos = clampArena(p - fwd() * 2.5)
                        f.phased = false
                        f.node.opacity = 1
                        f.state = 0
                        f.cool = 3.2
                        danger(p, 1.8, f.dmg, time: 0.9, color: UIColor.cyan)
                    }
                }
            case .summoner:
                f.node.simdEulerAngles.y = atan2(to.x, to.z)
                if dist < 7 { f.pos -= to * sp * dt } else if dist > 11 { f.pos += to * sp * dt }
                if f.cool <= 0 {
                    f.cool = f.elite ? 4.5 : 6
                    if foes.count < 10 {
                        for _ in 0..<2 { spawnFoe(.mini, f.pos + rnd(2)) }
                        popup("召喚！", f.pos, UIColor.magenta, 1.2)
                        castCircle(f.pos, UIColor.magenta)
                    } else {
                        fan(f.pos, to, 3, 0.5, 9, f.dmg, UIColor.magenta)
                    }
                }
            case .golem:
                if f.state == 0 {
                    f.node.simdEulerAngles.y = atan2(to.x, to.z)
                    if dist > f.radius + 2 {
                        f.pos += to * sp * dt
                    } else if f.cool <= 0 {
                        f.state = 1; f.stateT = 0.9
                        danger(f.pos, 3.6, f.dmg, time: 0.9)
                    }
                } else {
                    f.stateT -= dt
                    if f.stateT <= 0 { f.state = 0; f.cool = 2.2; shake = max(shake, 0.2) }
                }
            case .wisp:
                f.node.simdPosition.y = 1.0 + sin(time * 3 + f.angle) * 0.2
                f.angle += dt * 0.9
                let target = p + SIMD3<Float>(cos(f.angle), 0, sin(f.angle)) * 6
                f.pos += dirTo(f.pos, target) * sp * dt
                if f.cool <= 0 && dist < 13 {
                    f.cool = f.elite ? 1.3 : 1.9
                    let el = Area.of(areaIdx).element
                    bullet(f.pos, to, 10, f.dmg, el == .plain ? UIColor.magenta : el.color)
                }
            case .warden, .queen, .lord, .broodmother, .stormlord, .lich, .voidking:
                bossAI(f, to, dist, dt, sp)
            }
        }
    }

    /// 簡易円衝突（敵同士・敵とプレイヤーの重なり解消）
    func separate() {
        let p = player.simdPosition
        let list = foes.filter { $0.hp > 0 && $0.spawnT <= 0 }
        for i in 0..<list.count {
            let a = list[i]
            let flying = a.kind == .bat || a.kind == .ghost || a.kind == .wisp
            if !flying && a.state != 2 {
                let d = dist2(a.pos, p)
                let minD = a.radius + 0.45
                if d < minD && d > 0.001 && !pvp { a.pos += dirTo(p, a.pos) * (minD - d) * 0.5 }
            }
            if i + 1 >= list.count { continue }
            for j in (i + 1)..<list.count {
                let b = list[j]
                let d = dist2(a.pos, b.pos)
                let minD = (a.radius + b.radius) * 0.8
                if d < minD && d > 0.001 {
                    let push = dirTo(b.pos, a.pos) * (minD - d) * 0.5
                    if !a.boss { a.pos += push }
                    if !b.boss { b.pos -= push }
                }
            }
        }
    }

    func bossAI(_ f: Foe, _ to: SIMD3<Float>, _ dist: Float, _ dt: Float, _ sp: Float) {
        if f.kind.isNewBoss { bossNew(f, to, dist, dt, sp); return }
        let p = player.simdPosition
        let enraged = f.phase >= 2
        if f.state == 0 { f.node.simdEulerAngles.y = atan2(to.x, to.z) }
        switch f.kind {
        case .warden:
            if dist > 3.8 { f.pos += to * sp * dt }
        case .queen:
            f.node.simdPosition.y = 0.5 + sin(time * 2) * 0.2
            let side = SIMD3<Float>(-to.z, 0, to.x)
            if dist < 6 { f.pos -= to * sp * dt } else if dist > 10 { f.pos += to * sp * dt } else { f.pos += side * sp * dt * 0.5 }
        case .lord:
            if f.state == 0 && dist > 3.8 { f.pos += to * sp * dt }
        default: break
        }
        if f.spiral > 0 {
            f.spiral -= dt; f.spiralT -= dt
            if f.spiralT <= 0 {
                f.spiralT = 0.1; f.spiralA += 0.55
                for k in 0..<2 {
                    let a = f.spiralA + Float(k) * Float.pi
                    bullet(f.pos, SIMD3<Float>(sin(a), 0, cos(a)), 6.5, f.dmg * 0.6, UIColor.cyan)
                }
            }
        }
        if f.kind == .lord && f.state != 0 {
            switch f.state {
            case 1:
                f.stateT -= dt
                if f.stateT <= 0 { f.state = 2; f.stateT = 0.6; f.struck = false }
            case 2:
                f.stateT -= dt
                f.pos += f.dir * 17 * dt
                if !f.struck && dist < f.radius + 1.0 { f.struck = true; hurt(f.dmg * 1.5) }
                if f.stateT <= 0 { f.state = 3; f.stateT = 1.1 }
            default:
                f.stateT -= dt
                if f.stateT <= 0 { f.state = 0 }
            }
            return
        }
        guard f.cool <= 0 else { return }
        let k = f.pattern
        f.pattern += 1
        let mc: Float = f.phase == 3 ? 0.55 : (enraged ? 0.72 : 1)
        switch f.kind {
        case .warden:
            switch k % 3 {
            case 0:
                danger(f.pos, 6.0, f.dmg * 1.6, time: 1.2)
                popup("地割れ！", f.pos, UIColor.orange, 1.4)
                if enraged {
                    let o = f.pos
                    after(1.2) { self.radial(o, 10, 7, f.dmg * 0.6, UIColor.orange) }
                }
                f.cool = 2.8 * mc
            case 1:
                let n = enraged ? 8 : 5
                for i in 0..<n { danger(i == 0 ? p : p + rnd(5), 1.9, f.dmg * 1.1, time: 1.0 + Float(i) * 0.1) }
                popup("落石！", f.pos, UIColor.orange, 1.4)
                f.cool = 2.6 * mc
            default:
                radial(f.pos, enraged ? 18 : 12, 7, f.dmg * 0.7, UIColor.systemTeal)
                f.cool = 2.4 * mc
            }
        case .queen:
            switch k % 4 {
            case 0:
                let volleys = enraged ? 3 : 2
                for v in 0..<volleys {
                    after(Float(v) * 0.55) {
                        let o = f.pos
                        self.fan(o, dirTo(o, self.player.simdPosition), 7, 0.9, 9, f.dmg * 0.7, UIColor.cyan)
                    }
                }
                f.cool = 3.0 * mc
            case 1:
                let n = enraged ? 10 : 6
                for i in 0..<n {
                    after(Float(i) * 0.12) {
                        self.danger(self.player.simdPosition + rnd(3.2), 1.5, f.dmg, time: 0.9, color: UIColor.cyan)
                    }
                }
                popup("氷柱！", f.pos, UIColor.cyan, 1.4)
                f.cool = 3.2 * mc
            case 2:
                spark(f.pos + SIMD3<Float>(0, 1, 0), UIColor.cyan, 20, 0.16, 5)
                f.pos = SIMD3<Float>(Float.random(in: -7...7), 0, Float.random(in: -7...(-1)))
                spark(f.pos + SIMD3<Float>(0, 1, 0), UIColor.cyan, 20, 0.16, 5)
                after(0.25) {
                    let o = f.pos
                    self.fan(o, dirTo(o, self.player.simdPosition), 5, 0.6, 10, f.dmg * 0.8, UIColor.cyan)
                }
                f.cool = 2.0 * mc
            default:
                if enraged {
                    f.spiral = 3.2
                    popup("螺旋弾！", f.pos, UIColor.cyan, 1.4)
                } else {
                    radial(f.pos, 14, 7, f.dmg * 0.7, UIColor.cyan)
                }
                f.cool = 3.6 * mc
            }
        case .lord:
            switch k % 4 {
            case 0:
                for i in 0..<5 { danger(i == 0 ? p : p + rnd(5.5), 2.3, f.dmg * 0.9, time: 1.1, linger: 4, color: UIColor.orange) }
                popup("溶岩！", f.pos, UIColor.orange, 1.4)
                f.cool = 3.0 * mc
            case 1:
                f.state = 1; f.stateT = 0.9; f.dir = to
                lineTele(f.pos, to, 14, 2.8, 0.9)
                popup("突進！", f.pos, UIColor.red, 1.6)
                f.cool = 3.2 * mc
            case 2:
                let n = enraged ? 11 : 7
                for i in 0..<n {
                    after(Float(i) * 0.14) {
                        self.danger(self.player.simdPosition + rnd(6), 2.0, f.dmg * 1.2, time: 1.2, color: UIColor.orange)
                    }
                }
                popup("隕石！", f.pos, UIColor.orange, 1.4)
                f.cool = 3.4 * mc
            default:
                radial(f.pos, 16, 7, f.dmg * 0.7, UIColor.orange)
                if enraged {
                    let o = f.pos
                    after(0.6) { self.radial(o, 16, 7, f.dmg * 0.7, UIColor.orange, 0.2) }
                }
                f.cool = 3.0 * mc
            }
        default: break
        }
    }

    func updateZones(_ dt: Float) {
        var keep: [Zone] = []
        let p = player.simdPosition
        for z in zones {
            if !z.fired {
                z.time -= dt
                if z.time <= 0 {
                    z.fired = true
                    if dist2(p, z.at) < z.radius + 0.2 { hurt(z.damage) }
                    spark(z.at + SIMD3<Float>(0, 0.4, 0), UIColor.orange, 14, 0.15, 4)
                    shake = max(shake, 0.12)
                    z.node.childNodes.forEach { $0.removeFromParentNode() }
                    if z.linger > 0 {
                        let g = SCNCylinder(radius: CGFloat(z.radius), height: 0.03)
                        g.firstMaterial?.diffuse.contents = UIColor(red: 1, green: 0.35, blue: 0.05, alpha: 0.75)
                        g.firstMaterial?.lightingModel = .constant
                        z.node.addChildNode(SCNNode(geometry: g))
                    } else {
                        z.node.removeFromParentNode()
                        continue
                    }
                }
                keep.append(z)
            } else {
                z.linger -= dt; z.tick -= dt
                if z.tick <= 0 {
                    z.tick = 0.5
                    if dist2(p, z.at) < z.radius { hurt(z.damage * 0.3) }
                }
                if z.linger <= 0 {
                    z.node.runAction(.sequence([.fadeOut(duration: 0.3), .removeFromParentNode()]))
                } else {
                    keep.append(z)
                }
            }
        }
        zones = keep
    }
}
