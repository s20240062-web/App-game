import SwiftUI
import SceneKit
import simd

// MARK: - 探索物・報酬・謎解き・進行管理

extension Game {
    func hitProps(_ c: SIMD3<Float>, _ r: Float) {
        for pr in props where !pr.used && (pr.kind == .barrel || pr.kind == .vein) {
            if dist2(pr.node.simdPosition, c) < r {
                pr.hp -= 1
                pr.node.runAction(.sequence([.moveBy(x: 0.1, y: 0, z: 0, duration: 0.04), .moveBy(x: -0.1, y: 0, z: 0, duration: 0.04)]))
                spark(pr.node.simdPosition + SIMD3<Float>(0, 0.8, 0), pr.kind == .vein ? UIColor.yellow : UIColor.brown, 6, 0.1, 3)
                if pr.hp <= 0 { breakProp(pr) }
            }
        }
    }

    func breakProp(_ pr: Prop) {
        pr.used = true
        let a = Area.of(areaIdx)
        let dr = min(2.0, 1 + stats[.drop] / 100)
        let pos = pr.node.simdPosition
        dropOrigin = pos
        defer { dropOrigin = nil }
        pr.node.runAction(.sequence([.group([.scale(to: 0.1, duration: 0.2), .fadeOut(duration: 0.2)]), .removeFromParentNode()]))
        spark(pos + SIMD3<Float>(0, 0.6, 0), UIColor.orange, 12, 0.14, 4)
        if pr.kind == .barrel {
            if Int.random(in: 0..<10) < 7 { addGold(Int(Float.random(in: 5...15) * (1 + Float(areaIdx)))) }
            if Float.random(in: 0..<1) < 0.25 * dr, let m = a.mobMats.randomElement() { give(m, 1) }
            if Int.random(in: 0..<100) < 6 { pro.potions += 1; feedAdd("🧪 回復薬を拾った", .green) }
        } else {
            give(a.ore, Int(Float(Int.random(in: 2...4)) * dr))
            addGold(Int.random(in: 4...12))
            if Float.random(in: 0..<1) < 0.08 * dr { give(.core, 1) }
            if room == .mine && !ambushed {
                ambushed = true
                say("掘る音に魔物が寄ってきた！")
                let n = 2 + areaIdx / 2
                for _ in 0..<n { spawnFoe(a.pool[Int.random(in: 0..<a.pool.count)], spawnPos(5)) }
            }
        }
    }

    func updateProps() {
        let p = player.simdPosition
        var onPad = -1
        for pr in props where !pr.used {
            let d = dist2(pr.node.simdPosition, p)
            switch pr.kind {
            case .chest:
                if d < 1.5 { openChest(pr) }
            case .spring:
                if d < 1.7 {
                    pr.used = true
                    heal(maxHP * 0.6)
                    ring(pr.node.simdPosition, 2, UIColor.cyan, 0.6)
                    say("泉の力でHPが回復した")
                }
            case .altar:
                if d < 1.8 {
                    pr.used = true
                    altarOpen = true
                    attacking = false
                }
            case .merchant:
                if d < 2.4 && !shopOpen && shopCool <= 0 {
                    shopOpen = true
                    attacking = false
                    stick = .zero
                }
            case .pad:
                if d < 1.0 { onPad = pr.tag }
            default: break
            }
        }
        if props.contains(where: { $0.kind == .pad }) {
            if onPad != padLatch {
                padLatch = onPad
                if onPad >= 0 { stepPad(onPad) }
            }
        }
    }

    func openChest(_ pr: Prop) {
        pr.used = true
        let a = Area.of(areaIdx)
        let dr = min(2.0, 1 + stats[.drop] / 100)
        let pos = pr.node.simdPosition
        if pr.node.name == "mimic" {
            say("ミミックだ！")
            pr.node.removeFromParentNode()
            spark(pos + SIMD3<Float>(0, 0.6, 0), UIColor.red, 20, 0.16, 5)
            spawnFoe(.charger, pos, elite: true)
            return
        }
        let golden = pr.node.name == "golden"
        let puzzle = pr.node.name == "puzzle"
        dropOrigin = pos
        defer { dropOrigin = nil }
        pr.node.childNode(withName: "lid", recursively: false)?.runAction(.rotateBy(x: -1.8, y: 0, z: 0, duration: 0.3))
        spark(pos + SIMD3<Float>(0, 0.8, 0), UIColor.yellow, 16, 0.14, 4)
        let big = golden || puzzle
        addGold(Int(Float.random(in: 40...90) * (1 + Float(areaIdx)) * (big ? 2 : 1) * (1 + Float(depth) * 0.3)))
        give(a.ore, Int(Float(Int.random(in: 2...4) + (big ? 3 : 0)) * dr))
        if let m = a.mobMats.randomElement() { give(m, Int.random(in: 1...3)) }
        let lv = a.recLv + roomNo + depth * 12
        if golden { give(.core, 1); dropGear([0, 20, 45, 30, 5], level: lv); dropUnique(3) }
        else if puzzle { give(.essence, 1); give(.core, 1); dropGear([0, 10, 40, 38, 12], level: lv); dropUnique(2) }
        else if Int.random(in: 0..<100) < 25 { dropGear([45, 35, 15, 5, 0], level: lv) }
    }

    // MARK: 報酬

    /// 倍率計算までは従来どおり。dropOrigin があれば床に落とし、拾ったときに加算する
    func addGold(_ n0: Int) {
        let n = Int(Float(n0) * (1 + stats[.gold] / 100 + (stats.has(.greed) ? 0.3 : 0)) * artGoldMul())
        guard n > 0 else { return }
        if let o = dropOrigin {
            spawnDrop(.coin(n), from: o)
            if Float.random(in: 0..<1) < (job == .bow ? 0.3 : 0.1) { spawnDrop(.arrows(Int.random(in: 2...4)), from: o) }
            if Float.random(in: 0..<1) < 0.015 { spawnChest(0, at: o) }
            return
        }
        collectCoin(n)
    }

