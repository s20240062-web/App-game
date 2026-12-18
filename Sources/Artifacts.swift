import SwiftUI
import SceneKit

// MARK: - データ

struct ArtifactItem: Codable, Identifiable, Equatable {
    var id = UUID()
    var kind: Int          // ArtifactKind.rawValue
    var iv: Int            // 個体値 0〜100
    var k: ArtifactKind { ArtifactKind(rawValue: kind) ?? .spin_slash }
    var rarity: Int { iv >= 90 ? 3 : iv >= 70 ? 2 : iv >= 40 ? 1 : 0 }
    var rarityName: String { ["ノーマル", "レア", "エピック", "レジェンド"][rarity] }
    var color: Color { [Color.white, Color.cyan, Color.purple, Color.yellow][rarity] }
    var uiColor: UIColor { [UIColor.white, UIColor.cyan, UIColor.systemPurple, UIColor.systemYellow][rarity] }
    var q: Float { Float(iv) / 100 }
    var def: ArtDef { artDef(k) }
    /// 個体値が高いほどクールダウンが短い（約40%短縮まで）
    var cd: Float { def.cd * (def.fixedCD ? 1 : 1 - 0.4 * q) }
    var value: Int { 30 + iv * 3 + (rarity >= 2 ? 80 : 0) }
}

struct ArtDef { let name: String; let desc: String; let cd: Float; var passive = false; var fixedCD = false }

func artDef(_ k: ArtifactKind) -> ArtDef {
    switch k {
    case .spin_slash: return ArtDef(name: "回転斬り", desc: "周囲を薙ぎ払う。基礎攻撃力依存", cd: 9)
    case .ice_storm: return ArtDef(name: "氷嵐", desc: "周囲に吹雪。ダメージと鈍足", cd: 13)
    case .flame_pillar: return ArtDef(name: "炎の柱", desc: "敵の足元に炎柱。燃焼付き", cd: 11)
    case .lightning: return ArtDef(name: "雷落とし", desc: "近くの敵3体に落雷。気絶", cd: 11)
    case .healing_spring: return ArtDef(name: "回復の泉", desc: "HP回復。個体値で回復量UP。周囲の仲間も回復", cd: 22)
    case .shield: return ArtDef(name: "シールド", desc: "1〜2.5秒、被ダメージ70%軽減", cd: 14)
    case .vampire_fang: return ArtDef(name: "吸血の牙", desc: "10秒間、与ダメージの一部を回復", cd: 24)
    case .shadow_clone: return ArtDef(name: "影分身", desc: "8秒間、分身が敵を攻撃", cd: 26)
    case .gravity_well: return ArtDef(name: "重力井戸", desc: "敵を引き寄せ継続ダメージ。個体値で範囲拡大", cd: 18)
    case .poison_fog: return ArtDef(name: "毒霧", desc: "6秒間、周囲に毒ダメージ", cd: 20)
    case .meteor: return ArtDef(name: "隕石", desc: "少し後に大爆発", cd: 20)
    case .tornado: return ArtDef(name: "竜巻", desc: "前方へ進む竜巻", cd: 15)
    case .swift_boots: return ArtDef(name: "加速ブーツ", desc: "移動速度UP。個体値で速度とCD改善", cd: 14)
    case .ice_wall: return ArtDef(name: "氷の壁", desc: "前方の敵を凍らせ押し返す。壁は数秒で消える", cd: 16)
    case .berserker: return ArtDef(name: "狂戦士", desc: "攻撃力UP。個体値で威力と時間UP（CD固定）", cd: 35, fixedCD: true)
    case .guardian_spirit: return ArtDef(name: "守護精霊", desc: "10秒間、精霊が敵を攻撃", cd: 40)
    case .mist_hide: return ArtDef(name: "霧隠れ", desc: "透明化。2秒以内に攻撃しないと解除", cd: 18)
    case .life_seed: return ArtDef(name: "生命の種", desc: "30秒間の味方を召喚。消えてからCD", cd: 45)
    case .fortune: return ArtDef(name: "金運", desc: "装備中、コイン獲得率UP（素材は変わらない）", cd: 0, passive: true)
    case .giant: return ArtDef(name: "巨大化", desc: "8秒間、巨大化して攻撃力UP", cd: 28)
    case .warp: return ArtDef(name: "ワープ", desc: "前方へ瞬間移動", cd: 8)
    case .ghost_mantle: return ArtDef(name: "幽霊のマント", desc: "透明化＋高速移動。短時間", cd: 20)
    case .guardian_talisman: return ArtDef(name: "守護神のお札", desc: "30秒間、守護神を召喚。消えてからCD（長め）", cd: 90)
    }
}

