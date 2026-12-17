import SwiftUI

// MARK: - 操作配置（セーブデータとは別のキーに保存。旧セーブには影響しない）

enum CtlID: String, Codable, CaseIterable {
    case stick, attack, skill, roll, art, potion

    var label: String {
        switch self {
        case .stick: return "スティック"
        case .attack: return "攻撃"
        case .skill: return "職業技"
        case .roll: return "回避"
        case .art: return "属性技"
        case .potion: return "回復薬"
        }
    }
    /// 倍率1.0のときの直径
    var baseSize: CGFloat {
        switch self {
        case .stick: return 140
        case .attack: return 112
        case .skill: return 76
        case .roll: return 70
        case .art: return 72
        case .potion: return 58
        }
    }
}

struct CtlItem: Codable, Equatable {
    var x: Double          // 画面幅に対する中心位置 0...1
    var y: Double          // 画面高さに対する中心位置 0...1
    var scale: Double = 1
    var opacity: Double = 0.85
}

struct ControlLayout: Codable, Equatable {
    var items: [String: CtlItem] = ControlLayout.defaults
    var floating = true      // true: 触れた場所にスティックが出る / false: 固定位置
    var sens: Double = 1.0   // スティック感度

    enum CodingKeys: String, CodingKey { case items, floating, sens }

    /// 初期配置：右手の親指が届く弧の上に、攻撃→技→回避→属性技の順で並べる
    static let defaults: [String: CtlItem] = [
        CtlID.stick.rawValue: CtlItem(x: 0.16, y: 0.70, scale: 1.0, opacity: 0.85),
        CtlID.attack.rawValue: CtlItem(x: 0.90, y: 0.74, scale: 1.15, opacity: 0.85),
        CtlID.skill.rawValue: CtlItem(x: 0.745, y: 0.82, scale: 1.0, opacity: 0.85),
        CtlID.roll.rawValue: CtlItem(x: 0.775, y: 0.53, scale: 1.0, opacity: 0.85),
        CtlID.art.rawValue: CtlItem(x: 0.90, y: 0.45, scale: 1.0, opacity: 0.85),
        CtlID.potion.rawValue: CtlItem(x: 0.60, y: 0.87, scale: 1.0, opacity: 0.85)
    ]

    func item(_ id: CtlID) -> CtlItem {
        items[id.rawValue] ?? ControlLayout.defaults[id.rawValue] ?? CtlItem(x: 0.5, y: 0.5)
    }
    mutating func set(_ id: CtlID, _ it: CtlItem) { items[id.rawValue] = it }

    /// 左右反転（左利き用）
    mutating func mirror() {
        for id in CtlID.allCases {
            var it = item(id)
            it.x = 1 - it.x
            set(id, it)
        }
    }

    static let key = "relickeep.controls.v1"
    static func load() -> ControlLayout {
        if let d = UserDefaults.standard.data(forKey: key), let l = try? JSONDecoder().decode(ControlLayout.self, from: d) { return l }
        return ControlLayout()
    }
    func save() {
        if let d = try? JSONEncoder().encode(self) { UserDefaults.standard.set(d, forKey: ControlLayout.key) }
    }

    init() {}
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let got = c.get(.items, [String: CtlItem]())
        items = ControlLayout.defaults.merging(got) { _, new in new }
        floating = c.get(.floating, true)
        sens = c.get(.sens, 1.0)
    }
}

// MARK: - 操作パーツ

struct PotionPad: View {
    let size: CGFloat
    let count: Int
    var body: some View {
        ZStack {
            Circle().fill(ink.opacity(0.75))
            Circle().stroke(Color.green, lineWidth: 2)
            VStack(spacing: 0) {
                IconImage("potion", size * 0.46)
                Text(verbatim: "×\(count)").font(.system(size: max(9, size * 0.2), weight: .bold))
            }
        }.frame(width: size, height: size)
    }
}

/// 固定／フロート切替・感度調整つきのスティック
struct StickControl: View {
    let d: CGFloat
    let floating: Bool
    let sens: Double
    let opacity: Double
    let move: (CGSize) -> Void
    @GestureState private var drag: DragGesture.Value? = nil

