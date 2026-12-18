import SwiftUI
import SceneKit

// MARK: - 属性・素材

enum Element: Int, Codable, CaseIterable {
    case plain, fire, ice, bolt
    var name: String { ["無", "火", "氷", "雷"][rawValue] }
    var art: String { ["衝撃波", "業火", "氷嵐", "雷撃"][rawValue] }
    var color: UIColor { [UIColor.white, UIColor.orange, UIColor.cyan, UIColor.yellow][rawValue] }
    var ui: Color { Color(color) }
    var counter: Element { [Element.plain, Element.ice, Element.bolt, Element.fire][rawValue] }
}

enum Mat: String, Codable, CaseIterable {
    case ore, crystal, magma, bog, volt, grave, voidShard
    case slime, feather, fang, wing, plate, web, powder, ecto, rune
    case core, essence
    var name: String {
        switch self {
        case .ore: return "鉄鉱石"
        case .crystal: return "氷晶石"
        case .magma: return "溶岩石"
        case .bog: return "沼鉄"
        case .volt: return "雷晶"
        case .grave: return "呪骨"
        case .voidShard: return "虚空片"
        case .slime: return "粘液"
        case .feather: return "矢羽根"
        case .fang: return "魔獣の牙"
        case .wing: return "蝙蝠の翼"
        case .plate: return "骸骨の鎧片"
        case .web: return "蜘蛛糸"
        case .powder: return "火薬"
        case .ecto: return "霊気"
        case .rune: return "ルーン片"
        case .core: return "魔核"
        case .essence: return "守護者の精髄"
        }
    }
    var icon: String {
        switch self {
        case .ore: return "🪨"
        case .crystal: return "🧊"
        case .magma: return "🌋"
        case .bog: return "🟢"
        case .volt: return "⚡"
        case .grave: return "🦴"
        case .voidShard: return "🌌"
        case .slime: return "💧"
        case .feather: return "🪶"
        case .fang: return "🦷"
        case .wing: return "🦇"
        case .plate: return "🛡️"
        case .web: return "🕸️"
        case .powder: return "💣"
        case .ecto: return "👻"
        case .rune: return "🔣"
        case .core: return "🔮"
        case .essence: return "✨"
        }
    }
    var value: Int {
        switch self {
        case .ore: return 6
        case .crystal: return 10
        case .magma: return 16
        case .bog: return 24
        case .volt: return 34
        case .grave: return 46
        case .voidShard: return 62
        case .slime: return 3
        case .feather: return 4
        case .fang: return 6
        case .wing: return 5
        case .plate: return 9
        case .web: return 7
        case .powder: return 8
        case .ecto: return 10
        case .rune: return 14
        case .core: return 60
        case .essence: return 220
        }
    }
}

// MARK: - 敵

struct KSpec {
    let name: String
    let frail: Element
    let hp: Float
    let dmg: Float
    let xp: Int
    let speed: Float
    let radius: Float
    let barY: Float
    let drop: Mat?
    let info: String
}

enum Kind: String, Codable, CaseIterable {
    case slime, mini, archer, charger, bat, mage, knight
    case spider, bomber, ghost, summoner, golem, wisp
    case warden, queen, lord, broodmother, stormlord, lich, voidking

    static var listed: [Kind] { allCases.filter { $0 != .mini } }
    var isBoss: Bool {
        switch self {
        case .warden, .queen, .lord, .broodmother, .stormlord, .lich, .voidking: return true
        default: return false
        }
    }
    var isNewBoss: Bool { self == .broodmother || self == .stormlord || self == .lich || self == .voidking }
    var isNew: Bool {
        switch self {
        case .spider, .bomber, .ghost, .summoner, .golem, .wisp, .broodmother, .stormlord, .lich, .voidking: return true
        default: return false
        }
    }
    var spec: KSpec {
        switch self {
        case .slime: return KSpec(name: "スライム", frail: .fire, hp: 70, dmg: 10, xp: 10, speed: 2.6, radius: 0.7, barY: 1.5, drop: .slime, info: "跳ねて体当たり。倒すと小さなスライムに分裂する。")
        case .mini: return KSpec(name: "小スライム", frail: .fire, hp: 24, dmg: 6, xp: 3, speed: 3.4, radius: 0.4, barY: 1.0, drop: nil, info: "分裂したスライム。素早いが脆い。")
        case .archer: return KSpec(name: "射手", frail: .ice, hp: 55, dmg: 12, xp: 14, speed: 2.6, radius: 0.55, barY: 2.0, drop: .feather, info: "距離を取って矢を放つ。奥のエリアでは扇状に連射する。")
        case .charger: return KSpec(name: "突進獣", frail: .ice, hp: 115, dmg: 22, xp: 20, speed: 2.4, radius: 0.8, barY: 1.7, drop: .fang, info: "赤い予告線の後に猛突進。突進後の隙は与ダメージ増。")
        case .bat: return KSpec(name: "吸血蝙蝠", frail: .bolt, hp: 40, dmg: 9, xp: 10, speed: 5, radius: 0.5, barY: 1.3, drop: .wing, info: "周囲を旋回し、急降下で襲いかかる。")
        case .mage: return KSpec(name: "闇術師", frail: .bolt, hp: 75, dmg: 18, xp: 18, speed: 2.4, radius: 0.55, barY: 2.2, drop: .core, info: "足元に魔法陣を展開する。赤い円から出れば避けられる。")
        case .knight: return KSpec(name: "骸骨騎士", frail: .fire, hp: 200, dmg: 26, xp: 28, speed: 1.9, radius: 0.7, barY: 2.3, drop: .plate, info: "硬い鎧で弱点以外のダメージを軽減。大振りの薙ぎ払いに注意。")
        case .spider: return KSpec(name: "毒蜘蛛", frail: .fire, hp: 85, dmg: 12, xp: 16, speed: 3.0, radius: 0.7, barY: 1.3, drop: .web, info: "毒液を吐き、足元に毒だまりを残す。")
        case .bomber: return KSpec(name: "爆弾鬼", frail: .ice, hp: 45, dmg: 30, xp: 12, speed: 4.4, radius: 0.55, barY: 1.8, drop: .powder, info: "全力で走って自爆する。爆発前に倒すか離れろ。")
        case .ghost: return KSpec(name: "亡霊", frail: .fire, hp: 65, dmg: 16, xp: 18, speed: 2.2, radius: 0.55, barY: 2.2, drop: .ecto, info: "姿を消して背後に出現し、魔法陣を残す。消えている間は無敵。")
        case .summoner: return KSpec(name: "召喚師", frail: .bolt, hp: 90, dmg: 14, xp: 24, speed: 2.2, radius: 0.55, barY: 2.4, drop: .rune, info: "後方から手下を呼び続ける。最優先で倒せ。")
        case .golem: return KSpec(name: "岩人形", frail: .ice, hp: 320, dmg: 32, xp: 34, speed: 1.4, radius: 1.0, barY: 2.6, drop: .core, info: "鈍重だが一撃が重い。地面を叩いて衝撃波を放つ。硬い。")
        case .wisp: return KSpec(name: "精霊火", frail: .ice, hp: 50, dmg: 14, xp: 16, speed: 3.0, radius: 0.5, barY: 1.6, drop: .rune, info: "宙を漂いながら魔弾を撃つ。")
        case .warden: return KSpec(name: "石の守護者", frail: .fire, hp: 1500, dmg: 30, xp: 220, speed: 1.7, radius: 1.7, barY: 3, drop: .essence, info: "地割れ・落石・衝撃波。HP半分で従者を呼び、弱点が変わる。")
        case .queen: return KSpec(name: "氷結の女王", frail: .fire, hp: 1700, dmg: 26, xp: 420, speed: 2.4, radius: 1.2, barY: 3, drop: .essence, info: "氷の弾幕を操る。瞬間移動と螺旋弾に注意。")
        case .lord: return KSpec(name: "溶岩公", frail: .ice, hp: 1900, dmg: 34, xp: 700, speed: 2.5, radius: 1.8, barY: 3, drop: .essence, info: "溶岩だまり・突進・隕石。HP半分で激昂する。")
        case .broodmother: return KSpec(name: "蜘蛛女王", frail: .ice, hp: 2100, dmg: 32, xp: 950, speed: 2.8, radius: 1.5, barY: 3, drop: .essence, info: "毒だまりと糸の弾幕、子蜘蛛の大群を呼ぶ。")
        case .stormlord: return KSpec(name: "雷帝", frail: .fire, hp: 2300, dmg: 36, xp: 1300, speed: 3.0, radius: 1.4, barY: 3, drop: .essence, info: "落雷の連打と高速突進。避けきれない雷に備えよ。")
        case .lich: return KSpec(name: "死霊王", frail: .fire, hp: 2500, dmg: 38, xp: 1800, speed: 2.2, radius: 1.3, barY: 3, drop: .essence, info: "亡者を召喚し、呪いの弾幕を張る。")
        case .voidking: return KSpec(name: "虚空の主", frail: .fire, hp: 3200, dmg: 42, xp: 3000, speed: 2.8, radius: 1.8, barY: 3, drop: .essence, info: "全ての攻撃を操る最終ボス。フェーズごとに弱点が変わる。")
        }
    }
    var name: String { spec.name }
    var frail: Element { spec.frail }
    var baseHP: Float { spec.hp }
    var dmg: Float { spec.dmg }
    var xp: Int { spec.xp }
    var speed: Float { spec.speed }
    var radius: Float { spec.radius }
    var barY: Float { spec.barY }
    var drop: Mat? { spec.drop }
    var info: String { spec.info }
    func bossFrail(_ phase: Int) -> Element {
        switch self {
        case .warden, .queen: return phase == 1 ? .fire : .bolt
        case .lord: return phase == 1 ? .ice : .bolt
        case .broodmother: return phase == 1 ? .ice : .bolt
        case .stormlord: return phase == 1 ? .fire : .ice
        case .lich: return phase == 1 ? .fire : .bolt
        case .voidking: return phase == 1 ? .fire : .ice
        default: return frail
        }
    }
}