    func collectCoin(_ n: Int) {
        pro.gold += n; runGold += n
        feedAdd("🪙 +\(n)", Color.yellow)
    }

    func give(_ m: Mat, _ n: Int) {
        guard n > 0 else { return }
        var got = [0, 0, 0]
        for _ in 0..<n {
            let x = Float.random(in: 0..<1)
            let top = min(0.15, 0.03 + Float(depth) * 0.01), mid = min(0.4, 0.15 + Float(depth) * 0.03)
            got[x < top ? 2 : x < top + mid ? 1 : 0] += 1
        }
        for q in 0...2 where got[q] > 0 {
            if let o = dropOrigin { spawnDrop(.mat(m, q, got[q]), from: o) } else { collectMat(m, q, got[q], quiet: false) }
        }
    }

    func collectMat(_ m: Mat, _ q: Int, _ n: Int, quiet: Bool) {
        pro.add(m, n, grade: q)
        if !quiet {
            showGot(icon: matIcon(m), name: gradeName(q) + m.name, sub: q == 0 ? "素材" : "\(gradeName(q))素材", color: gradeColor(q), n: n, rare: q == 2)
        }
        runMats[m, default: 0] += n
        feedAdd("\(m.icon) \(m.name) ×\(n)")
    }

    func dropGear(_ w: [Float], level: Int = 0) {
        let slot = Slot.allCases[Int.random(in: 0..<Slot.allCases.count)]
        let el = Element.allCases[Int.random(in: 0..<Element.allCases.count)]
        var g = Gear.make(slot, tier: areaIdx, rarity: Gear.rollRarity(Gear.shifted(w, level: level)), element: el)
        g.iv = Int.random(in: 0...100)
        if g.slot == .weapon && g.wtype == nil { g.wtype = Gear.randomType() }
        if let o = dropOrigin { spawnDrop(.gear(g), from: o); return }
        collectGear(g, quiet: false, announce: true)
    }

    func collectGear(_ g: Gear, quiet: Bool, announce: Bool) {
        if let d = g.def { collectUnique(g, d, quiet: quiet, announce: announce); return }
        pro.addGear(g)
        runGear.append(g)
        if !quiet {
            showGot(icon: gearIconName(uid: g.uid, slot: g.slot.rawValue, tier: g.tier, element: g.element.rawValue), name: g.name, sub: "\(g.rarityName)　\(g.slot.name)　個体値\(g.ivRank)", color: g.color, n: 1, rare: g.rarity >= 3, gear: true)
            popup("装備入手！", player.simdPosition, g.uiColor, 1.3)
        }
        feedAdd("［\(g.slot.name)］\(g.name)【\(g.rarityName)】入手！", g.color)
        if announce && g.rarity >= 4 {
            showBanner("★ \(g.rarityName) ★", g.name)
            pillar(player.simdPosition, g.uiColor, 12, 0.9)
            screenFlash(Color(g.uiColor).opacity(0.3))
        }
    }

    /// ダンジョン限定の激レア。source: 0 守護者 / 1 精鋭 / 2 謎の間 / 3 宝箱
    func dropUnique(_ source: Int) {
        for d in UniqueDef.all where d.area == areaIdx && d.source == source {
            var rate = d.rate * (1 + 0.5 * Float(depth)) * (stats.has(.lucky) ? 1.5 : 1)
            if source == 0 && pro.pity >= 9 { rate = 1 }
            if Float.random(in: 0..<1) < rate {
                grantUnique(d)
                if source == 0 { pro.pity = 0 }
                return
            }
        }
        if source == 0 { pro.pity += 1 }
    }

    func grantUnique(_ d: UniqueDef) {
        var g = Gear.unique(d)
        g.iv = Int.random(in: 0...100)
        if let o = dropOrigin { spawnDrop(.gear(g), from: o); return }
        collectUnique(g, d, quiet: false, announce: true)
    }

    func collectUnique(_ g: Gear, _ d: UniqueDef, quiet: Bool, announce: Bool) {
        let first = !pro.uniques.contains(d.id)
        pro.addGear(g)
        if first { pro.uniques.append(d.id) } else { pro.souls += 10 }
        runGear.append(g)
        if !quiet {
            showGot(icon: gearIconName(uid: g.uid, slot: g.slot.rawValue, tier: g.tier, element: g.element.rawValue), name: g.name, sub: "\(g.rarityName)　\(g.slot.name)　個体値\(g.ivRank)", color: g.color, n: 1, rare: g.rarity >= 3, gear: true)
            say("【\(d.name)】を手に入れた！ \(first ? "（初入手！）" : "（所持済み：魂片+10）")")
        }
        feedAdd("💎 \(d.name)", g.color)
        if announce { uniqueFX(d) }
    }

    func uniqueFX(_ d: UniqueDef) {
        let p = player.simdPosition
        showBanner("★ 神話級 ★", d.name)
        screenFlash(Color.pink.opacity(0.45))
        hitStop = 0.2
        shake = 0.9
        pillar(p, UIColor.systemPink, 14, 1.2)
        for i in 1...4 { after(Float(i) * 0.2) { self.ring(self.player.simdPosition, 2 + Float(i) * 1.5, UIColor.systemPink, 0.6) } }
        spark(p + SIMD3<Float>(0, 1, 0), UIColor.systemPink, 60, 0.25, 10)
        thud.impactOccurred()
    }

    func gainXP(_ base: Int) {
        let n = Int(Float(base) * (1 + stats[.exp] / 100 + (stats.has(.scholar) ? 0.25 : 0)))
        runXP += n
        var p = pro
        p.xp += n
        var up = 0
        while p.level < Progress.maxLevel && p.xp >= p.xpNeed {
            p.xp -= p.xpNeed; p.level += 1; p.points += 2; up += 1; Sound.shared.play(.level)
        }
        if p.level >= Progress.maxLevel { p.xp = min(p.xp, p.xpNeed) }
        pro = p
        if up > 0 {
            runLv += up
            refreshStats()
            hp = min(maxHP, hp + maxHP * 0.3)
            popup("LEVEL UP!", player.simdPosition, UIColor.systemYellow, 1.8)
            levelFX()
            say("レベル \(pro.level) ！ 能力ポイント +\(up * 2)")
            feedAdd("⭐ Lv\(pro.level) 能力ポイント+\(up * 2)", Color.yellow)
        }
    }