func rollArtifact(rarity r: Int, area: Int) -> ArtifactItem {
    var pool = ArtifactKind.allCases
    if area < 2 { pool.removeAll { $0 == .ghost_mantle } }     // 序盤は入手不可
    let ranges = [0...39, 40...69, 70...89, 90...100]
    return ArtifactItem(kind: pool.randomElement()!.rawValue, iv: Int.random(in: ranges[min(max(r, 0), 3)]))
}

extension Progress {
    func artifact(_ i: Int) -> ArtifactItem? {
        guard i < artSlots.count, let id = artSlots[i] else { return nil }
        return artifacts.first { $0.id == id }
    }
    var fortuneBonus: Float { (0..<3).reduce(0) { s, i in
        if let a = artifact(i), a.k == .fortune { return s + 0.25 + 0.5 * a.q }; return s } }
    mutating func equipArtifact(_ id: UUID, slot: Int) {
        while artSlots.count < 3 { artSlots.append(nil) }
        for i in 0..<3 where artSlots[i] == id { artSlots[i] = nil }   // 1個を複数枠には入れられない
        artSlots[slot] = id
    }
    mutating func sellArtifact(_ id: UUID) {
        guard let a = artifacts.first(where: { $0.id == id }) else { return }
        gold += a.value
        artifacts.removeAll { $0.id == id }
        for i in 0..<artSlots.count where artSlots[i] == id { artSlots[i] = nil }
    }
    /// 商人に並べる用（商人の本格実装は区切りH）。購入はコインのみ
    func shopPrice(_ a: ArtifactItem) -> Int { a.value * 4 }
    mutating func buyArtifact(_ a: ArtifactItem) -> Bool {
        guard gold >= shopPrice(a) else { return false }
        gold -= shopPrice(a); artifacts.append(a); return true
    }
}

extension DropPayload { var isEquip: Bool { if case .gear = self { return true }; if case .artifact = self { return true }; return false } }

// MARK: - 効果

extension Game {
    func fxT(_ k: String) -> Float { afx[k] ?? 0 }
    func artTakenMul() -> Float { (fxT("shield") > 0 ? 0.3 : 1) * (1 - 0.03 * Float(pro.skillLv("shield_path"))) }
    func artDmgMul() -> Float { (fxT("berserk") > 0 ? afxV["berserk", default: 1] : 1) * (fxT("giant") > 0 ? 1.3 : 1) }
    func artSpeedMul() -> Float { (fxT("boots") > 0 ? afxV["boots", default: 1.4] : 1) * (fxT("ghost") > 0 ? 1.3 : 1) * (1 + 0.02 * Float(pro.skillLv("movement"))) }
    func artGoldMul() -> Float { 1 + pro.fortuneBonus }

    func tickArtifacts(_ dt: Float) {
        let rg = pro.skillLv("hp_regen")
        if rg > 0 && hp > 0 && hp < maxHP { hp = min(maxHP, hp + maxHP * 0.002 * Float(rg) * dt) }
        for i in 0..<3 where cdArtifact[i] > 0 && cdArtifact[i] < 9000 { cdArtifact[i] = max(0, cdArtifact[i] - dt) }
        for (k, v) in afx { afx[k] = v - dt < 0 ? nil : v - dt }
        for i in 0..<3 where cdArtifact[i] > 9000 && afx["lock\(i)"] == nil { cdArtifact[i] = pro.artifact(i).map { artCD($0) } ?? 0 }
        if fxT("mist") > 0 && time - lastAtkT > 2 { afx["mist"] = nil }
        player.opacity = fxT("mist") > 0 || fxT("ghost") > 0 ? 0.35 : 1
        if fxT("giant") <= 0 && player.scale.x > 1.01 { player.scale = SCNVector3(1, 1, 1) }
    }