// MARK: - エリア

struct Area {
    let name: String
    let sub: String
    let element: Element
    let ore: Mat
    let boss: Kind
    let scale: Float
    let dmg: Float
    let recLv: Int
    let floorA: UIColor
    let floorB: UIColor
    let wall: UIColor
    let glow: UIColor
    let fog: UIColor
    let sun: UIColor
    let tint: UIColor
    let pool: [Kind]
    var mobMats: [Mat] { pool.compactMap { $0.drop }.filter { $0 != .essence } }

    static func c(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat) -> UIColor { UIColor(red: r, green: g, blue: b, alpha: 1) }
    static func of(_ i: Int) -> Area { all[min(max(i, 0), all.count - 1)] }

    static let all: [Area] = [
        Area(name: "古の坑道", sub: "遺跡の入口。鉄鉱石が採れる。", element: .plain, ore: .ore, boss: .warden,
             scale: 1, dmg: 1, recLv: 1,
             floorA: UIColor(white: 0.30, alpha: 1), floorB: UIColor(white: 0.25, alpha: 1), wall: c(0.30, 0.25, 0.20),
             glow: UIColor.orange, fog: c(0.07, 0.06, 0.06), sun: c(1, 0.93, 0.82), tint: c(0.35, 0.8, 0.4),
             pool: [.slime, .slime, .archer, .charger, .bat]),
        Area(name: "氷結窟", sub: "凍てつく洞窟。敵は氷に耐性。", element: .ice, ore: .crystal, boss: .queen,
             scale: 2.4, dmg: 1.7, recLv: 10,
             floorA: c(0.45, 0.58, 0.66), floorB: c(0.38, 0.50, 0.60), wall: c(0.30, 0.42, 0.55),
             glow: UIColor.cyan, fog: c(0.05, 0.09, 0.14), sun: c(0.8, 0.9, 1), tint: c(0.4, 0.8, 1),
             pool: [.slime, .archer, .charger, .bat, .mage, .knight, .wisp]),
        Area(name: "溶岩洞", sub: "灼熱の深部。敵は火に耐性。", element: .fire, ore: .magma, boss: .lord,
             scale: 4.6, dmg: 2.6, recLv: 22,
             floorA: c(0.28, 0.17, 0.14), floorB: c(0.22, 0.13, 0.11), wall: c(0.25, 0.12, 0.09),
             glow: c(1, 0.4, 0.1), fog: c(0.12, 0.04, 0.02), sun: c(1, 0.78, 0.6), tint: c(1, 0.45, 0.2),
             pool: [.slime, .archer, .charger, .bat, .mage, .knight, .knight, .bomber, .golem]),
        Area(name: "毒の沼地", sub: "瘴気の湿地。毒蜘蛛の巣窟。敵は火に耐性。", element: .fire, ore: .bog, boss: .broodmother,
             scale: 8, dmg: 3.6, recLv: 34,
             floorA: c(0.20, 0.28, 0.17), floorB: c(0.16, 0.24, 0.14), wall: c(0.14, 0.21, 0.13),
             glow: c(0.5, 1, 0.3), fog: c(0.04, 0.08, 0.04), sun: c(0.8, 1, 0.8), tint: c(0.5, 0.9, 0.3),
             pool: [.slime, .spider, .spider, .bat, .charger, .summoner, .bomber, .wisp]),
        Area(name: "雷鳴の塔", sub: "稲妻が走る天空の塔。敵は雷に耐性。", element: .bolt, ore: .volt, boss: .stormlord,
             scale: 13, dmg: 4.8, recLv: 46,
             floorA: c(0.30, 0.30, 0.42), floorB: c(0.24, 0.24, 0.36), wall: c(0.20, 0.20, 0.33),
             glow: UIColor.yellow, fog: c(0.05, 0.05, 0.12), sun: c(0.9, 0.9, 1), tint: c(0.95, 0.9, 0.3),
             pool: [.archer, .bat, .wisp, .wisp, .mage, .golem, .bomber, .knight]),
        Area(name: "亡者の墓所", sub: "死者が眠る地下墓地。敵は氷に耐性。", element: .ice, ore: .grave, boss: .lich,
             scale: 20, dmg: 6.2, recLv: 58,
             floorA: c(0.22, 0.22, 0.25), floorB: c(0.17, 0.17, 0.21), wall: c(0.15, 0.15, 0.20),
             glow: c(0.4, 0.95, 0.9), fog: c(0.03, 0.05, 0.06), sun: c(0.7, 0.85, 0.9), tint: c(0.7, 0.8, 0.9),
             pool: [.knight, .knight, .ghost, .ghost, .summoner, .mage, .spider, .golem]),
        Area(name: "虚空の深淵", sub: "世界の果て。最後の試練。", element: .plain, ore: .voidShard, boss: .voidking,
             scale: 32, dmg: 8, recLv: 70,
             floorA: c(0.12, 0.08, 0.20), floorB: c(0.09, 0.06, 0.16), wall: c(0.10, 0.06, 0.16),
             glow: c(0.7, 0.3, 1), fog: c(0.05, 0.02, 0.09), sun: c(0.8, 0.7, 1), tint: c(0.7, 0.3, 0.9),
             pool: [.ghost, .wisp, .golem, .summoner, .bomber, .mage, .knight, .charger, .spider])
    ]
}