    func kill(_ f: Foe) {
        let p = f.pos
        if f.noLoot { f.node.removeFromParentNode(); return }
        dropOrigin = p
        defer { dropOrigin = nil }
        deathFX(f)
        f.node.removeFromParentNode()
        kills += 1
        streak += 1; streakT = 4
        pro.record(f.kind, level: f.level)
        if stats.has(.vamp) { heal(maxHP * 0.04) }
        if stats.has(.reap) { reapStacks = min(30, reapStacks + 1) }
        if stats.has(.flow) { skillCool -= 1; artCool -= 1 }
        if stats.has(.burst) {
            ring(p, 2.5, UIColor.orange, 0.3)
            for o in foes where o !== f && o.hp > 0 && dist2(o.pos, p) < 2.5 + o.radius { hit(o, 1.2, nil, false, 2, chain: false) }
        }
        // 敵レベルに応じて経験値・お金・ドロップの質が変わる
        let diff = max(0.25, min(1.8, 1 + Float(f.level - pro.level) * 0.03))
        let xp = Float(f.kind.xp) * (1 + Float(f.level) * 0.1) * diff * (f.elite ? 3 : 1)
        gainXP(Int(xp))
        let dr = min(2.0, 1 + stats[.drop] / 100)
        let a = Area.of(areaIdx)
        if let m = f.kind.drop, !f.boss {
            let chance: Float = (f.kind == .mage || f.kind == .golem) ? 0.3 : 0.55
            if Float.random(in: 0..<1) < chance * dr { give(m, f.elite ? 3 : 1) }
        }
        if f.kind != .mini && !f.boss && Float.random(in: 0..<1) < 0.18 * dr { give(a.ore, 1) }
        let gv = Float.random(in: 3...8) * (1 + Float(f.level) * 0.07) * (f.elite ? 3 : 1)
        if f.kind != .mini { addGold(Int(gv)) }
        if f.elite {
            let s = 1 + areaIdx / 2 + depth
            pro.souls += s
            feedAdd("👁️ 魂片 +\(s)", Color.purple)
            dropGear([10, 40, 35, 13, 2], level: f.level)
            dropUnique(1)
        } else if !f.boss && Float.random(in: 0..<1) < 0.03 * dr * (stats.has(.lucky) ? 2 : 1) {
            dropGear([60, 32, 7, 1, 0], level: f.level)
        }
        if f.kind == .slime {
            for _ in 0..<2 { spawnFoe(.mini, p + rnd(1.2)) }
        }
        if f.boss { bossDown(f) }
    }

    func bossDown(_ f: Foe) {
        guard !bossDone else { return }
        bossDone = true
        bossFrac = 0
        give(.essence, 1 + (depth >= 2 ? 1 : 0))
        give(.core, 2)
        spawnDrop(.artifact(rollArtifact(rarity: min(3, 1 + depth / 2 + (Float.random(in: 0..<1) < 0.25 ? 1 : 0)), area: areaIdx)), from: f.pos)   // ボス撃破で確定
        let cn = depth >= 1 && Float.random(in: 0..<1) < 0.25 ? 2 : 1
        spawnDrop(.core(areaIdx, cn), from: dropOrigin ?? f.pos)
        addGold(Int(200 * Float(areaIdx + 1) * (1 + Float(depth) * 0.3)))
        let s = 6 + areaIdx * 3 + depth * 2
        pro.souls += s
        feedAdd("👁️ 魂片 +\(s)", Color.purple)
        dropGear([0, 10, 45, 35, 10], level: f.level)
        if depth >= 1 { dropGear([0, 20, 45, 28, 7], level: f.level) }
        dropUnique(0)
        pro.cleared = max(pro.cleared, areaIdx + 1)
        pro.clears += 1
        if areaIdx == Area.all.count - 1 && depth >= pro.depth && pro.depth < 99 {
            pro.depth += 1
            feedAdd("🔓 \(pro.depth + 1)周目が解放された！", Color.yellow)
            showBanner("周回解放！", "\(pro.depth + 1)周目：敵Lv+12・報酬アップ")
        }
        // 残敵・危険範囲・弾・予約済みの攻撃を完全に除去
        for o in foes where o !== f { o.node.removeFromParentNode() }
        foes = foes.filter { $0 === f }
        zones.forEach { $0.node.removeFromParentNode() }
        zones = []
        shots.forEach { $0.node.removeFromParentNode() }
        shots = []
        timers = []
        invuln = max(invuln, 3)
        shake = 0.8
        say("守護者を討ち取った！")
        pro.save()
        after(2.0) {
            if self.phase == .play && self.bossDone {
                self.winPending = true
                self.winWait = 0
                self.say("ドロップを拾おう！ 拾い終えると探索結果へ進みます")
            }
        }
    }

    // MARK: 謎解き（毎回ランダム・失敗しても進行不能にならない）

    func addPad(_ tag: Int, _ color: UIColor, _ pos: SIMD3<Float>, _ label: String?) {
        let n = SCNNode()
        n.simdPosition = pos
        n.addChildNode(part(cyl(1.0, 0.12), UIColor(white: 0.18, alpha: 1), 0, 0.06, 0))
        let lamp = glow(cyl(0.85, 0.05), color, 0, 0.14, 0)
        lamp.name = "lamp"
        lamp.opacity = 0.4
        n.addChildNode(lamp)
        if let l = label {
            let t = SCNText(string: l, extrusionDepth: 0)
            t.font = UIFont.boldSystemFont(ofSize: 10)
            t.flatness = 0.3
            t.firstMaterial?.diffuse.contents = UIColor.white
            t.firstMaterial?.lightingModel = .constant
            let tn = SCNNode(geometry: t)
            let (mn, mx) = tn.boundingBox
            tn.pivot = SCNMatrix4MakeTranslation((mx.x + mn.x) / 2, (mx.y + mn.y) / 2, 0)
            tn.simdScale = SIMD3<Float>(repeating: 0.16)
            tn.simdPosition = SIMD3<Float>(0, 1.5, 0)
            tn.constraints = [SCNBillboardConstraint()]
            n.addChildNode(tn)
        }
        scene.rootNode.addChildNode(n)
        props.append(Prop(n, .pad, 1, tag: tag))
    }

