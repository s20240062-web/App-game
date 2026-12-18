import SwiftUI

/// 成長タブのスキルツリー。既存の成長項目14種（perks）はIDもセーブ形式もそのまま、新規17種は skills に保存する
struct SkillNode: Identifiable {
    let id: String
    let kind: SkillIconKind
    let name: String
    let max: Int
    let x: Int
    let y: Int
    let pre: [(String, Int)]
    let label: String        // 効果の名前
    let per: Float           // 1Lvあたりの効果量
    let unit: String
    var perk: Perk? { Perk.all.first { $0.id == id } }

    func cost(_ lv: Int) -> Int { perk != nil ? Perk.cost(lv) : 2 }
    func effect(_ lv: Int) -> String { "\(label) \(unit == "-" ? "-" : "+")\(String(format: "%g", per * Float(lv)))\(unit == "-" ? "%" : unit)" }
}

enum SkillTree {
    private static func perk(_ id: String, _ k: SkillIconKind, _ x: Int, _ y: Int, _ pre: [(String, Int)] = []) -> SkillNode {
        let p = Perk.all.first { $0.id == id }!
        return SkillNode(id: id, kind: k, name: p.name, max: p.max, x: x, y: y, pre: pre, label: p.stat.name, per: p.per, unit: "%")
    }
    private static func ex(_ id: String, _ k: SkillIconKind, _ name: String, _ x: Int, _ y: Int, _ pre: [(String, Int)],
                           _ label: String, _ per: Float, _ unit: String = "%") -> SkillNode {
        SkillNode(id: id, kind: k, name: name, max: 5, x: x, y: y, pre: pre, label: label, per: per, unit: unit)
    }

    static let all: [SkillNode] = [
        // 基礎（既存の成長項目）
        perk("atk", .attack_up, -2, 0), perk("hp", .vitality, 2, 1), perk("crit", .sharp_eye, 0, 0), perk("elem", .element_mastery, 0, -2),
        perk("aspd", .multi_hit, -2, -2), perk("speed", .swift_feet, 0, 2), perk("steal", .absorb, -2, 2), perk("exp", .technique, -1, 3),
        perk("critDmg", .crit_mastery, -5, -1, [("critical", 1)]), perk("def", .iron_wall, 2, 2, [("hp", 1)]),
        perk("cdr", .technique, -3, -2, [("aspd", 1)]),
        perk("drop", .material_luck, 1, 0, [("crit", 1)]), perk("gold", .fortune, 1, 1, [("crit", 1)]),
        perk("potion", .potion_up, 3, 2, [("heal_path", 1)]),
        // 武器系
        ex("sword_path", .sword_path, "剣の道", -3, 0, [("atk", 1)], "剣の与ダメージ", 5),
        ex("bow_path", .bow_path, "弓の道", -3, -1, [("atk", 1)], "弓の与ダメージ", 6),
        ex("critical", .critical, "クリティカル", -4, 0, [("sword_path", 2)], "会心率", 1),
        ex("armor_pierce", .armor_pierce, "防御貫通", -5, 0, [("critical", 2)], "与ダメージ", 3),
        ex("boss_slayer", .boss_slayer, "ボス特効", -5, 1, [("critical", 2)], "ボスへの与ダメージ", 6),
        ex("artifact_cd", .artifact_cd, "アーティファクトCD", -4, -2, [("cdr", 1)], "アーティファクトCD短縮", 4),
        ex("vampirism", .vampirism, "吸血", -3, 2, [("steal", 1)], "撃破時に最大HPの", 1),
        // 魔法・属性系
        ex("flame_path", .flame_path, "炎の道", -1, -3, [("elem", 1)], "火属性の与ダメージ", 6),
        ex("ice_path", .ice_path, "氷の道", 0, -3, [("elem", 1)], "氷属性の与ダメージ", 6),
        ex("lightning_path", .lightning_path, "雷の道", 1, -3, [("elem", 1)], "雷属性の与ダメージ", 6),
        ex("magic_path", .magic_path, "魔法の道", 2, -2, [("elem", 1)], "杖・聖具の与ダメージ", 6),
        ex("poison_path", .poison_path, "毒の道", 3, -2, [("magic_path", 2)], "命中時、敵最大HPの割合ダメージ", 0.2),
        // 防御・支援系
        ex("shield_path", .shield_path, "盾の道", 2, 3, [("def", 1)], "被ダメージ", 3, "-"),
        ex("heal_path", .heal_path, "回復の道", 3, 1, [("hp", 1)], "回復量", 10),
        ex("hp_regen", .hp_regen, "HP回復", 4, 1, [("heal_path", 1)], "毎秒、最大HPの", 0.2),
        ex("evasion", .evasion, "回避", 0, 3, [("speed", 1)], "被弾回避率", 2),
        ex("movement", .movement, "移動", 0, 4, [("evasion", 1)], "移動速度", 2)
    ]
    static var extra: [SkillNode] { all.filter { $0.perk == nil } }
    static func node(_ id: String) -> SkillNode? { all.first { $0.id == id } }
}

extension Progress {
    func nodeLv(_ n: SkillNode) -> Int { n.perk != nil ? perkLevel(n.id) : skillLv(n.id) }
    func unlocked(_ n: SkillNode) -> Bool {
        nodeLv(n) > 0 || n.pre.allSatisfy { p in SkillTree.node(p.0).map { nodeLv($0) >= p.1 } ?? true }
    }
    mutating func buyNode(_ n: SkillNode) {
        let l = nodeLv(n)
        guard l < n.max, unlocked(n), points >= n.cost(l) else { return }
        if let p = n.perk { buyPerk(p) } else { points -= n.cost(l); skills[n.id] = l + 1 }
    }
}