enum RoomType: String {
    case battle, elite, treasure, mine, spring, altar, shop, puzzle, boss
    var name: String {
        switch self {
        case .battle: return "戦闘"
        case .elite: return "精鋭"
        case .treasure: return "宝物庫"
        case .mine: return "鉱脈"
        case .spring: return "癒しの泉"
        case .altar: return "血の祭壇"
        case .shop: return "放浪商人"
        case .puzzle: return "謎の間"
        case .boss: return "守護者の間"
        }
    }
    var icon: String {
        switch self {
        case .battle: return "⚔️"
        case .elite: return "👹"
        case .treasure: return "🎁"
        case .mine: return "⛏️"
        case .spring: return "⛲"
        case .altar: return "🩸"
        case .shop: return "🛒"
        case .puzzle: return "🧩"
        case .boss: return "💀"
        }
    }
    var desc: String {
        switch self {
        case .battle: return "敵を倒して素材を集める"
        case .elite: return "強敵。装備と魂片が落ちる"
        case .treasure: return "宝箱がある。ミミックに注意"
        case .mine: return "叩いて鉱石を掘る。魔物が寄ってくる"
        case .spring: return "HPを大きく回復できる"
        case .altar: return "HPを捧げて希少な装備を得る"
        case .shop: return "素材を売り、薬や装備を買える"
        case .puzzle: return "毎回変わる謎を解いて豪華報酬と近道を得る"
        case .boss: return "このエリアの主が待つ"
        }
    }
}

// MARK: - 職業

enum Job: Int, Codable, CaseIterable, Identifiable {
    case sword, bow, mage, priest
    var id: Int { rawValue }
    var name: String { ["剣士", "弓使い", "魔法使い", "僧侶"][rawValue] }
    var hp: Float { [160, 100, 90, 130][rawValue] }
    var damage: Float { [22, 16, 24, 15][rawValue] }
    var interval: Float { [0.42, 0.5, 0.85, 0.55][rawValue] }
    var skill: String { ["回転斬り", "五連射", "爆炎", "聖光"][rawValue] }
    var blurb: String {
        ["近接。3連撃の最後は全方位斬り。", "遠距離。矢は敵を貫通する。", "遠距離。着弾で爆発する範囲攻撃。", "遠距離。攻撃が当たるたびHPを回復。"][rawValue]
    }
    var skillDesc: String {
        ["周囲を薙ぎ払う", "5本の矢を扇状に放つ", "敵の密集地を爆破し炎上させる", "自身を大きく回復し周囲を浄化"][rawValue]
    }
    var color: UIColor { [UIColor.systemRed, UIColor.systemGreen, UIColor.systemPurple, UIColor.white][rawValue] }
}

// MARK: - 能力・装備スキル

enum Stat: Int, Codable, CaseIterable {
    case atk, hp, crit, critDmg, elem, drop, speed, steal, def, cdr, aspd, gold, exp, potion
    var name: String { ["攻撃", "体力", "会心率", "会心威力", "属性威力", "素材運", "移動", "吸収", "防御", "技冷却", "攻撃速度", "金運", "経験値", "薬効"][rawValue] }
    var range: ClosedRange<Float> {
        switch self {
        case .atk: return 4...9
        case .hp: return 4...9
        case .crit: return 2...5
        case .critDmg: return 8...18
        case .elem: return 4...9
        case .drop: return 5...12
        case .speed: return 2...5
        case .steal: return 1...2.5
        case .def: return 3...8
        case .cdr: return 3...7
        case .aspd: return 3...8
        case .gold: return 6...14
        case .exp: return 5...12
        case .potion: return 8...20
        }
    }
}

enum GSkill: String, Codable, CaseIterable {
    case chain, strike, burst, frost, pierce, vamp, rage, execute, rapid, overload
    case thorns, guardian, blast, regen, barrier, phantom
    case lucky, alchemist, greed, scholar, flow
    case reap, timeWarp, starfall, mirror
    var name: String {
        switch self {
        case .chain: return "連鎖雷"
        case .strike: return "追撃"
        case .burst: return "爆裂"
        case .frost: return "凍てつく刃"
        case .pierce: return "貫通"
        case .vamp: return "吸魂"
        case .rage: return "狂乱"
        case .execute: return "処刑"
        case .rapid: return "疾風"
        case .overload: return "過負荷"
        case .thorns: return "棘の鎧"
        case .guardian: return "不屈"
        case .blast: return "回避爆発"
        case .regen: return "再生"
        case .barrier: return "守護障壁"
        case .phantom: return "幻影"
        case .lucky: return "強運"
        case .alchemist: return "錬金術"
        case .greed: return "強欲"
        case .scholar: return "叡智"
        case .flow: return "加速詠唱"
        case .reap: return "魂狩り"
        case .timeWarp: return "時の歪み"
        case .starfall: return "流星"
        case .mirror: return "鏡の加護"
        }
    }
    var desc: String {
        switch self {
        case .chain: return "会心時、近くの敵2体へ雷が連鎖（威力60%）"
        case .strike: return "攻撃時15%で追加の一撃（威力70%）"
        case .burst: return "敵を倒すと爆発（周囲に威力120%）"
        case .frost: return "攻撃が20%で敵を鈍足にする"
        case .pierce: return "矢・魔弾の貫通+2、剣のリーチ+15%"
        case .vamp: return "敵を倒すとHPが4%回復"
        case .rage: return "HP50%以下で与ダメージ+25%"
        case .execute: return "HP30%以下の敵へ与ダメージ+40%"
        case .rapid: return "攻撃速度+20%"
        case .overload: return "10回目の攻撃が必ず3倍ダメージ"
        case .thorns: return "被弾時、周囲の敵に反撃ダメージ（威力150%）"
        case .guardian: return "致死ダメージを1出撃に1度だけ耐え、HP30%回復"
        case .blast: return "回避の開始位置で爆発（威力120%）"
        case .regen: return "毎秒最大HPの1%を回復"
        case .barrier: return "部屋の開始時に最大HP20%のバリアを展開"
        case .phantom: return "回避のクールダウン-30%、無敵時間延長"
        case .lucky: return "装備ドロップ率2倍、素材運+25%"
        case .alchemist: return "回復薬の効果+50%、20%で消費しない"
        case .greed: return "獲得ゴールド+30%"
        case .scholar: return "獲得経験値+25%"
        case .flow: return "敵を倒すたび、技のクールダウンが1秒短縮"
        case .reap: return "敵を倒すたび与ダメージ+1%（最大30%、出撃中）"
        case .timeWarp: return "全てのクールダウンが40%速く進む"
        case .starfall: return "8秒ごとに最寄りの敵へ流星が落ちる（威力300%）"
        case .mirror: return "10%の確率で被ダメージを無効化"
        }
    }
    var slot: Slot {
        switch self {
        case .chain, .strike, .burst, .frost, .pierce, .vamp, .rage, .execute, .rapid, .overload, .reap, .starfall: return .weapon
        case .thorns, .guardian, .blast, .regen, .barrier, .phantom, .mirror: return .armor
        default: return .charm
        }
    }
    var isUnique: Bool { self == .reap || self == .timeWarp || self == .starfall || self == .mirror }
    static func pool(_ s: Slot) -> [GSkill] { allCases.filter { $0.slot == s.skillBase && !$0.isUnique } }
}