    func lamp(_ tag: Int) -> SCNNode? {
        props.first { $0.kind == .pad && $0.tag == tag }?.node.childNode(withName: "lamp", recursively: false)
    }

    func dimAll() {
        for pr in props where pr.kind == .pad { pr.node.childNode(withName: "lamp", recursively: false)?.opacity = 0.4 }
    }

    func flashPad(_ tag: Int, keep: Bool) {
        guard let l = lamp(tag) else { return }
        l.removeAllActions()
        l.opacity = 1
        if keep {
            l.runAction(.sequence([.scale(to: 1.25, duration: 0.1), .scale(to: 1, duration: 0.1)]))
        } else {
            l.runAction(.sequence([.scale(to: 1.25, duration: 0.1), .scale(to: 1, duration: 0.1), .wait(duration: 0.35), .fadeOpacity(to: 0.4, duration: 0.2)]))
        }
        if let pr = props.first(where: { $0.kind == .pad && $0.tag == tag }) {
            ring(pr.node.simdPosition, 1.2, UIColor.white, 0.35)
            spark(pr.node.simdPosition + SIMD3<Float>(0, 0.5, 0), UIColor.white, 8, 0.1, 3)
        }
    }

    func setupPuzzle() {
        puzzleKind = Int.random(in: 0..<3)
        puzzleProgress = 0; puzzleSolved = false; puzzleInput = true; padLatch = -1
        let cols: [UIColor] = [UIColor.systemRed, UIColor.systemBlue, UIColor.systemGreen, UIColor.systemYellow]
        let names = ["赤", "青", "緑", "黄"]
        let len = min(5, 3 + (depth >= 2 ? 1 : 0))
        let xs: [Float] = [-6, -2, 2, 6]
        switch puzzleKind {
        case 0:
            for i in 0..<4 { addPad(i, cols[i], SIMD3<Float>(xs[i], 0, -1), names[i]) }
            puzzleOrder = Array([0, 1, 2, 3].shuffled().prefix(len))
            puzzleHint = "🧩 色の床を順に踏め：" + puzzleOrder.map { names[$0] }.joined(separator: " → ")
        case 1:
            var spots: [SIMD3<Float>] = []
            var guardCount = 0
            while spots.count < 5 && guardCount < 200 {
                guardCount += 1
                let c = SIMD3<Float>(Float.random(in: -7...7), 0, Float.random(in: -6...2))
                if spots.allSatisfy({ dist2($0, c) > 3 }) { spots.append(c) }
            }
            while spots.count < 5 { spots.append(SIMD3<Float>(Float(spots.count) * 3 - 6, 0, -2)) }
            for i in 0..<5 { addPad(i, UIColor.systemOrange, spots[i], "\(i + 1)") }
            puzzleOrder = [0, 1, 2, 3, 4]
            puzzleHint = "🧩 数字の床を 1 → 5 の順に踏め"
        default:
            for i in 0..<4 { addPad(i, cols[i], SIMD3<Float>(xs[i], 0, -1), nil) }
            addPad(99, UIColor.white, SIMD3<Float>(0, 0, -5), "👁")
            puzzleOrder = (0..<len).map { _ in Int.random(in: 0..<4) }
            puzzleInput = false
            puzzleHint = "👁 よく見て覚えろ…"
            after(1.5) { self.playDemo() }
        }
    }

    func playDemo() {
        guard !puzzleSolved else { return }
        puzzleInput = false
        puzzleProgress = 0
        puzzleHint = "👁 よく見て覚えろ…"
        for (i, t) in puzzleOrder.enumerated() {
            after(0.6 + Float(i) * 0.8) { self.flashPad(t, keep: false) }
        }
        after(0.8 + Float(puzzleOrder.count) * 0.8) {
            self.puzzleInput = true
            self.puzzleHint = "🧩 同じ順に踏め（中央の👁でもう一度見られる）"
        }
    }

    func stepPad(_ tag: Int) {
        guard !puzzleSolved else { return }
        if puzzleKind == 2 && tag == 99 {
            if puzzleInput { playDemo() }
            return
        }
        guard tag < 99, puzzleProgress < puzzleOrder.count else { return }
        if puzzleKind == 2 && !puzzleInput { return }
        let at = props.first(where: { $0.kind == .pad && $0.tag == tag })?.node.simdPosition ?? player.simdPosition
        if tag == puzzleOrder[puzzleProgress] {
            puzzleProgress += 1
            flashPad(tag, keep: puzzleKind != 2)
            popup("○", at, UIColor.green, 1.4)
            if puzzleProgress >= puzzleOrder.count {
                solvePuzzle()
            } else {
                say("その調子！ あと\(puzzleOrder.count - puzzleProgress)つ")
            }
        } else {
            puzzleProgress = 0
            popup("×", at, UIColor.red, 1.4)
            dimAll()
            say("違う！ もう一度やり直し（ヒントは画面上部に出ています）")
            if puzzleKind == 2 {
                puzzleInput = false
                after(1.2) { self.playDemo() }
            }
        }
    }

    func solvePuzzle() {
        puzzleSolved = true
        puzzleHint = ""
        pro.puzzles += 1
        blessed = true
        shortcut = true
        showBanner("謎解き成功！", "宝箱出現・近道の鍵・加護（与ダメ+15%）")
        say("宝箱が現れた！ 次の部屋選択で近道（1部屋スキップ）できる")
        screenFlash(Color.green.opacity(0.25))
        shake = 0.5
        for pr in props where pr.kind == .pad {
            ring(pr.node.simdPosition, 1.6, UIColor.green, 0.6)
            pr.node.childNode(withName: "lamp", recursively: false)?.opacity = 1
        }
        let c = chestNode(golden: true)
        c.name = "puzzle"
        c.simdPosition = SIMD3<Float>(0, 0, 2.5)
        scene.rootNode.addChildNode(c)
        pillar(c.simdPosition, UIColor.yellow, 8, 0.8)
        props.append(Prop(c, .chest, 1))
    }