    private func near(_ p: SIMD3<Float>, _ r: Float) -> [Foe] { foes.filter { $0.hp > 0 && dist2($0.pos, p) < r + $0.radius } }
    private func repeatFX(_ n: Int, _ every: Float, _ f: @escaping (Int) -> Void) {
        for i in 0..<n { after(Float(i) * every) { if self.phase == .play { f(i) } } }
    }
    private func ally(_ c: UIColor, _ s: CGFloat, _ life: Float) -> SCNNode {
        let n = SCNNode(geometry: SCNSphere(radius: s))
        n.geometry?.firstMaterial?.diffuse.contents = c
        n.geometry?.firstMaterial?.emission.contents = c
        n.simdPosition = player.simdPosition + SIMD3<Float>(1.2, 1.2, 0)
        scene.rootNode.addChildNode(n)
        n.runAction(.sequence([.wait(duration: Double(life)), .fadeOut(duration: 0.4), .removeFromParentNode()]))
        return n
    }

    func useArtifact(_ i: Int) {
        guard phase == .play, i < 3, cdArtifact[i] <= 0, let a = pro.artifact(i), !a.def.passive else { return }
        let q = a.q, p = player.simdPosition, fw = fwd()
        var lock = false
        Sound.shared.play(.level)
        switch a.k {
        case .spin_slash:
            slashFX(p, true)
            for f in near(p, 4.2) { hit(f, 1.6 + 0.9 * q, nil, false, 3) }
        case .ice_storm:
            ring(p, 6, UIColor.cyan, 0.8); spark(p + SIMD3<Float>(0, 1, 0), UIColor.cyan, 30, 0.2, 5)
            for f in near(p, 7) { hit(f, 0.9 + 0.6 * q, nil, false, 1); f.slow = 3 + 2 * q }
        case .flame_pillar:
            for f in foes.filter({ $0.hp > 0 }).sorted(by: { dist2($0.pos, p) < dist2($1.pos, p) }).prefix(3) {
                let at = f.pos; pillar(at, UIColor.orange, 8, 0.9)
                after(0.5) { for e in self.near(at, 2.6) { self.hit(e, 2.0 + 1.2 * q, nil, false, 2); e.burn = 3 } }
            }
        case .lightning:
            for f in foes.filter({ $0.hp > 0 && dist2($0.pos, p) < 14 }).shuffled().prefix(3) {
                pillar(f.pos, UIColor.yellow, 12, 0.5); hit(f, 2.2 + 1.2 * q, nil, false, 1); f.stun = 0.6
            }
            shake = 0.25
        case .healing_spring:
            let v = maxHP * (0.25 + 0.35 * q) * healMul()
            hp = min(maxHP, hp + v); ring(p, 5, UIColor.green, 0.8); spark(p, UIColor.green, 24, 0.15, 3)
            popup("+\(Int(v))", p, UIColor.green, 1.3)
            FireNet.shared.broadcastHeal(v, at: p)
        case .shield: afx["shield"] = 1 + 1.5 * q; ring(p, 2, UIColor.cyan, 0.6)
        case .vampire_fang: afx["vamp"] = 10
        case .shadow_clone:
            let n = ally(UIColor.darkGray, 0.5, 8)
            repeatFX(10, 0.8) { _ in if let t = self.nearest(n.simdPosition, 9) { n.simdPosition = t.pos + SIMD3<Float>(1, 1, 0); self.hit(t, 0.8 + 0.4 * q, nil, false, 1) } }
        case .gravity_well:
            let c = p + fw * 4, r = 4 + 2.5 * q
            ring(c, r, UIColor.purple, 3)
            repeatFX(10, 0.3) { _ in for f in self.near(c, r) { f.pos += simd_normalize(c - f.pos + SIMD3<Float>(0.001, 0, 0)) * 1.2; self.hit(f, 0.25, nil, false, 0) } }
        case .poison_fog:
            let c = p
            ring(c, 4, UIColor.green, 6)
            repeatFX(12, 0.5) { _ in for f in self.near(c, 4) { self.hit(f, 0.3 + 0.2 * q, nil, false, 0) } }
        case .meteor:
            let c = nearest(p, 16)?.pos ?? (p + fw * 6)
            ring(c, 3.5, UIColor.red, 1)
            after(1) { self.pillar(c, UIColor.orange, 14, 1.4); self.shake = 0.6; for f in self.near(c, 3.6) { self.hit(f, 4 + 2 * q, nil, false, 5) } }
        case .tornado:
            repeatFX(8, 0.25) { i in let c = p + fw * (2 + Float(i) * 1.2); self.pillar(c, UIColor.white, 5, 0.6); for f in self.near(c, 2) { self.hit(f, 0.7 + 0.3 * q, nil, false, 2) } }
        case .swift_boots: afx["boots"] = 6; afxV["boots"] = 1.35 + 0.35 * q
        case .ice_wall:
            let c = p + fw * 3
            let wall = SCNNode(geometry: SCNBox(width: 4, height: 1.8, length: 0.6, chamferRadius: 0.1))
            wall.geometry?.firstMaterial?.diffuse.contents = UIColor.cyan.withAlphaComponent(0.6)
            wall.simdPosition = SIMD3<Float>(c.x, 0.9, c.z); wall.simdEulerAngles.y = atan2(fw.x, fw.z)
            scene.rootNode.addChildNode(wall); wall.runAction(.sequence([.wait(duration: 5), .fadeOut(duration: 0.5), .removeFromParentNode()]))
            for f in near(c, 3) { f.stun = 2; f.knock += fw * 6 }
        case .berserker: afx["berserk"] = 8 + 6 * q; afxV["berserk"] = 1.3 + 0.7 * q; screenFlash(Color.red.opacity(0.25))
        case .guardian_spirit:
            let n = ally(UIColor.systemTeal, 0.45, 10)
            repeatFX(10, 1) { _ in n.simdPosition = self.player.simdPosition + SIMD3<Float>(1.4, 1.4, 0); if let t = self.nearest(n.simdPosition, 7) { self.hit(t, 0.9 + 0.5 * q, nil, false, 1) } }
        case .mist_hide: afx["mist"] = 12; lastAtkT = time
        case .life_seed:
            lock = true
            let n = ally(UIColor.green, 0.55, 30)
            repeatFX(30, 1) { _ in n.simdPosition = self.player.simdPosition + SIMD3<Float>(-1.3, 1.1, 0); if let t = self.nearest(n.simdPosition, 6) { self.hit(t, 0.6 + 0.4 * q, nil, false, 1) } }
            afx["lock\(i)"] = 30   // 召喚が消えてからCD
        case .giant: afx["giant"] = 8; player.scale = SCNVector3(1.5, 1.5, 1.5)
        case .warp:
            var t = clampArena(p + fw * 6); t.y = 0
            spark(p, UIColor.magenta, 14, 0.15, 3); player.simdPosition = t; spark(t, UIColor.magenta, 14, 0.15, 3)
        case .ghost_mantle: afx["ghost"] = 4.5
        case .guardian_talisman:
            lock = true
            let n = ally(UIColor.systemYellow, 0.8, 30)
            repeatFX(30, 1) { _ in n.simdPosition = self.player.simdPosition + SIMD3<Float>(0, 2.2, -1.5); for f in self.near(n.simdPosition, 8).prefix(3) { self.hit(f, 1.1 + 0.6 * q, nil, false, 2) } }
            afx["lock\(i)"] = 30   // 召喚が消えてからCD
        case .fortune: break
        }
        cdArtifact[i] = lock ? 9999 : artCD(a)
    }
}