struct Stats {
    var v = [Float](repeating: 0, count: Stat.allCases.count)
    var flatAtk: Float = 0
    var flatDef: Float = 0
    var flatHP: Float = 0
    var element = Element.plain
    var skills = Set<String>()
    subscript(_ s: Stat) -> Float {
        get { v[s.rawValue] }
        set { v[s.rawValue] = newValue }
    }
    func has(_ k: GSkill) -> Bool { skills.contains(k.rawValue) }
}

struct Perk: Identifiable {
    let id: String
    let name: String
    let stat: Stat
    let per: Float
    let max: Int
    var desc: String { "\(stat.name) +\(String(format: "%g", per))% / Lv" }
    static func cost(_ level: Int) -> Int { 1 + level / 5 }
    static let all: [Perk] = [
        Perk(id: "atk", name: "攻撃強化", stat: .atk, per: 5, max: 20),
        Perk(id: "hp", name: "生命力", stat: .hp, per: 5, max: 20),
        Perk(id: "crit", name: "鋭い眼", stat: .crit, per: 1.5, max: 20),
        Perk(id: "critDmg", name: "会心の極み", stat: .critDmg, per: 6, max: 20),
        Perk(id: "elem", name: "属性熟練", stat: .elem, per: 5, max: 20),
        Perk(id: "def", name: "鉄壁", stat: .def, per: 4, max: 20),
        Perk(id: "aspd", name: "手数", stat: .aspd, per: 2.5, max: 10),
        Perk(id: "speed", name: "俊足", stat: .speed, per: 3, max: 10),
        Perk(id: "cdr", name: "技の冴え", stat: .cdr, per: 3, max: 10),
        Perk(id: "steal", name: "吸収", stat: .steal, per: 0.6, max: 10),
        Perk(id: "drop", name: "採集の心得", stat: .drop, per: 6, max: 10),
        Perk(id: "gold", name: "商才", stat: .gold, per: 6, max: 10),
        Perk(id: "exp", name: "修練", stat: .exp, per: 5, max: 10),
        Perk(id: "potion", name: "薬師", stat: .potion, per: 8, max: 10)
    ]
}

// MARK: - 装備

enum Slot: Int, Codable, CaseIterable {
    case weapon, armor, charm, head, arms, legs, feet
    static var allCases: [Slot] { [.weapon, .head, .armor, .arms, .legs, .feet, .charm] }
    var name: String { ["武器", "胴", "護符", "頭", "腕", "脚", "足"][rawValue] }
    var part: String { ["weapon", "armor", "charm", "head", "arms", "legs", "feet"][rawValue] }
    var skillBase: Slot { [.weapon, .armor, .charm, .charm, .weapon, .armor, .armor][rawValue] }
}

struct Affix: Codable, Hashable {
    var stat: Stat
    var value: Float
}

func fmt(_ v: Float) -> String { String(format: "%.1f", v) }

extension KeyedDecodingContainer {
    /// キーが無い・型が違う場合は既定値を返す（旧セーブ互換）
    func get<T: Decodable>(_ k: Key, _ d: T) -> T { (try? decodeIfPresent(T.self, forKey: k)) ?? d }
}

// MARK: - ダンジョン限定の激レア（ユニーク）装備

struct UniqueDef {
    let id: String
    let name: String
    let slot: Slot
    let element: Element
    let area: Int
    let source: Int          // 0 守護者 / 1 精鋭 / 2 謎の間 / 3 宝箱
    let rate: Float
    let skills: [GSkill]
    let affixes: [Affix]
    let flavor: String
    var sourceText: String {
        let a = Area.of(area).name
        let pct = String(format: "%.1f", rate * 100)
        switch source {
        case 0: return "\(a)の守護者を倒す（\(pct)%・10回外すと確定）"
        case 1: return "\(a)の精鋭を倒す（\(pct)%）"
        case 2: return "\(a)の謎の間の宝箱（\(pct)%）"
        default: return "\(a)の宝箱（\(pct)%）"
        }
    }
    static func a(_ s: Stat, _ v: Float) -> Affix { Affix(stat: s, value: v) }
    static let all: [UniqueDef] = [
        UniqueDef(id: "u_pick", name: "坑夫の黄金つるはし", slot: .weapon, element: .plain, area: 0, source: 3, rate: 0.03, skills: [.strike, .rapid], affixes: [a(.atk, 20), a(.drop, 20), a(.gold, 20)], flavor: "坑道の宝箱に眠る伝説のつるはし。"),
        UniqueDef(id: "u_warden", name: "巨像の砕拳剣", slot: .weapon, element: .plain, area: 0, source: 0, rate: 0.06, skills: [.overload, .reap], affixes: [a(.atk, 30), a(.critDmg, 40), a(.crit, 6)], flavor: "石の守護者の核から削り出された。"),
        UniqueDef(id: "u_sage", name: "賢者の古環", slot: .charm, element: .plain, area: 0, source: 2, rate: 0.05, skills: [.scholar, .flow], affixes: [a(.exp, 35), a(.cdr, 18), a(.hp, 15)], flavor: "謎を解いた者だけが手にする知恵の輪。"),
        UniqueDef(id: "u_queen", name: "氷女王の涙刃", slot: .weapon, element: .ice, area: 1, source: 0, rate: 0.06, skills: [.frost, .chain], affixes: [a(.elem, 35), a(.crit, 8), a(.aspd, 12)], flavor: "女王が流した最後の涙が凍った刃。"),
        UniqueDef(id: "u_frost", name: "凍土の外套", slot: .armor, element: .plain, area: 1, source: 1, rate: 0.02, skills: [.thorns, .barrier], affixes: [a(.def, 40), a(.hp, 25), a(.steal, 2)], flavor: "決して溶けない氷でできた外套。"),
        UniqueDef(id: "u_lord", name: "溶岩公の炎刃", slot: .weapon, element: .fire, area: 2, source: 0, rate: 0.06, skills: [.burst, .execute, .starfall], affixes: [a(.atk, 40), a(.elem, 40), a(.critDmg, 50)], flavor: "触れれば焼ける、燃え続ける大剣。"),
        UniqueDef(id: "u_hearth", name: "竈の守護鎧", slot: .armor, element: .plain, area: 2, source: 2, rate: 0.05, skills: [.regen, .guardian], affixes: [a(.def, 45), a(.hp, 35)], flavor: "炎の謎を解いた者へ贈られる鎧。"),
        UniqueDef(id: "u_brood", name: "女王蜘蛛の毒牙", slot: .weapon, element: .plain, area: 3, source: 0, rate: 0.06, skills: [.strike, .vamp, .overload], affixes: [a(.atk, 45), a(.steal, 4), a(.aspd, 15)], flavor: "牙に滴る毒が命を吸う。"),
        UniqueDef(id: "u_storm", name: "雷帝の戦剣", slot: .weapon, element: .bolt, area: 4, source: 0, rate: 0.06, skills: [.chain, .rapid, .timeWarp], affixes: [a(.atk, 50), a(.elem, 45), a(.aspd, 20)], flavor: "振るたびに雷鳴が轟く。"),
        UniqueDef(id: "u_volt", name: "雷晶の護符", slot: .charm, element: .plain, area: 4, source: 1, rate: 0.02, skills: [.lucky, .timeWarp], affixes: [a(.drop, 40), a(.gold, 30), a(.cdr, 15)], flavor: "雷帝の側近が持っていた護符。"),
        UniqueDef(id: "u_lich", name: "死霊王の大鎌", slot: .weapon, element: .ice, area: 5, source: 0, rate: 0.06, skills: [.vamp, .reap, .execute], affixes: [a(.atk, 55), a(.critDmg, 60), a(.steal, 5)], flavor: "魂を刈るたびに力を増す。"),
        UniqueDef(id: "u_shroud", name: "亡者の外套", slot: .armor, element: .plain, area: 5, source: 2, rate: 0.05, skills: [.phantom, .mirror], affixes: [a(.def, 50), a(.speed, 15), a(.hp, 30)], flavor: "亡者の謎を解いた者を死が避ける。"),
        UniqueDef(id: "u_void", name: "虚空の神剣", slot: .weapon, element: .plain, area: 6, source: 0, rate: 0.05, skills: [.rage, .reap, .starfall], affixes: [a(.atk, 70), a(.crit, 12), a(.critDmg, 80), a(.elem, 40)], flavor: "世界の果てで鍛えられた究極の一振り。"),
        UniqueDef(id: "u_compass", name: "虚空の羅針盤", slot: .charm, element: .plain, area: 6, source: 3, rate: 0.03, skills: [.greed, .lucky, .scholar], affixes: [a(.gold, 50), a(.drop, 50), a(.exp, 40)], flavor: "財宝の在り処を指し示す。"),
        UniqueDef(id: "u_crown", name: "深淵王の宝冠", slot: .armor, element: .plain, area: 6, source: 2, rate: 0.05, skills: [.mirror, .barrier, .regen], affixes: [a(.def, 60), a(.hp, 50), a(.cdr, 20)], flavor: "深淵の謎を解いた者への王冠。")
    ]
    static func find(_ id: String?) -> UniqueDef? {
        guard let id = id else { return nil }
        return all.first { $0.id == id }
    }
}