    // MARK: 進行管理

    func checkFlow() {
        if pvp { pvpFlow(); return }
        let dead = foes.filter { $0.hp <= 0 }
        if !dead.isEmpty {
            for f in dead { kill(f) }
            foes.removeAll { $0.hp <= 0 }
        }
        if hp <= 0 {
            if bossDone {
                hp = 1; invuln = 3          // ボスと相打ちでも勝利扱い
            } else {
                hp = 0
                flushDrops()
                if pro.bestDPS < bestDPS { pro.bestDPS = bestDPS }
                pro.save()
                phase = .lose
                return
            }
        }
        if netGuest { return }   // 部屋の進行・扉・波はホストが決める
        if (room == .battle || room == .elite) && foes.isEmpty && !portalOpen && !spawning {
            if room == .battle && wave + 1 < waves {
                wave += 1
                spawning = true
                after(0.9) {
                    self.spawning = false
                    self.spawnWave()
                }
            } else {
                openPortal()
                say("扉が開いた！ 奥の光へ進もう")
            }
        }
        if portalOpen, let pt = portal, choices.isEmpty, room != .boss {
            if dist2(player.simdPosition, pt.simdPosition) < 1.6 { showChoices() }
        }
    }

    func refreshHUD(_ dt: Float) {
        hudT -= dt
        guard hudT <= 0 else { return }
        hudT = 0.1
        let cut = time - 5
        dpsLog.removeAll { $0.0 < cut }
        let span = max(1, min(5, time - runStart))
        var sum: Float = 0
        for e in dpsLog { sum += e.1 }
        let v = Int(sum / span)
        if v != dps { dps = v }
        if v > bestDPS { bestDPS = v }
        let dm = Int(damageF)
        if dm != runDamage { runDamage = dm }
        if let b = foes.first(where: { $0.boss && $0.hp > 0 }) {
            let fr = max(0, min(1, b.hp / b.full))
            if abs(fr - bossFrac) > 0.001 { bossFrac = fr }
            bossNow = max(0, b.hp); bossMax = b.full
            if bossWeak != b.frail { bossWeak = b.frail }
        } else if bossFrac != 0 {
            bossFrac = 0
        }
        radar = foes.filter { $0.hp > 0 }.map { CGPoint(x: CGFloat($0.pos.x), y: CGFloat($0.pos.z)) }
        radarMe = CGPoint(x: CGFloat(player.simdPosition.x), y: CGFloat(player.simdPosition.z))
        let cs = max(0, min(1, skillCool / (8 * cdrMult)))
        let ca = max(0, min(1, artCool / (12 * cdrMult)))
        let cr = max(0, min(1, rollCool / 0.85))
        if abs(cs - cdSkill) > 0.01 { cdSkill = cs }
        if abs(ca - cdArt) > 0.01 { cdArt = ca }
        if abs(cr - cdRoll) > 0.01 { cdRoll = cr }
        if let first = feed.first, time - first.t > 5 { feed.removeAll { time - $0.t > 5 } }
    }
}

struct GotItem: Identifiable {
    let id = UUID()
    let icon: String
    let name: String
    let sub: String
    let color: Color
    var n: Int
    let rare: Bool
    var gear = false
    var stamp = 0
}

extension Game {
    /// 画面中央寄りに大きく出す。同じ素材はまとめて数を足す
    func showGot(icon: String, name: String, sub: String, color: Color, n: Int, rare: Bool, gear: Bool = false) {
        var item = GotItem(icon: icon, name: name, sub: sub, color: color, n: n, rare: rare, gear: gear)
        if !gear, let i = got.firstIndex(where: { $0.name == name }) {
            item.n += got[i].n
            got.remove(at: i)
        }
        got.append(item)
        if got.count > 3 { got.removeFirst() }
        if rare { Sound.shared.play(.level) }
        let id = item.id
        Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: rare ? 3_500_000_000 : 2_000_000_000)
            self?.got.removeAll { $0.id == id }
        }
    }
}

func gradeName(_ q: Int) -> String { ["", "上質な", "極上の"][q] }
func gradeColor(_ q: Int) -> Color { [Color.white, Color.cyan, Color.orange][q] }
func coreName(_ area: Int) -> String { "\(Area.all[area].boss.name)の王核" }

// MARK: - 床ドロップ（倒した敵・壊した物から飛び出して床に落ちる。近づいて拾う）

enum DropPayload {
    case coin(Int)
    case mat(Mat, Int, Int)     // 素材・品質(0〜2)・個数
    case core(Int, Int)         // 守護者の王核（エリア・個数）
    case gear(Gear)
    case arrows(Int)
    case artifact(ArtifactItem)
}

final class Drop {
    let id = UUID()
    let node: SCNNode
    let payload: DropPayload
    var age: Float = 0
    let landT: Float = 0.6
    var collecting = false
    init(node: SCNNode, payload: DropPayload) { self.node = node; self.payload = payload }
}

/// 近くのドロップを知らせるカード用の情報
struct DropInfo: Equatable {
    var id: UUID
    var iconSet: Int            // 0 装備アイコン / 1 汎用アイコン
    var icon: String
    var name: String
    var sub: String
    var detail: String
    var color: Color
    var rarity: Int
    var pickable: Bool
}