    private var zone: CGFloat { floating ? d * 2.4 : d * 1.7 }
    private var reach: CGFloat { d * 0.45 / CGFloat(max(0.5, sens)) }

    private func origin(_ v: DragGesture.Value) -> CGPoint {
        floating ? v.startLocation : CGPoint(x: zone / 2, y: zone / 2)
    }
    private func knob(_ v: DragGesture.Value) -> CGSize {
        let o = origin(v)
        let x = v.location.x - o.x, y = v.location.y - o.y
        let k = min(1, reach / max(1, hypot(x, y)))
        return CGSize(width: x * k, height: y * k)
    }
    private func output(_ v: DragGesture.Value) -> CGSize {
        let k = knob(v)
        let r = hypot(k.width, k.height)
        let dead = reach * 0.12
        guard r > dead else { return .zero }
        let m = pow(Double((r - dead) / max(1, reach - dead)), 1.2) * 60
        return CGSize(width: k.width / r * CGFloat(m), height: k.height / r * CGFloat(m))
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.clear.contentShape(Rectangle())
            if let v = drag {
                let o = origin(v)
                let k = knob(v)
                Circle().fill(Color.black.opacity(0.35))
                    .overlay(Circle().stroke(gold.opacity(0.9), lineWidth: 2))
                    .frame(width: d, height: d).position(o)
                Circle().fill(Color.white.opacity(0.7))
                    .frame(width: d * 0.42, height: d * 0.42)
                    .position(x: o.x + k.width, y: o.y + k.height)
            } else {
                Circle().stroke(Color.white.opacity(0.28), lineWidth: 2)
                    .frame(width: d * 0.8, height: d * 0.8).position(x: zone / 2, y: zone / 2)
                Circle().fill(Color.white.opacity(0.12))
                    .frame(width: d * 0.34, height: d * 0.34).position(x: zone / 2, y: zone / 2)
            }
        }
        .frame(width: zone, height: zone)
        .opacity(opacity)
        .gesture(DragGesture(minimumDistance: 0).updating($drag) { v, s, _ in s = v })
        .onChange(of: drag.map { output($0) } ?? .zero) { _, v in move(v) }
        .onDisappear { move(.zero) }
    }
}

/// プレイ中の操作UI。位置・大きさ・透明度は ControlLayout に従う。
struct PlayControls: View {
    @ObservedObject var game: Game

    var body: some View {
        GeometryReader { geo in
            let L = game.ctl
            let W = geo.size.width, H = geo.size.height
            ZStack(alignment: .topLeading) {
                let st = L.item(.stick)
                StickControl(d: CtlID.stick.baseSize * CGFloat(st.scale), floating: L.floating, sens: L.sens, opacity: st.opacity) { game.stick = $0 }
                    .position(x: st.x * W, y: st.y * H)

                let po = L.item(.potion)
                TouchPad(down: { game.usePotion() }) { PotionPad(size: CtlID.potion.baseSize * CGFloat(po.scale), count: game.pro.potions) }
                    .opacity(po.opacity)
                    .position(x: po.x * W, y: po.y * H)

                let sk = L.item(.skill)
                TouchPad(down: { game.useSkill() }) { Pad(title: game.job.skill, size: CtlID.skill.baseSize * CGFloat(sk.scale), frac: game.cdSkill) }
                    .opacity(sk.opacity)
                    .position(x: sk.x * W, y: sk.y * H)

                let rl = L.item(.roll)
                TouchPad(down: { game.roll() }) { Pad(title: "回避", size: CtlID.roll.baseSize * CGFloat(rl.scale), frac: game.cdRoll) }
                    .opacity(rl.opacity)
                    .position(x: rl.x * W, y: rl.y * H)

                let ar = L.item(.art)
                TouchPad(down: { game.useArt() }) {
                    Pad(title: game.stats.element.art, size: CtlID.art.baseSize * CGFloat(ar.scale), frac: game.cdArt, tint: game.stats.element.ui)
                }
                .opacity(ar.opacity)
                .position(x: ar.x * W, y: ar.y * H)

                let at = L.item(.attack)
                TouchPad(down: { game.attacking = true }, up: { game.attacking = false }) {
                    Pad(title: "攻撃", size: CtlID.attack.baseSize * CGFloat(at.scale))
                }
                .opacity(at.opacity)
                .position(x: at.x * W, y: at.y * H)
            }
            .frame(width: W, height: H, alignment: .topLeading)
        }
        .foregroundStyle(.white)
    }
}