struct Gear: Codable, Identifiable {
    var id = UUID()
    var slot: Slot
    var tier: Int
    var rarity: Int
    var element: Element
    var plus = 0
    var affixes: [Affix]
    var skills: [String] = []
    var roll: Float
    var locked = false
    var uid: String? = nil
    var wtype: Int? = nil     // 武器種 0剣 1弓 2杖 3聖具（旧装備はnil＝剣）
    var typeTag: String { ["剣", "弓", "杖", "聖具"][min(max(wtype ?? 0, 0), 3)] }
    static func randomType() -> Int { [0, 0, 1, 1, 2, 3].randomElement()! }
    var iv: Int? = nil        // 個体値0〜100（旧装備はnil＝標準）
    var core: Bool? = nil     // 王核で鍛えた装備

    var ivValue: Int { iv ?? 50 }
    var ivRank: String { ivValue >= 95 ? "S" : ivValue >= 80 ? "A" : ivValue >= 55 ? "B" : ivValue >= 30 ? "C" : "D" }
    var ivText: String { "個体値 \(ivValue)（\(ivRank)）性能\(85 + ivValue * 30 / 100)%" }

    enum CodingKeys: String, CodingKey { case id, slot, tier, rarity, element, plus, affixes, skills, roll, locked, uid, iv, core, wtype }

    static let rarityNames = ["並", "良", "希少", "英雄", "伝説", "神話"]
    static let rarityColors: [UIColor] = [UIColor(white: 0.78, alpha: 1), UIColor.systemGreen, UIColor.systemBlue, UIColor.systemPurple, UIColor.systemOrange, UIColor.systemPink]
    static let prefixes = ["", "烈火の", "氷結の", "雷鳴の"]
    static let bases: [[String]] = [
        ["鉄の古刃", "蒼晶の刃", "熔岩の大刃", "毒蛇の牙刀", "雷帝の戦剣", "亡者の鎌刃", "虚空の神剣"],
        ["鉄の鎧", "氷晶の鎧", "熔鋼の鎧", "毒沼の外套", "雷鳴の鎧", "墓守の甲冑", "虚空の纏い"],
        ["古びた護符", "霜の護符", "炎の護符", "蜘蛛糸の護符", "雷晶の護符", "呪骨の護符",  "虚空の護符"],
        ["鉄の兜", "氷晶の兜", "熔鋼の兜", "毒蛇の頭巾", "雷帝の冠", "亡者の面頬", "虚空の兜"],
        ["鉄の手甲", "氷晶の手甲", "熔鋼の手甲", "毒蛇の手袋", "雷帝の籠手", "亡者の手甲", "虚空の籠手"],
        ["鉄の脚甲", "氷晶の脚甲", "熔鋼の脚甲", "毒蛇の脚衣", "雷帝の脚甲", "亡者の脚甲", "虚空の脚甲"],
        ["鉄の靴", "氷晶の靴", "熔鋼の靴", "毒蛇の靴", "雷帝の戦靴", "亡者の靴", "虚空の靴"]
    ]
    static let baseA: [Float] = [8, 5, 30, 1.5, 1, 1.25, 1]
    static let baseB: [Float] = [12, 7, 35, 2.1, 1.4, 1.75, 1.4]

    var def: UniqueDef? { UniqueDef.find(uid) }
    var baseName: String {
        if let d = def { return d.name }
        return Gear.prefixes[element.rawValue] + Gear.bases[slot.rawValue][min(max(tier, 0), 6)]
    }
    var name: String { (core == true ? "王核の" : "") + baseName }
    var color: Color { Color(Gear.rarityColors[min(rarity, 5)]) }
    var uiColor: UIColor { Gear.rarityColors[min(rarity, 5)] }
    var rarityName: String { Gear.rarityNames[min(rarity, 5)] }
    var baseValue: Float {
        let b = Gear.baseA[slot.rawValue] + Float(tier) * Gear.baseB[slot.rawValue]
        return b * (1 + Float(rarity) * 0.3) * (1 + Float(plus) * 0.12) * roll
            * (0.85 + Float(ivValue) * 0.003) * (core == true ? 1.2 : 1)
    }
    var mainLabel: String { ["攻撃力", "防御力", "体力", "防御力", "防御力", "防御力", "防御力"][slot.rawValue] }
    var mainText: String { slot == .charm ? "体力 +\(Int(baseValue))" : "\(mainLabel) \(Int(baseValue))" }
    var affixText: String { affixes.map { "\($0.stat.name)+\(fmt($0.value))%" }.joined(separator: "　") }
    var skillList: [GSkill] { skills.compactMap { GSkill(rawValue: $0) } }
    var score: Int { rarity * 1000 + tier * 100 + plus * 5 + skills.count * 50 }
    var scrapGold: Int { (10 + rarity * 20) * (tier + 1) + plus * 15 }
    var scrapOre: Int { 1 + rarity + plus / 2 }
    var buyPrice: Int {
        let base = Float(120 + rarity * rarity * 140 + skills.count * 150) * Float(tier + 1)
        return Int(base * (1 + Float(plus) * 0.15))
    }
    /// 売値は分解の金額の2倍（制作→売却の金策を防ぐため低めに固定）
    var sellPrice: Int { max(5, scrapGold * 2) }