extension Game {
    func spawnDrop(_ pl: DropPayload, from o: SIMD3<Float>) {
        let (node, tint) = makeDropNode(pl)
        // 他のドロップと重ならない着地点
        var land = clampArena(o + rnd(2.2))
        for _ in 0..<10 {
            let a = Float.random(in: 0..<(2 * Float.pi))
            let r = Float.random(in: 0.9...2.5)
            let cand = clampArena(SIMD3<Float>(o.x + cos(a) * r, 0, o.z + sin(a) * r))
            if drops.allSatisfy({ dist2($0.node.simdPosition, cand) > 0.95 }) { land = cand; break }
        }
        land.y = 0
        let landPos = land
        let start = SIMD3<Float>(o.x, 0.9, o.z)
        let endYaw = Float.random(in: -0.5...0.5)
        let h = Float.random(in: 1.4...2.2)
        let dur: Double = 0.6
        node.simdPosition = start
        scene.rootNode.addChildNode(node)
        node.runAction(.customAction(duration: dur) { n, t in
            let k = Float(t / CGFloat(dur))
            n.simdPosition = SIMD3<Float>(start.x + (landPos.x - start.x) * k,
                                          start.y * (1 - k) + 4 * h * k * (1 - k),
                                          start.z + (landPos.z - start.z) * k)
            n.simdEulerAngles.y = endYaw + (1 - k) * 9
            if k >= 0.999 { n.simdPosition = landPos; n.simdEulerAngles.y = endYaw }
        })
        after(Float(dur)) { self.spark(landPos + SIMD3<Float>(0, 0.15, 0), tint, 8, 0.1, 2) }
        drops.append(Drop(node: node, payload: pl))
        announceDrop(pl, at: landPos)
    }

    /// 高レアのドロップは落ちた瞬間に派手に知らせる
    func announceDrop(_ pl: DropPayload, at p: SIMD3<Float>) {
        switch pl {
        case .gear(let g):
            if let d = g.def {
                uniqueFX(d)
                say("【\(d.name)】がドロップした！ 近づいて拾おう")
            } else if g.rarity >= 4 {
                showBanner("★ \(g.rarityName) ★", g.name)
                pillar(p, g.uiColor, 12, 0.9)
                screenFlash(Color(g.uiColor).opacity(0.3))
            }
        case .core:
            pillar(p, UIColor.systemPink, 10, 0.9)
            Sound.shared.play(.level)
        default:
            break
        }
    }

    /// 床に置く見た目：ドット絵を一定の厚みで重ね、床に転がっているように見せる
    func makeDropNode(_ pl: DropPayload) -> (SCNNode, UIColor) {
        var tex: UIImage?
        var size: CGFloat = 0.9
        var tint = UIColor.white
        var layers = 7
        var beam: CGFloat = 0
        var sparkle = false
        switch pl {
        case .coin:
            tex = dropUIImage(.coins); size = 0.62; tint = UIColor.systemYellow; layers = 4
        case .mat(let m, let q, _):
            tex = IconUIImage(matIcon(m)); size = 0.72; layers = 5
            tint = [UIColor.white, UIColor.cyan, UIColor.orange][min(max(q, 0), 2)]
            beam = q == 2 ? 2.2 : q == 1 ? 1.3 : 0
            sparkle = q == 2
        case .artifact(let a):
            let base = dropUIImage(artifactDropKind(rarity: a.rarity)), ic = artifactUIImage(a.k)
            tex = UIGraphicsImageRenderer(size: CGSize(width: 64, height: 64)).image { _ in
                base?.draw(in: CGRect(x: 0, y: 0, width: 64, height: 64))
                ic?.draw(in: CGRect(x: 14, y: 2, width: 36, height: 36))
            }
            size = 1.15; tint = a.uiColor; layers = 3
            beam = [1.2, 1.8, 2.8, 4.2][a.rarity]; sparkle = a.rarity >= 2
        case .arrows:
            tex = dropUIImage(.arrows); size = 0.7; tint = UIColor.brown; layers = 4
        case .core:
            tex = IconUIImage("gem"); size = 0.95; tint = UIColor.systemPink; layers = 6; beam = 3.4; sparkle = true
        case .gear(let g):
            tex = GearIconUIImage(gearIconName(uid: g.uid, slot: g.slot.rawValue, tier: g.tier, element: g.element.rawValue))
            size = 1.0; tint = g.uiColor
            beam = [0, 0, 1.6, 2.4, 3.2, 4.2][min(g.rarity, 5)]
            sparkle = g.rarity >= 3
            if g.uid != nil { beam = 5; sparkle = true }
        }
        let n = SCNNode()
        // 影
        let sh = cyl(size * 0.5, 0.005)
        sh.firstMaterial?.diffuse.contents = UIColor.black
        sh.firstMaterial?.lightingModel = .constant
        let shn = SCNNode(geometry: sh)
        shn.opacity = 0.4
        shn.simdPosition = SIMD3<Float>(0, 0.012, 0)
        n.addChildNode(shn)
        // 厚み（下の層ほど暗くして立体感を出す）
        let step: Float = 0.017
        for i in 0..<layers {
            let plane = SCNPlane(width: size, height: size)
            let m = SCNMaterial()
            m.diffuse.contents = tex
            m.diffuse.magnificationFilter = .nearest
            m.lightingModel = .constant
            m.isDoubleSided = false
            let shade = CGFloat(0.25 + 0.75 * Float(i) / Float(max(1, layers - 1)))
            m.multiply.contents = UIColor(white: shade, alpha: 1)
            plane.firstMaterial = m
            let ln = SCNNode(geometry: plane)
            ln.simdEulerAngles = SIMD3<Float>(-Float.pi / 2, 0, 0)
            ln.simdPosition = SIMD3<Float>(0, 0.035 + Float(i) * step, 0)
            n.addChildNode(ln)
        }
        // 足元のレア度リング
        let ring = glow(SCNTorus(ringRadius: size * 0.62, pipeRadius: 0.016), tint, 0, 0.03, 0)
        ring.runAction(.repeatForever(.sequence([.scale(to: 1.15, duration: 0.8), .scale(to: 0.95, duration: 0.8)])))
        n.addChildNode(ring)
        if beam > 0 {
            let b = glow(cyl(0.1, beam), tint, 0, Float(beam) / 2, 0)
            b.opacity = 0.28
            b.geometry?.firstMaterial?.blendMode = .add
            b.geometry?.firstMaterial?.writesToDepthBuffer = false
            n.addChildNode(b)
        }
        if sparkle {
            let ps = flameSystem(tint)
            ps.birthRate = 6
            n.addParticleSystem(ps)
        }
        return (n, tint)
    }