// MARK: - UI

struct ArtPad: View {
    let item: ArtifactItem
    let cd: Float
    let size: CGFloat
    var body: some View {
        ZStack {
            Circle().fill(Color.black.opacity(0.6))
            Circle().stroke(item.color, lineWidth: 3)
            artifactIconImage(item.k, size: size * 0.7)
            if cd > 0 {
                Circle().fill(Color.black.opacity(0.6))
                Text(verbatim: cd > 900 ? "…" : "\(Int(cd.rounded(.up)))").font(.system(size: size * 0.32, weight: .black)).foregroundStyle(.white)
            }
        }.frame(width: size, height: size)
    }
}

struct ArtifactSheet: View {
    @ObservedObject var game: Game
    let slot: Int
    @Environment(\.dismiss) private var dismiss
    @State private var sel: UUID?

    private var current: ArtifactItem? { game.pro.artifact(slot) }
    private func card(_ a: ArtifactItem) -> some View {
        HStack(spacing: 10) {
            artifactIconImage(a.k, size: 56)
            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: a.def.name).font(.headline).foregroundStyle(a.color)
                Text(verbatim: "\(a.rarityName)　個体値 \(a.iv)").font(.caption.bold())
                Text(verbatim: a.def.passive ? "パッシブ" : "CD \(String(format: "%.1f", a.cd))秒").font(.caption2)
            }
            Spacer()
        }.padding(6).background(Color.white.opacity(sel == a.id ? 0.2 : 0.07), in: RoundedRectangle(cornerRadius: 6))
    }

    var body: some View {
        VStack(spacing: 6) {
            HStack { Text(verbatim: "アーティファクト 枠\(slot + 1)").font(.headline).foregroundStyle(gold); Spacer(); Button("閉じる") { dismiss() } }
            if let c = current {
                card(c)
                Text(verbatim: c.def.desc).font(.caption)
                Button("外す") { game.pro.artSlots[slot] = nil }.buttonStyle(.bordered)
            } else { Text("空きです。下の一覧から装備できます").font(.caption).foregroundStyle(.secondary) }
            Divider()
            ScrollView {
                VStack(spacing: 4) {
                    ForEach(game.pro.artifacts.filter { $0.id != current?.id }) { a in
                        Button { sel = a.id } label: { card(a) }.foregroundStyle(.white)
                    }
                    if game.pro.artifacts.isEmpty { Text("所持なし。宝箱やボスから入手できます").font(.caption).foregroundStyle(.secondary) }
                }
            }
            if let id = sel, let a = game.pro.artifacts.first(where: { $0.id == id }) {
                Text(verbatim: a.def.desc).font(.caption)
                HStack {
                    Button("この枠に装備") { game.pro.equipArtifact(id, slot: slot); sel = nil }.buttonStyle(.borderedProminent).tint(gold).foregroundStyle(.black)
                    Button("売却 🪙\(a.value)") { game.pro.sellArtifact(id); sel = nil }.buttonStyle(.bordered)
                }
            }
        }.padding(12).background(Color(white: 0.08).ignoresSafeArea()).foregroundStyle(.white)
    }
}