    static func skillCount(_ rarity: Int) -> Int { rarity >= 4 ? 2 : (rarity >= 2 ? 1 : 0) }

    static func rollAffixes(_ count: Int, _ tier: Int) -> [Affix] {
        var pool = Stat.allCases.shuffled()
        var list: [Affix] = []
        for _ in 0..<min(count, pool.count) {
            let s = pool.removeLast()
            let raw = Float.random(in: s.range) * (1 + Float(tier) * 0.3)
            list.append(Affix(stat: s, value: (raw * 10).rounded() / 10))
        }
        return list
    }
    static func rollSkills(_ slot: Slot, _ count: Int) -> [String] {
        var pool = GSkill.pool(slot).shuffled()
        var out: [String] = []
        for _ in 0..<count where !pool.isEmpty { out.append(pool.removeLast().rawValue) }
        return out
    }

    static func make(_ slot: Slot, tier: Int, rarity: Int, element: Element) -> Gear {
        let el: Element = slot == .weapon ? element : .plain
        return Gear(slot: slot, tier: tier, rarity: rarity, element: el, affixes: rollAffixes(slot.rawValue >= 3 ? (rarity + 1) / 2 : rarity, tier),
                    skills: rollSkills(slot, skillCount(rarity)), roll: Float.random(in: 0.92...1.08))
    }
    static func unique(_ d: UniqueDef) -> Gear {
        var g = Gear(slot: d.slot, tier: d.area, rarity: 5, element: d.element, affixes: d.affixes.map { Affix(stat: $0.stat, value: $0.value * (1 + Float(d.area) * 0.15)) },
                     skills: d.skills.map { $0.rawValue }, roll: 1.05)
        g.uid = d.id
        return g
    }

    static func rollRarity(_ w: [Float]) -> Int {
        let total = w.reduce(0, +)
        var r = Float.random(in: 0..<max(total, 0.001))
        for (i, x) in w.enumerated() {
            if r < x { return i }
            r -= x
        }
        return 0
    }
    /// 敵レベルが高いほど高レアに寄せる
    static func shifted(_ w: [Float], level: Int) -> [Float] {
        let b = Float(min(40, level / 2)) * 0.02
        var out = w
        for i in 0..<out.count { out[i] = w[i] * (1 + b * Float(i)) }
        return out
    }
}

extension Gear {
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.get(.id, UUID())
        slot = c.get(.slot, Slot.weapon)
        tier = c.get(.tier, 0)
        rarity = c.get(.rarity, 0)
        element = c.get(.element, Element.plain)
        plus = c.get(.plus, 0)
        affixes = c.get(.affixes, [Affix]())
        skills = c.get(.skills, [String]())
        roll = c.get(.roll, Float(1))
        locked = c.get(.locked, false)
        uid = c.get(.uid, String?.none)
        iv = c.get(.iv, Int?.none)
        wtype = c.get(.wtype, Int?.none)
        core = c.get(.core, Bool?.none)
    }
}

struct Recipe {
    var mats: [(Mat, Int)]
    var gold: Int
}

// MARK: - セーブデータ

struct Progress: Codable {
    var level = 1, xp = 0, points = 0, gold = 0, potions = 3, souls = 0
    var mats: [String: Int] = [:]
    var gear: [Gear] = []
    var eqW: UUID?
    var eqA: UUID?
    var eqC: UUID?
    var eqHead: UUID?
    var eqArms: UUID?
    var eqLegs: UUID?
    var eqFeet: UUID?
    var perks: [String: Int] = [:]
    var skills: [String: Int] = [:]    // スキルツリー追加分（perksは既存のまま）
    var kills: [String: Int] = [:]
    var maxLv: [String: Int] = [:]
    var cleared = 0
    var depth = 0
    var clears = 0
    var job = 0
    var bestDPS = 0
    var runs = 0
    var shop: [Gear] = []
    var pvpWins = 0
    var pvpLosses = 0
    var uniques: [String] = []
    var arrows = 10
    var artifacts: [ArtifactItem] = []
    var artSlots: [UUID?] = [nil, nil, nil]
    var artGiven = false
    var hiMats: [String: Int] = [:]   // 上質・極上（標準は従来の mats）
    var cores: [String: Int] = [:]    // ボス限定の王核（キーはエリア番号）
    var pity = 0
    var puzzles = 0

    enum CodingKeys: String, CodingKey {
        case level, xp, arrows, artifacts, artSlots, artGiven, hiMats, cores, points, gold, potions, souls, mats, gear, eqW, eqA, eqC, eqHead, eqArms, eqLegs, eqFeet, perks, skills, kills, maxLv
        case cleared, depth, clears, job, bestDPS, runs, shop, pvpWins, pvpLosses, uniques, pity, puzzles
    }

    static let maxLevel = 80
    static let key = "relickeep.save.v3"
    static func load() -> Progress {
        if let d = UserDefaults.standard.data(forKey: key), let p = try? JSONDecoder().decode(Progress.self, from: d) {
            var q = p
            if q.shop.isEmpty { q.rollShop() }
            return q
        }
        return fresh()
    }
    static func fresh() -> Progress {
        var p = Progress()
        let w = Gear.make(.weapon, tier: 0, rarity: 0, element: .plain)
        let a = Gear.make(.armor, tier: 0, rarity: 0, element: .plain)
        p.gear = [w, a]; p.eqW = w.id; p.eqA = a.id
        p.gold = 150
        p.rollShop()
        return p
    }
    func save() {
        if let d = try? JSONEncoder().encode(self) { UserDefaults.standard.set(d, forKey: Progress.key) }
    }

    var tierMax: Int { min(cleared, Area.all.count - 1) }
    var xpNeed: Int { 50 + level * level * 4 }
    func count(_ m: Mat) -> Int { mats[m.rawValue] ?? 0 }
    mutating func add(_ m: Mat, _ n: Int) { mats[m.rawValue, default: 0] = max(0, (mats[m.rawValue] ?? 0) + n) }
    func equipped(_ s: Slot) -> Gear? {
        let id = self[keyPath: Progress.eqPath(s)]
        guard let want = id else { return nil }
        return gear.first { $0.id == want }
    }
    func isEquipped(_ g: Gear) -> Bool { Slot.allCases.contains { self[keyPath: Progress.eqPath($0)] == g.id } }
    static func eqPath(_ s: Slot) -> WritableKeyPath<Progress, UUID?> {
        switch s {
        case .weapon: return \Progress.eqW
        case .armor: return \Progress.eqA
        case .charm: return \Progress.eqC
        case .head: return \Progress.eqHead
        case .arms: return \Progress.eqArms
        case .legs: return \Progress.eqLegs
        case .feet: return \Progress.eqFeet
        }
    }
    mutating func equip(_ g: Gear) { self[keyPath: Progress.eqPath(g.slot)] = g.id; if g.slot == .weapon { job = g.wtype ?? 0 } }
    mutating func unequip(_ s: Slot) { if s != .weapon { self[keyPath: Progress.eqPath(s)] = nil } }
    /// 装備中のシリーズ（ティア）ごとの部位数
    var setCounts: [Int: Int] {
        var c: [Int: Int] = [:]
        for s in Slot.allCases { if let g = equipped(s) { c[min(max(g.tier, 0), 6), default: 0] += 1 } }
        return c
    }
    func rank(_ k: Kind) -> Int {
        let n = kills[k.rawValue] ?? 0
        if n >= 150 { return 3 }
        if n >= 50 { return 2 }
        if n >= 10 { return 1 }
        return 0
    }
    mutating func record(_ k: Kind, level: Int) {
        kills[k.rawValue, default: 0] += 1
        if level > (maxLv[k.rawValue] ?? 0) { maxLv[k.rawValue] = level }
    }
    func perkLevel(_ id: String) -> Int { perks[id] ?? 0 }
    func skillLv(_ id: String) -> Int { skills[id] ?? 0 }