    func dropInfo(_ d: Drop, pickable: Bool) -> DropInfo? {
        switch d.payload {
        case .gear(let g):
            let name = g.def?.name ?? g.name
            return DropInfo(id: d.id, iconSet: 0,
                            icon: gearIconName(uid: g.uid, slot: g.slot.rawValue, tier: g.tier, element: g.element.rawValue),
                            name: name, sub: "\(g.rarityName)　\(g.slot.name)　Tier\(g.tier + 1)",
                            detail: g.ivText, color: g.color, rarity: g.rarity, pickable: pickable)
        case .core(let a, let n):
            return DropInfo(id: d.id, iconSet: 1, icon: "gem", name: coreName(a) + (n > 1 ? " ×\(n)" : ""),
                            sub: "ボス限定素材", detail: "", color: Color.pink, rarity: 4, pickable: false)
        case .artifact(let a):
            return DropInfo(id: d.id, iconSet: 2, icon: "\(a.kind)", name: a.def.name, sub: "\(a.rarityName)　アーティファクト",
                            detail: "個体値 \(a.iv)　" + (a.def.passive ? "パッシブ" : "CD \(String(format: "%.1f", a.cd))秒"), color: a.color, rarity: a.rarity + 1, pickable: pickable)
        default:
            return nil
        }
    }

    func updateDrops(_ dt: Float) {
        if winPending {
            winWait += dt
            if drops.isEmpty || winWait > 25 {
                winPending = false
                flushDrops()
                phase = .win
                return
            }
        }
        chests.removeAll { c in if c.room != roomNo { c.node.removeFromParentNode(); return true }; return false }
        if drops.isEmpty && chests.allSatisfy({ $0.opened }) {
            if nearDrop != nil { nearDrop = nil }
            return
        }
        let p = player.simdPosition
        var best: Drop?
        var bd: Float = 99
        for d in drops where !d.collecting {
            d.age += dt
            guard d.age >= d.landT else { continue }
            let pos = d.node.simdPosition
            let dist = dist2(pos, p)
            switch d.payload {
            case .coin, .mat, .arrows:
                // 近づくと吸い寄せられて自動回収
                if dist < 3.0 {
                    let dir = dirTo(pos, p)
                    let sp: Float = 4 + (3.0 - dist) * 5
                    var np = pos + dir * sp * dt
                    np.y = min(np.y + dt * 2.5, 0.6)
                    d.node.simdPosition = np
                    if dist < 0.8 { collect(d) }
                }
            case .core:
                if dist < 1.4 { collect(d) } else if dist < 3.4 && dist < bd { best = d; bd = dist }
            case .gear, .artifact:
                if dist < 3.4 && dist < bd { best = d; bd = dist }
            }
        }
        var info: DropInfo? = nil
        if let d = best { info = dropInfo(d, pickable: bd < 1.9) }
        if let c = chests.filter({ !$0.opened }).min(by: { dist2($0.node.simdPosition, p) < dist2($1.node.simdPosition, p) }) {
            let cd = dist2(c.node.simdPosition, p)
            if cd < 3.4 && (info == nil || cd < bd) {
                info = DropInfo(id: c.id, iconSet: 1, icon: "key", name: Chest.names[c.rarity], sub: "宝箱", detail: "近づいて拾うボタンで開封", color: Chest.colors[c.rarity], rarity: c.rarity + 1, pickable: cd < 1.9)
            }
        }
        if info != nearDrop { nearDrop = info }
    }

    /// 「拾う」ボタン：足元の装備を拾う
    func pickupNear() {
        let p = player.simdPosition
        if let c = chests.first(where: { !$0.opened && dist2($0.node.simdPosition, p) < 1.95 }) { openChest(c); return }
        var best: Drop?
        var bd: Float = 1.95
        for d in drops where !d.collecting && d.age >= d.landT {
            if d.payload.isEquip {
                let dd = dist2(d.node.simdPosition, p)
                if dd < bd { bd = dd; best = d }
            }
        }
        if let d = best { collect(d) }
    }

    func collect(_ d: Drop, quiet: Bool = false) {
        guard !d.collecting else { return }
        d.collecting = true
        drops.removeAll { $0 === d }
        let n = d.node
        if quiet {
            n.removeFromParentNode()
        } else {
            let t = player.simdPosition + SIMD3<Float>(0, 1.0, 0)
            n.runAction(.sequence([
                .group([.move(to: SCNVector3(t.x, t.y, t.z), duration: 0.2), .scale(to: 0.2, duration: 0.2)]),
                .removeFromParentNode()
            ]))
            Sound.shared.play(.button)
        }
        switch d.payload {
        case .coin(let v):
            collectCoin(v)
        case .artifact(let a):
            pro.artifacts.append(a)
            feedAdd("\(a.rarityName)の\(a.def.name)を入手", a.color)
            if a.rarity >= 2 { showBanner("\(a.rarityName)", a.def.name) }
        case .arrows(let n):
            pro.arrows += n
            feedAdd("矢 ×\(n)", Color.brown)
        case .mat(let m, let q, let c):
            collectMat(m, q, c, quiet: quiet)
        case .core(let a, let c):
            pro.cores["\(a)"] = pro.coreCount(a) + c
            if !quiet { showGot(icon: "gem", name: coreName(a), sub: "ボス限定素材", color: .pink, n: c, rare: true) }
            feedAdd("💎 \(coreName(a)) ×\(c)", Color.pink)
        case .gear(let g):
            collectGear(g, quiet: quiet, announce: false)
        }
        if drops.isEmpty && nearDrop != nil { nearDrop = nil }
    }

    /// 部屋移動・探索終了・敗北のときは、床に残ったものを自動で回収する（取り逃しでロストしない）
    func flushDrops() {
        let all = drops
        guard !all.isEmpty else { nearDrop = nil; return }
        for d in all { collect(d, quiet: true) }
        drops = []
        nearDrop = nil
        feedAdd("床に残ったドロップを回収した（\(all.count)個）", Color.gray)
    }
}