private let cell: CGFloat = 104

struct SkillTreeView: View {
    @ObservedObject var game: Game
    @State private var sel: String?
    @State private var scale: CGFloat = 1
    @State private var base: CGFloat = 1

    private func center(_ n: SkillNode) -> CGPoint { CGPoint(x: CGFloat(n.x + 7) * cell + 60, y: CGFloat(n.y + 6) * cell + 60) }

    var body: some View {
        VStack(spacing: 4) {
            HStack {
                RText("能力ポイント 残り \(game.pro.points)").font(.headline).foregroundStyle(gold)
                Spacer()
                RButton("リセット 🪙\(game.pro.resetCost)") { game.pro.resetPerks(); sel = nil }
                    .buttonStyle(.bordered).font(.caption).disabled(game.pro.gold < game.pro.resetCost)
            }
            ScrollView([.horizontal, .vertical]) { canvas.frame(width: 12 * cell * scale, height: 11 * cell * scale, alignment: .topLeading) }
                .gesture(MagnificationGesture().onChanged { scale = min(1.6, max(0.5, base * $0)) }.onEnded { _ in base = scale })
                .pixelFrameBackground(.panel)
            if let id = sel, let n = SkillTree.node(id) { SkillDetail(game: game, node: n) }
        }
    }

    private var canvas: some View {
        ZStack(alignment: .topLeading) {
            edges
            ForEach(SkillTree.all) { n in nodeView(n).position(center(n)) }
        }
        .frame(width: 12 * cell, height: 11 * cell, alignment: .topLeading)
        .scaleEffect(scale, anchor: .topLeading)
    }

    private var edges: some View {
        Canvas { ctx, _ in
            for n in SkillTree.all {
                for (pid, minLv) in n.pre {
                    guard let p = SkillTree.node(pid) else { continue }
                    let a = game.pro.nodeLv(p), b = game.pro.nodeLv(n)
                    var path = Path()
                    path.move(to: center(p)); path.addLine(to: center(n))
                    if a >= minLv && b > 0 { ctx.stroke(path, with: .color(.yellow), lineWidth: 4) }
                    else if a >= minLv { ctx.stroke(path, with: .color(.yellow), style: StrokeStyle(lineWidth: 3, dash: [7, 6])) }
                    else { ctx.stroke(path, with: .color(Color(white: 0.3)), lineWidth: 3) }
                }
            }
        }.frame(width: 12 * cell, height: 11 * cell)
    }

    private func nodeView(_ n: SkillNode) -> some View {
        let lv = game.pro.nodeLv(n)
        let open = game.pro.unlocked(n)
        let can = open && lv < n.max && game.pro.points >= n.cost(lv)
        return Button { sel = n.id } label: {
            VStack(spacing: 0) {
                skillTreeIconImage(n.kind, size: 56, locked: !open, level: lv, maxLevel: n.max)
                    .shadow(color: can ? .yellow : .clear, radius: can ? 8 : 0)
                Text(verbatim: n.name).font(.system(size: 10, weight: .bold)).foregroundStyle(open ? Color.white : Color.gray)
            }
            .padding(2)
            .overlay(RoundedRectangle(cornerRadius: 6).stroke(sel == n.id ? Color.yellow : Color.clear, lineWidth: 2))
        }.buttonStyle(.plain)
    }
}

struct SkillDetail: View {
    @ObservedObject var game: Game
    let node: SkillNode
    var body: some View {
        let lv = game.pro.nodeLv(node)
        let cost = node.cost(lv)
        let open = game.pro.unlocked(node)
        let maxed = lv >= node.max
        return HStack(alignment: .top, spacing: 10) {
            skillTreeIconImage(node.kind, size: 64, locked: !open, level: lv, maxLevel: node.max)
            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: node.name).font(.headline).foregroundStyle(gold)
                Text(verbatim: "Lv \(lv) → \(min(lv + 1, node.max))　/ 最大\(node.max)").font(.caption.bold())
                Text(verbatim: maxed ? node.effect(lv) : "\(node.effect(lv)) → \(node.effect(lv + 1))").font(.caption)
                ForEach(node.pre.indices, id: \.self) { i in
                    let p = node.pre[i]
                    let ok = (SkillTree.node(p.0).map { game.pro.nodeLv($0) } ?? 0) >= p.1
                    Text(verbatim: "前提：\(SkillTree.node(p.0)?.name ?? p.0) Lv\(p.1)以上")
                        .font(.caption2.bold()).foregroundStyle(ok || lv > 0 ? Color.green : Color.red)
                }
            }
            Spacer(minLength: 0)
            VStack(spacing: 2) {
                Button(lv == 0 ? "解放" : "強化") { game.pro.buyNode(node); Sound.shared.play(.level) }
                    .buttonStyle(.borderedProminent).tint(gold).foregroundStyle(.black)
                    .disabled(maxed || !open || game.pro.points < cost)
                if !maxed {
                    Text(verbatim: "必要 \(cost)pt").font(.caption2.bold())
                    if game.pro.points < cost { Text(verbatim: "あと\(cost - game.pro.points)pt").font(.caption2.bold()).foregroundStyle(.red) }
                }
            }
        }
        .padding(8).pixelFrameBackground(.panel)
    }
}