    func stats() -> Stats {
        var s = Stats()
        for slot in Slot.allCases {
            guard let g = equipped(slot) else { continue }
            switch slot {
            case .weapon: s.flatAtk += g.baseValue; s.element = g.element
            case .armor, .head, .arms, .legs, .feet: s.flatDef += g.baseValue
            case .charm: s.flatHP += g.baseValue
            }
            for a in g.affixes { s[a.stat] += a.value }
            for k in g.skills { s.skills.insert(k) }
        }
        for (t, n) in setCounts {
            let b = SetBonus.all[t]
            if n >= 2 { s[b.two.0] += b.two.1 }
            if n >= 4 { s.skills.insert(b.four.rawValue) }
            if n >= 6 { s[b.six.0] += b.six.1 }
        }
        for p in Perk.all { s[p.stat] += Float(perkLevel(p.id)) * p.per }
        s[.crit] += Float(skillLv("critical"))
        if s.has(.lucky) { s[.drop] += 25 }
        return s
    }
    func power(_ job: Job, _ s: Stats) -> Float {
        (job.damage + s.flatAtk) * (1 + Float(level - 1) * 0.05) * (1 + s[.atk] / 100)
    }
    func maxHP(_ job: Job, _ s: Stats) -> Float {
        (job.hp * (1 + Float(level - 1) * 0.05) + s.flatHP) * (1 + s[.hp] / 100)
    }

    /// 追加した装備自身は自動分解されない（上限150）
    mutating func addGear(_ g: Gear) {
        gear.append(g)
        while gear.count > 150 {
            let cand = gear.filter { $0.id != g.id && !isEquipped($0) && !$0.locked && $0.uid == nil }.sorted { $0.score < $1.score }
            guard let w = cand.first else { break }
            dismantle(w.id)
        }
    }
    mutating func dismantle(_ id: UUID) {
        guard let i = gear.firstIndex(where: { $0.id == id }) else { return }
        let g = gear[i]
        if isEquipped(g) || g.locked { return }
        gold += g.scrapGold
        add(Area.of(g.tier).ore, g.scrapOre)
        gear.remove(at: i)
    }
    mutating func sellGear(_ id: UUID) {
        guard let i = gear.firstIndex(where: { $0.id == id }) else { return }
        let g = gear[i]
        if isEquipped(g) || g.locked { return }
        gold += g.sellPrice
        gear.remove(at: i)
    }
    mutating func toggleLock(_ id: UUID) {
        if let i = gear.firstIndex(where: { $0.id == id }) { gear[i].locked.toggle() }
    }
    func enhanceCost(_ g: Gear) -> (gold: Int, ore: Int) {
        ((40 + g.plus * 40) * (g.tier + 1), 4 + g.plus * 3)
    }
    @discardableResult
    mutating func enhance(_ id: UUID) -> Bool {
        guard let i = gear.firstIndex(where: { $0.id == id }), gear[i].plus < 10 else { return false }
        let c = enhanceCost(gear[i])
        let ore = Area.of(gear[i].tier).ore
        guard gold >= c.gold, count(ore) >= c.ore else { return false }
        gold -= c.gold; add(ore, -c.ore); gear[i].plus += 1
        return true
    }
    func rerollAffixCost(_ g: Gear) -> (gold: Int, souls: Int) { (150 * (g.tier + 1) + g.plus * 30, 2 + g.rarity) }
    func rerollSkillCost(_ g: Gear) -> (gold: Int, souls: Int) { (300 * (g.tier + 1), 6 + g.rarity * 2) }
    func ascendCost(_ g: Gear) -> (gold: Int, souls: Int, ess: Int) { (600 * (g.tier + 1), 10 + g.rarity * 6, 2 + g.rarity * 2) }
    @discardableResult
    mutating func rerollAffix(_ id: UUID) -> Bool {
        guard let i = gear.firstIndex(where: { $0.id == id }), gear[i].rarity > 0, gear[i].uid == nil else { return false }
        let c = rerollAffixCost(gear[i])
        guard gold >= c.gold, souls >= c.souls else { return false }
        gold -= c.gold; souls -= c.souls
        gear[i].affixes = Gear.rollAffixes(gear[i].rarity, gear[i].tier)
        return true
    }
    @discardableResult
    mutating func rerollSkill(_ id: UUID) -> Bool {
        guard let i = gear.firstIndex(where: { $0.id == id }), Gear.skillCount(gear[i].rarity) > 0, gear[i].uid == nil else { return false }
        let c = rerollSkillCost(gear[i])
        guard gold >= c.gold, souls >= c.souls else { return false }
        gold -= c.gold; souls -= c.souls
        gear[i].skills = Gear.rollSkills(gear[i].slot, Gear.skillCount(gear[i].rarity))
        return true
    }
    @discardableResult
    mutating func ascend(_ id: UUID) -> Bool {
        guard let i = gear.firstIndex(where: { $0.id == id }), gear[i].rarity < 4, gear[i].uid == nil else { return false }
        let c = ascendCost(gear[i])
        guard gold >= c.gold, souls >= c.souls, count(.essence) >= c.ess else { return false }
        gold -= c.gold; souls -= c.souls; add(.essence, -c.ess)
        gear[i].rarity += 1
        gear[i].affixes = Gear.rollAffixes(gear[i].rarity, gear[i].tier)
        gear[i].skills = Gear.rollSkills(gear[i].slot, Gear.skillCount(gear[i].rarity))
        return true
    }