// MARK: - 操作配置エディタ（ドラッグで配置・スライダーで大きさ/透明度）

struct ControlEditorView: View {
    @ObservedObject var game: Game
    let onClose: () -> Void
    @State private var draft: ControlLayout
    @State private var sel: CtlID = .attack
    @State private var grab: CtlItem? = nil

    init(game: Game, onClose: @escaping () -> Void) {
        self.game = game
        self.onClose = onClose
        _draft = State(initialValue: game.ctl)
    }

    private var job: Job { Job(rawValue: game.pro.job) ?? .sword }
    private var elem: Element { game.pro.stats().element }

    var body: some View {
        ZStack {
            Color.black.opacity(0.88).ignoresSafeArea()
            GeometryReader { geo in
                ZStack(alignment: .topLeading) {
                    hudGhost(geo.size)
                    ForEach(CtlID.allCases, id: \.self) { id in piece(id, geo.size) }
                }
                .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
                .coordinateSpace(name: "ctlEditor")
            }
            VStack(spacing: 0) {
                panel.frame(maxWidth: 640)
                Spacer(minLength: 0)
            }.padding(.top, 6).padding(.horizontal, 10)
        }
        .foregroundStyle(.white)
    }

    // 実際のHUDが占める場所の目安（ここに操作を置くと見づらくなる）
    func hudGhost(_ s: CGSize) -> some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 6).fill(Color.white.opacity(0.06))
                .overlay(Text(verbatim: "HP・経験値・ログ").font(.caption2).foregroundStyle(.white.opacity(0.35)))
                .frame(width: 230, height: 90).offset(x: 24, y: 12)
            RoundedRectangle(cornerRadius: 6).fill(Color.white.opacity(0.06))
                .overlay(Text(verbatim: "ミニマップ").font(.caption2).foregroundStyle(.white.opacity(0.35)))
                .frame(width: 110, height: 130).offset(x: s.width - 24 - 110, y: 40)
            RoundedRectangle(cornerRadius: 10).stroke(gold.opacity(0.3), style: StrokeStyle(lineWidth: 1, dash: [6, 4]))
                .frame(width: s.width, height: s.height)
        }
    }

    func title(_ id: CtlID) -> String {
        switch id {
        case .skill: return job.skill
        case .art: return elem.art
        default: return id.label
        }
    }

    @ViewBuilder func face(_ id: CtlID, _ d: CGFloat) -> some View {
        switch id {
        case .stick:
            ZStack {
                Circle().fill(Color.black.opacity(0.35)).overlay(Circle().stroke(gold.opacity(0.9), lineWidth: 2))
                Circle().fill(Color.white.opacity(0.7)).frame(width: d * 0.42, height: d * 0.42)
            }.frame(width: d, height: d)
        case .potion:
            PotionPad(size: d, count: game.pro.potions)
        case .attack:
            Pad(title: "攻撃", size: d)
        case .roll:
            Pad(title: "回避", size: d)
        case .skill:
            Pad(title: job.skill, size: d)
        case .art:
            Pad(title: elem.art, size: d, tint: elem.ui)
        }
    }

    func piece(_ id: CtlID, _ s: CGSize) -> some View {
        let it = draft.item(id)
        let d = id.baseSize * CGFloat(it.scale)
        return face(id, d)
            .opacity(max(0.35, it.opacity))
            .overlay(
                Circle().stroke(sel == id ? Color.yellow : Color.clear, style: StrokeStyle(lineWidth: 3, dash: [6, 4]))
                    .frame(width: d + 10, height: d + 10)
            )
            .gesture(
                DragGesture(minimumDistance: 0, coordinateSpace: .named("ctlEditor"))
                    .onChanged { v in
                        if grab == nil { grab = draft.item(id); sel = id }
                        guard var g = grab else { return }
                        g.x = min(0.96, max(0.04, g.x + Double(v.translation.width / max(1, s.width))))
                        g.y = min(0.95, max(0.36, g.y + Double(v.translation.height / max(1, s.height))))
                        draft.set(id, g)
                    }
                    .onEnded { _ in grab = nil }
            )
            .position(x: it.x * s.width, y: it.y * s.height)
    }

    var selItem: CtlItem { draft.item(sel) }

    var panel: some View {
        VStack(spacing: 6) {
            HStack(spacing: 6) {
                Text(verbatim: "操作配置").font(.system(size: 14, weight: .bold, design: .serif)).foregroundStyle(gold)
                Text(verbatim: "ドラッグで移動・タップで選択").font(.caption2).foregroundStyle(.white.opacity(0.6))
                Spacer(minLength: 4)
                small("初期配置") { draft = ControlLayout() }
                small("左右反転") { draft.mirror() }
                small("キャンセル") { onClose() }
                Button {
                    game.ctl = draft
                    draft.save()
                    onClose()
                } label: {
                    Text(verbatim: "保存して閉じる").font(.caption.bold()).padding(.horizontal, 10).padding(.vertical, 5)
                        .background(gold, in: RoundedRectangle(cornerRadius: 6)).foregroundStyle(.black)
                }
            }
            HStack(spacing: 5) {
                ForEach(CtlID.allCases, id: \.self) { id in
                    Button { sel = id } label: {
                        Text(verbatim: id.label).font(.caption2.bold()).padding(.horizontal, 8).padding(.vertical, 4)
                            .background(sel == id ? gold.opacity(0.45) : Color.white.opacity(0.1), in: Capsule())
                            .overlay(Capsule().stroke(sel == id ? gold : Color.clear, lineWidth: 1))
                    }.foregroundStyle(.white)
                }
                Spacer(minLength: 0)
            }
            HStack(spacing: 14) {
                slider("大きさ", value: Binding(get: { selItem.scale }, set: { v in var n = selItem; n.scale = v; draft.set(sel, n) }), range: 0.6...1.8, text: "×\(String(format: "%.2f", selItem.scale))")
                slider("透明度", value: Binding(get: { selItem.opacity }, set: { v in var n = selItem; n.opacity = v; draft.set(sel, n) }), range: 0.2...1.0, text: "\(Int(selItem.opacity * 100))%")
            }
            if sel == .stick {
                HStack(spacing: 14) {
                    Picker("", selection: $draft.floating) {
                        Text(verbatim: "フロート（触れた所に出る）").tag(true)
                        Text(verbatim: "固定").tag(false)
                    }.pickerStyle(.segmented).frame(maxWidth: 280)
                    slider("感度", value: $draft.sens, range: 0.6...1.6, text: "×\(String(format: "%.2f", draft.sens))")
                }
            }
        }
        .padding(8)
        .background(Color.black.opacity(0.85), in: RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(gold.opacity(0.6), lineWidth: 1))
    }

    func small(_ t: String, _ a: @escaping () -> Void) -> some View {
        Button(action: a) {
            Text(verbatim: t).font(.caption.bold()).padding(.horizontal, 8).padding(.vertical, 5)
                .background(Color.white.opacity(0.14), in: RoundedRectangle(cornerRadius: 6))
        }.foregroundStyle(.white)
    }

    func slider(_ name: String, value: Binding<Double>, range: ClosedRange<Double>, text: String) -> some View {
        HStack(spacing: 6) {
            Text(verbatim: name).font(.caption2.bold()).frame(width: 40, alignment: .leading)
            Slider(value: value, in: range).tint(gold)
            Text(verbatim: text).font(.caption2.monospacedDigit()).frame(width: 44, alignment: .trailing)
        }
    }
}