// MARK: - スキルツリーの効果

extension Game {
    func healMul() -> Float { 1 + 0.1 * Float(pro.skillLv("heal_path")) }
    func artCD(_ a: ArtifactItem) -> Float { a.cd * (1 - 0.04 * Float(pro.skillLv("artifact_cd"))) }

    /// 剣/弓/魔法の道・属性の道・防御貫通・ボス特効
    func skillDmgMul(_ f: Foe) -> Float {
        func lv(_ id: String) -> Float { Float(pro.skillLv(id)) }
        var m: Float = 1 + 0.03 * lv("armor_pierce")
        switch job.rawValue {
        case 0: m += 0.05 * lv("sword_path")
        case 1: m += 0.06 * lv("bow_path")
        default: m += 0.06 * lv("magic_path")
        }
        switch stats.element {
        case .fire: m += 0.06 * lv("flame_path")
        case .ice: m += 0.06 * lv("ice_path")
        case .bolt: m += 0.06 * lv("lightning_path")
        case .plain: break
        }
        if f.boss { m += 0.06 * lv("boss_slayer") }
        return m
    }

    /// 毒の道（最大HP割合ダメージ。ボスには3割）と吸血（撃破時回復）
    func skillOnHit(_ f: Foe, _ d: Float) {
        let pz = pro.skillLv("poison_path")
        if pz > 0 && f.hp > d { f.hp -= f.full * 0.002 * Float(pz) * (f.boss ? 0.3 : 1) }
        let vp = pro.skillLv("vampirism")
        if vp > 0 && d >= f.hp { hp = min(maxHP, hp + maxHP * 0.01 * Float(vp)) }
    }
}