extension Game {
    /// ホストの敵一覧をゲストの画面へ反映する（個別生成はしない）
    func applyHostFoes(_ rows: [[Any]]) {
        func n(_ v: Any) -> Float { (v as? NSNumber)?.floatValue ?? 0 }
        var ids = Set<Int>()
        for r in rows where r.count >= 8 {
            let nid = Int(n(r[0])); ids.insert(nid)
            let pos = SIMD3<Float>(n(r[2]), 0, n(r[3]))
            if let f = foes.first(where: { $0.nid == nid }) {
                f.tgt = pos
                f.hp = n(r[4])
                if !f.boss { f.fill.simdScale.x = max(0.001, min(1, f.hp / f.full)) }
                if f.boss { bossNow = f.hp; bossFrac = f.hp / f.full }
            } else if let k = Kind(rawValue: (r[1] as? String) ?? "") {
                let f = spawnFoe(k, pos, elite: n(r[6]) > 0)
                f.nid = nid; f.mod = Int(n(r[7])); f.spawnT = 0; f.tgt = pos; f.hp = n(r[4])
                if k.isBoss {
                    bossName = k.name; bossLevel = f.level; bossWeak = f.frail
                    bossNow = f.hp; bossMax = f.full; bossFrac = f.hp / f.full
                    showBanner("⚠ WARNING ⚠", "\(k.name)　Lv\(f.level)")
                }
            }
        }
        for f in foes where f.nid > 0 && !ids.contains(f.nid) && f.hp > 0 { f.hp = 0 }   // ホスト側で撃破された
    }

    func hostFoeRows() -> [[Any]] {
        foes.filter { $0.hp > 0 }.map { f in
            [f.nid, f.kind.rawValue, (Double(f.pos.x) * 10).rounded() / 10, (Double(f.pos.z) * 10).rounded() / 10,
             Int(f.hp), f.level, f.elite ? 1 : 0, f.mod] as [Any]
        }
    }
}

// MARK: - 宝箱（木/鉄/金/王家）

final class Chest {
    static let names = ["木の宝箱", "鉄の宝箱", "金の宝箱", "王家の宝箱"]
    static let colors: [Color] = [Color(red: 0.7, green: 0.5, blue: 0.3), .gray, .yellow, .purple]
    static let ui: [UIColor] = [.brown, .lightGray, .systemYellow, .systemPurple]
    let id = UUID()
    let node: SCNNode
    let rarity: Int
    let room: Int
    var opened = false
    init(node: SCNNode, rarity: Int, room: Int) { self.node = node; self.rarity = rarity; self.room = room }
}

extension Game {
    /// 宝箱の配置の受け口。ダンジョン全体生成（区切りD）からも呼ぶ
    func spawnChest(_ rarity: Int, at o: SIMD3<Float>, exact: Bool = false) {
        let r = min(max(rarity, 0), 3)
        let plane = SCNPlane(width: 1.7, height: 1.7)
        plane.firstMaterial?.diffuse.contents = extraUIImage(chestAsset(rarity: r, opened: false))
        plane.firstMaterial?.lightingModel = .constant
        plane.firstMaterial?.isDoubleSided = true
        plane.firstMaterial?.diffuse.magnificationFilter = .nearest
        let n = SCNNode(geometry: plane)
        n.constraints = [SCNBillboardConstraint()]
        var pos = exact ? o : clampArena(o + rnd(1.5)); pos.y = 0.85
        n.simdPosition = pos
        scene.rootNode.addChildNode(n)
        if r >= 2 { pillar(pos, Chest.ui[r], 5, 0.5) }
        chests.append(Chest(node: n, rarity: r, room: roomNo))
        feedAdd("\(Chest.names[r])を発見！", Chest.colors[r])
    }

    func openChest(_ c: Chest) {
        guard !c.opened else { return }
        c.opened = true
        (c.node.geometry as? SCNPlane)?.firstMaterial?.diffuse.contents = extraUIImage(chestAsset(rarity: c.rarity, opened: true))
        let p = c.node.simdPosition
        let r = c.rarity
        let col = Chest.ui[r]
        ring(p, 2.5 + Float(r) * 1.5, col, 0.6)
        spark(p + SIMD3<Float>(0, 0.5, 0), col, 10 + r * 12, 0.15, 3)
        if r >= 1 { pillar(p, col, CGFloat(6 + Float(r) * 3), 0.8) }
        if r >= 2 { screenFlash(Color(col).opacity(0.3)); shake = 0.3 }
        Sound.shared.play(r >= 2 ? .level : .kill)
        showBanner(Chest.names[r], "開封！")
        let at = SIMD3<Float>(p.x, 0, p.z)
        spawnDrop(.coin(Int.random(in: 20...40) * (r + 1) * (r + 1) * (1 + depth)), from: at)
        spawnDrop(.arrows(3 + 2 * r), from: at)
        let ore = Area.all[min(areaIdx, Area.all.count - 1)].ore
        for _ in 0..<(1 + r) { spawnDrop(.mat(ore, Float.random(in: 0..<1) < 0.12 * Float(r) ? 1 : 0, Int.random(in: 2...4)), from: at) }
        if Float.random(in: 0..<1) < [0.06, 0.2, 0.45, 0.85][r] { spawnDrop(.artifact(rollArtifact(rarity: r, area: areaIdx)), from: at) }
        if Float.random(in: 0..<1) < [0.12, 0.4, 0.8, 1.0][r] {
            var g = Gear.make(Slot.allCases.randomElement() ?? .weapon, tier: areaIdx, rarity: min(4, r + 1 + (Float.random(in: 0..<1) < 0.3 ? 1 : 0)), element: Element.allCases.randomElement() ?? .plain)
            g.iv = Int.random(in: (r * 15)...100)
            if g.slot == .weapon { g.wtype = Gear.randomType() }
            spawnDrop(.gear(g), from: at)
        }
        c.node.runAction(.sequence([.wait(duration: 1.5), .fadeOut(duration: 0.5), .removeFromParentNode()]))
    }
}