    static func recipe(_ slot: Slot, _ tier: Int, _ element: Element, fine: Bool) -> Recipe {
        let t = min(max(tier, 0), Area.all.count - 1)
        var m: [(Mat, Int)] = [(Area.all[t].ore, 10 + t * 2)]
        switch slot {
        case .weapon: m.append((Mat.fang, 4))
        case .armor:
            if t == 0 { m.append((Mat.slime, 6)) } else { m.append((Mat.plate, 4)) }
        case .head, .arms, .legs, .feet:
            if t == 0 { m.append((Mat.slime, 4)) } else { m.append((Mat.plate, 3)) }
        case .charm:
            m.append((Mat.feather, 5)); m.append((Mat.wing, 3))
        }
        if t >= 3 { m.append((Mat.rune, 3)) }
        var core = 0
        if slot == .weapon && element != .plain { core += 1 }
        if fine { core += 2; m.append((Mat.essence, 1)) }
        if core > 0 { m.append((Mat.core, core)) }
        return Recipe(mats: m, gold: 80 * (t + 1) * (fine ? 2 : 1))
    }
    func canPay(_ r: Recipe) -> Bool {
        if gold < r.gold { return false }
        for (m, n) in r.mats where count(m) < n { return false }
        return true
    }
    func count(_ m: Mat, grade: Int) -> Int { grade == 0 ? count(m) : hiMats["\(m.rawValue)#\(grade)"] ?? 0 }
    mutating func add(_ m: Mat, _ n: Int, grade: Int) {
        if grade == 0 { add(m, n) } else { hiMats["\(m.rawValue)#\(grade)"] = max(0, count(m, grade: grade) + n) }
    }
    mutating func sellMat(_ m: Mat, grade: Int) {
        guard count(m, grade: grade) > 0 else { return }
        add(m, -1, grade: grade); gold += m.value * (grade == 2 ? 8 : 3)
    }
    func coreCount(_ area: Int) -> Int { cores["\(area)"] ?? 0 }
    func canCraft(_ r: Recipe, tier: Int, grade: Int, core: Bool) -> Bool {
        gold >= r.gold && r.mats.allSatisfy { count($0.0, grade: grade) >= $0.1 } && (!core || coreCount(tier) > 0)
    }
    @discardableResult
    mutating func craft(_ slot: Slot, _ tier: Int, _ element: Element, fine: Bool, grade: Int = 0, core: Bool = false, wtype: Int = 0) -> Gear? {
        let t = min(max(tier, 0), tierMax)
        let r = Progress.recipe(slot, t, element, fine: fine)
        guard canCraft(r, tier: t, grade: grade, core: core) else { return nil }
        gold -= r.gold
        for (m, n) in r.mats { add(m, -n, grade: grade) }
        if core { cores["\(t)"] = coreCount(t) - 1 }
        let w: [Float] = fine ? [0, 22, 45, 28, 5] : [48, 33, 15, 4, 0]
        let rarity = core ? 4 : min(4, Gear.rollRarity(w) + grade)
        var g = Gear.make(slot, tier: t, rarity: rarity, element: element)
        g.iv = Int.random(in: (core ? 70 : grade * 30)...100)
        if core { g.core = true }
        if slot == .weapon { g.wtype = wtype }
        addGear(g)
        return g
    }
    /// 調合：金20＋粘液2（購入の60より常に安い）
    @discardableResult
    mutating func brew() -> Bool {
        guard gold >= 20, count(.slime) >= 2 else { return false }
        gold -= 20; add(.slime, -2); potions += 1
        return true
    }

    // 商人
    mutating func rollShop() {
        let hi = tierMax
        var list: [Gear] = []
        for _ in 0..<8 {
            let t = max(0, hi - Int.random(in: 0...1))
            let slot = Slot.allCases.randomElement() ?? .weapon
            let el = Element.allCases[Int.random(in: 0..<4)]
            list.append(Gear.make(slot, tier: t, rarity: Gear.rollRarity([18, 34, 30, 14, 4]), element: el))
        }
        shop = list.sorted { $0.score < $1.score }
    }
    mutating func buyGear(_ id: UUID) {
        guard let i = shop.firstIndex(where: { $0.id == id }) else { return }
        let g = shop[i]
        guard gold >= g.buyPrice else { return }
        gold -= g.buyPrice
        shop.remove(at: i)
        addGear(g)
    }
    mutating func sellMat(_ m: Mat, _ n: Int) {
        guard n > 0 else { return }
        let k = min(n, count(m))
        guard k > 0 else { return }
        add(m, -k); gold += k * m.value
    }
    var potionPrice: Int { 60 }
    mutating func buyPotion() {
        guard gold >= potionPrice else { return }
        gold -= potionPrice; potions += 1
    }

    mutating func buyPerk(_ p: Perk) {
        let l = perkLevel(p.id)
        let c = Perk.cost(l)
        guard l < p.max, points >= c else { return }
        points -= c; perks[p.id] = l + 1
    }
    var resetCost: Int { 50 * level }
    mutating func resetPerks() {
        guard gold >= resetCost else { return }
        var refund = 0
        for p in Perk.all {
            for l in 0..<perkLevel(p.id) { refund += Perk.cost(l) }
        }
        for n in SkillTree.extra { for l in 0..<skillLv(n.id) { refund += n.cost(l) } }
        gold -= resetCost; points += refund; perks = [:]; skills = [:]
    }
}

extension Progress {
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        level = max(1, c.get(.level, 1)); xp = c.get(.xp, 0); points = c.get(.points, 0)
        gold = c.get(.gold, 0); potions = c.get(.potions, 3); souls = c.get(.souls, 0)
        mats = c.get(.mats, [String: Int]())
        gear = c.get(.gear, [Gear]())
        arrows = c.get(.arrows, 10); artifacts = c.get(.artifacts, [ArtifactItem]()); artSlots = c.get(.artSlots, [UUID?](repeating: nil, count: 3)); artGiven = c.get(.artGiven, false); hiMats = c.get(.hiMats, [String: Int]()); cores = c.get(.cores, [String: Int]())
        eqW = c.get(.eqW, UUID?.none); eqA = c.get(.eqA, UUID?.none); eqC = c.get(.eqC, UUID?.none)
        eqHead = c.get(.eqHead, UUID?.none); eqArms = c.get(.eqArms, UUID?.none)
        eqLegs = c.get(.eqLegs, UUID?.none); eqFeet = c.get(.eqFeet, UUID?.none)
        perks = c.get(.perks, [String: Int]()); skills = c.get(.skills, [String: Int]()); kills = c.get(.kills, [String: Int]())
        maxLv = c.get(.maxLv, [String: Int]())
        cleared = c.get(.cleared, 0); depth = c.get(.depth, 0); clears = c.get(.clears, 0)
        job = c.get(.job, 0); bestDPS = c.get(.bestDPS, 0); runs = c.get(.runs, 0)
        shop = c.get(.shop, [Gear]())
        pvpWins = c.get(.pvpWins, 0); pvpLosses = c.get(.pvpLosses, 0)
        uniques = c.get(.uniques, [String]()); pity = c.get(.pity, 0); puzzles = c.get(.puzzles, 0)
    }
}

// MARK: - シリーズのセットボーナス（2・4・6部位）

struct SetBonus {
    let name: String
    let two: (Stat, Float)
    let four: GSkill
    let six: (Stat, Float)
    static let all: [SetBonus] = [
        SetBonus(name: "鉄", two: (.def, 10), four: .guardian, six: (.hp, 15)),
        SetBonus(name: "氷晶", two: (.cdr, 8), four: .frost, six: (.def, 20)),
        SetBonus(name: "熔鋼", two: (.atk, 10), four: .rage, six: (.critDmg, 30)),
        SetBonus(name: "毒蛇", two: (.crit, 6), four: .vamp, six: (.aspd, 12)),
        SetBonus(name: "雷帝", two: (.aspd, 8), four: .chain, six: (.atk, 18)),
        SetBonus(name: "亡者", two: (.hp, 12), four: .execute, six: (.crit, 12)),
        SetBonus(name: "虚空", two: (.elem, 15), four: .overload, six: (.atk, 25))
    ]
}
