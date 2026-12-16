import SwiftUI
import SceneKit

// MARK: - 属性・素材

enum Element: Int, Codable, CaseIterable {
    case plain, fire, ice, bolt
    var name: String { ["無", "火", "氷", "雷"][rawValue] }
    var art: String { ["衝撃波", "業火", "氷嵐", "雷撃"][rawValue] }
    var color: UIColor { [UIColor.white, UIColor.orange, UIColor.cyan, UIColor.yellow][rawValue] }
    var ui: Color { Color(color) }
    /// この属性を持つ敵の弱点
    var counter: Element { [Element.plain, Element.ice, Element.bolt, Element.fire][rawValue] }
}

enum Mat: String, Codable, CaseIterable {
    case ore, crystal, magma, slime, feather, fang, wing, plate, core, essence
    var name: String {
        switch self {
        case .ore: return "鉄鉱石"
        case .crystal: return "氷晶石"
        case .magma: return "溶岩石"
        case .slime: return "粘液"
        case .feather: return "矢羽根"
        case .fang: return "魔獣の牙"
        case .wing: return "蝙蝠の翼"
        case .plate: return "骸骨の鎧片"
        case .core: return "魔核"
        case .essence: return "守護者の精髄"
        }
    }
    var icon: String {
        switch self {
        case .ore: return "🪨"
        case .crystal: return "🧊"
        case .magma: return "🌋"
        case .slime: return "💧"
        case .feather: return "🪶"
        case .fang: return "🦷"
        case .wing: return "🦇"
        case .plate: return "🛡️"
        case .core: return "🔮"
        case .essence: return "✨"
        }
    }
}

// MARK: - 敵

enum Kind: String, Codable, CaseIterable {
    case slime, mini, archer, charger, bat, mage, knight, warden, queen, lord
    static var listed: [Kind] { allCases.filter { $0 != .mini } }
    var isBoss: Bool { self == .warden || self == .queen || self == .lord }
    var name: String {
        switch self {
        case .slime: return "スライム"
        case .mini: return "小スライム"
        case .archer: return "射手"
        case .charger: return "突進獣"
        case .bat: return "吸血蝙蝠"
        case .mage: return "闇術師"
        case .knight: return "骸骨騎士"
        case .warden: return "石の守護者"
        case .queen: return "氷結の女王"
        case .lord: return "溶岩公"
        }
    }
    var frail: Element {
        switch self {
        case .slime, .mini, .knight, .warden, .queen: return .fire
        case .archer, .charger, .lord: return .ice
        case .bat, .mage: return .bolt
        }
    }
    func bossFrail(_ phase: Int) -> Element {
        switch self {
        case .warden, .queen: return phase == 1 ? .fire : .bolt
        case .lord: return phase == 1 ? .ice : .bolt
        default: return frail
        }
    }
    var baseHP: Float {
        switch self {
        case .slime: return 70
        case .mini: return 24
        case .archer: return 55
        case .charger: return 115
        case .bat: return 40
        case .mage: return 75
        case .knight: return 200
        case .warden: return 1500
        case .queen: return 1700
        case .lord: return 1900
        }
    }
    var dmg: Float {
        switch self {
        case .slime: return 10
        case .mini: return 6
        case .archer: return 12
        case .charger: return 22
        case .bat: return 9
        case .mage: return 18
        case .knight: return 26
        case .warden: return 30
        case .queen: return 26
        case .lord: return 34
        }
    }
    var xp: Int {
        switch self {
        case .slime: return 10
        case .mini: return 3
        case .archer: return 14
        case .charger: return 20
        case .bat: return 10
        case .mage: return 18
        case .knight: return 28
        case .warden: return 220
        case .queen: return 420
        case .lord: return 700
        }
    }
    var speed: Float {
        switch self {
        case .slime: return 2.6
        case .mini: return 3.4
        case .archer: return 2.6
        case .charger: return 2.4
        case .bat: return 5
        case .mage: return 2.4
        case .knight: return 1.9
        case .warden: return 1.7
        case .queen: return 2.4
        case .lord: return 2.5
        }
    }
    var radius: Float {
        switch self {
        case .slime: return 0.7
        case .mini: return 0.4
        case .archer: return 0.55
        case .charger: return 0.8
        case .bat: return 0.5
        case .mage: return 0.55
        case .knight: return 0.7
        case .warden: return 1.7
        case .queen: return 1.2
        case .lord: return 1.8
        }
    }
    var barY: Float {
        switch self {
        case .slime: return 1.5
        case .mini: return 1.0
        case .archer: return 2.0
        case .charger: return 1.7
        case .bat: return 1.3
        case .mage: return 2.2
        case .knight: return 2.3
        default: return 3
        }
    }
    var drop: Mat? {
        switch self {
        case .slime: return .slime
        case .mini: return nil
        case .archer: return .feather
        case .charger: return .fang
        case .bat: return .wing
        case .mage: return .core
        case .knight: return .plate
        default: return .essence
        }
    }
    var info: String {
        switch self {
        case .slime: return "跳ねて体当たり。倒すと小さなスライムに分裂する。"
        case .mini: return "分裂したスライム。素早いが脆い。"
        case .archer: return "距離を取って矢を放つ。奥のエリアでは扇状に連射する。"
        case .charger: return "赤い予告線の後に猛突進。突進後の隙は与ダメージ増。"
        case .bat: return "周囲を旋回し、急降下で襲いかかる。"
        case .mage: return "足元に魔法陣を展開する。赤い円から出れば避けられる。"
        case .knight: return "硬い鎧で弱点以外のダメージを軽減。大振りの薙ぎ払いに注意。"
        case .warden: return "地割れ・落石・衝撃波。HP半分で従者を呼び、弱点が変わる。"
        case .queen: return "氷の弾幕を操る。瞬間移動と螺旋弾に注意。HP半分で弱点が変わる。"
        case .lord: return "溶岩だまり・突進・隕石。HP半分で激昂し弱点が変わる。"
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
    var mobMats: [Mat] { pool.compactMap { $0.drop } }

    static let all: [Area] = [
        Area(name: "古の坑道", sub: "遺跡の入口。鉄鉱石が採れる。", element: .plain, ore: .ore, boss: .warden,
             scale: 1, dmg: 1, recLv: 1,
             floorA: UIColor(white: 0.30, alpha: 1), floorB: UIColor(white: 0.25, alpha: 1),
             wall: UIColor(red: 0.30, green: 0.25, blue: 0.20, alpha: 1), glow: UIColor.orange,
             fog: UIColor(red: 0.07, green: 0.06, blue: 0.06, alpha: 1), sun: UIColor(red: 1, green: 0.93, blue: 0.82, alpha: 1),
             tint: UIColor(red: 0.35, green: 0.8, blue: 0.4, alpha: 1),
             pool: [.slime, .slime, .archer, .charger, .bat]),
        Area(name: "氷結窟", sub: "凍てつく洞窟。敵は氷に耐性。", element: .ice, ore: .crystal, boss: .queen,
             scale: 2.4, dmg: 1.7, recLv: 10,
             floorA: UIColor(red: 0.45, green: 0.58, blue: 0.66, alpha: 1), floorB: UIColor(red: 0.38, green: 0.50, blue: 0.60, alpha: 1),
             wall: UIColor(red: 0.30, green: 0.42, blue: 0.55, alpha: 1), glow: UIColor.cyan,
             fog: UIColor(red: 0.05, green: 0.09, blue: 0.14, alpha: 1), sun: UIColor(red: 0.8, green: 0.9, blue: 1, alpha: 1),
             tint: UIColor(red: 0.4, green: 0.8, blue: 1, alpha: 1),
             pool: [.slime, .archer, .charger, .bat, .mage, .knight]),
        Area(name: "溶岩洞", sub: "灼熱の最深部。敵は火に耐性。", element: .fire, ore: .magma, boss: .lord,
             scale: 4.6, dmg: 2.6, recLv: 22,
             floorA: UIColor(red: 0.28, green: 0.17, blue: 0.14, alpha: 1), floorB: UIColor(red: 0.22, green: 0.13, blue: 0.11, alpha: 1),
             wall: UIColor(red: 0.25, green: 0.12, blue: 0.09, alpha: 1), glow: UIColor(red: 1, green: 0.4, blue: 0.1, alpha: 1),
             fog: UIColor(red: 0.12, green: 0.04, blue: 0.02, alpha: 1), sun: UIColor(red: 1, green: 0.78, blue: 0.6, alpha: 1),
             tint: UIColor(red: 1, green: 0.45, blue: 0.2, alpha: 1),
             pool: [.slime, .archer, .charger, .bat, .mage, .knight, .knight])
    ]
}

enum RoomType: String {
    case battle, elite, treasure, mine, spring, altar, boss
    var name: String {
        switch self {
        case .battle: return "戦闘"
        case .elite: return "精鋭"
        case .treasure: return "宝物庫"
        case .mine: return "鉱脈"
        case .spring: return "癒しの泉"
        case .altar: return "血の祭壇"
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
        case .boss: return "💀"
        }
    }
    var desc: String {
        switch self {
        case .battle: return "敵を倒して素材を集める"
        case .elite: return "強敵。装備が必ず落ちる"
        case .treasure: return "宝箱がある。ミミックに注意"
        case .mine: return "叩いて鉱石を掘る。魔物が寄ってくる"
        case .spring: return "HPを大きく回復できる"
        case .altar: return "HPを捧げて希少な装備を得る"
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

// MARK: - 能力

enum Stat: Int, Codable, CaseIterable {
    case atk, hp, crit, critDmg, elem, drop, speed, steal, def, cdr
    var name: String { ["攻撃", "体力", "会心率", "会心威力", "属性威力", "素材運", "移動", "吸収", "防御", "技冷却"][rawValue] }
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
        }
    }
}

struct Stats {
    var v = [Float](repeating: 0, count: 10)
    var flatAtk: Float = 0
    var flatDef: Float = 0
    var flatHP: Float = 0
    var element = Element.plain
    subscript(_ s: Stat) -> Float {
        get { v[s.rawValue] }
        set { v[s.rawValue] = newValue }
    }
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
        Perk(id: "atk", name: "攻撃強化", stat: .atk, per: 5, max: 10),
        Perk(id: "hp", name: "生命力", stat: .hp, per: 5, max: 10),
        Perk(id: "crit", name: "鋭い眼", stat: .crit, per: 2, max: 10),
        Perk(id: "critDmg", name: "会心の極み", stat: .critDmg, per: 8, max: 10),
        Perk(id: "elem", name: "属性熟練", stat: .elem, per: 6, max: 10),
        Perk(id: "def", name: "鉄壁", stat: .def, per: 4, max: 10),
        Perk(id: "speed", name: "俊足", stat: .speed, per: 3, max: 5),
        Perk(id: "drop", name: "採集の心得", stat: .drop, per: 8, max: 5),
        Perk(id: "cdr", name: "技の冴え", stat: .cdr, per: 4, max: 5),
        Perk(id: "steal", name: "吸収", stat: .steal, per: 1, max: 5)
    ]
}

// MARK: - 装備

enum Slot: Int, Codable, CaseIterable {
    case weapon, armor, charm
    var name: String { ["武器", "防具", "護符"][rawValue] }
    var icon: String { ["⚔️", "🛡️", "📿"][rawValue] }
}

struct Affix: Codable, Hashable {
    var stat: Stat
    var value: Float
}

func fmt(_ v: Float) -> String { String(format: "%.1f", v) }

struct Gear: Codable, Identifiable {
    var id = UUID()
    var slot: Slot
    var tier: Int
    var rarity: Int
    var element: Element
    var plus = 0
    var affixes: [Affix]
    var roll: Float

    static let rarityNames = ["並", "良", "希少", "英雄", "伝説"]
    static let rarityColors: [UIColor] = [UIColor(white: 0.78, alpha: 1), UIColor.systemGreen, UIColor.systemBlue, UIColor.systemPurple, UIColor.systemOrange]
    static let prefixes = ["", "烈火の", "氷結の", "雷鳴の"]
    static let bases: [[String]] = [
        ["鉄の古刃", "蒼晶の刃", "熔岩の大刃"],
        ["鉄の鎧", "氷晶の鎧", "熔鋼の鎧"],
        ["古びた護符", "霜の護符", "炎の護符"]
    ]
    static let baseA: [Float] = [8, 5, 30]
    static let baseB: [Float] = [12, 7, 35]

    var name: String { Gear.prefixes[element.rawValue] + Gear.bases[slot.rawValue][tier] }
    var color: Color { Color(Gear.rarityColors[rarity]) }
    var rarityName: String { Gear.rarityNames[rarity] }
    var baseValue: Float {
        let b = Gear.baseA[slot.rawValue] + Float(tier) * Gear.baseB[slot.rawValue]
        return b * (1 + Float(rarity) * 0.3) * (1 + Float(plus) * 0.12) * roll
    }
    var mainText: String {
        switch slot {
        case .weapon: return "攻撃力 \(Int(baseValue))"
        case .armor: return "防御力 \(Int(baseValue))"
        case .charm: return "体力 +\(Int(baseValue))"
        }
    }
    var affixText: String {
        affixes.map { "\($0.stat.name)+\(fmt($0.value))%" }.joined(separator: "　")
    }
    var score: Int { rarity * 1000 + tier * 100 + plus * 5 }
    var scrapGold: Int { (10 + rarity * 20) * (tier + 1) + plus * 15 }
    var scrapOre: Int { 1 + rarity + plus / 2 }

    static func make(_ slot: Slot, tier: Int, rarity: Int, element: Element) -> Gear {
        var pool = Stat.allCases.shuffled()
        var list: [Affix] = []
        for _ in 0..<rarity {
            let s = pool.removeLast()
            let raw = Float.random(in: s.range) * (1 + Float(tier) * 0.35)
            list.append(Affix(stat: s, value: (raw * 10).rounded() / 10))
        }
        let el: Element = slot == .weapon ? element : .plain
        return Gear(slot: slot, tier: tier, rarity: rarity, element: el, affixes: list, roll: Float.random(in: 0.92...1.08))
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
}

struct Recipe {
    var mats: [(Mat, Int)]
    var gold: Int
}

// MARK: - セーブデータ

struct Progress: Codable {
    var level = 1, xp = 0, points = 0, gold = 0, potions = 3
    var mats: [String: Int] = [:]
    var gear: [Gear] = []
    var eqW: UUID?
    var eqA: UUID?
    var eqC: UUID?
    var perks: [String: Int] = [:]
    var kills: [String: Int] = [:]
    var cleared = 0
    var depth = 0
    var job = 0
    var bestDPS = 0
    var runs = 0

    static let key = "relickeep.save.v2"
    static func load() -> Progress {
        if let d = UserDefaults.standard.data(forKey: key), let p = try? JSONDecoder().decode(Progress.self, from: d) { return p }
        return fresh()
    }
    static func fresh() -> Progress {
        var p = Progress()
        let w = Gear.make(.weapon, tier: 0, rarity: 0, element: .plain)
        let a = Gear.make(.armor, tier: 0, rarity: 0, element: .plain)
        p.gear = [w, a]; p.eqW = w.id; p.eqA = a.id
        return p
    }
    func save() { UserDefaults.standard.set(try? JSONEncoder().encode(self), forKey: Progress.key) }

    var xpNeed: Int { level * 80 }
    func count(_ m: Mat) -> Int { mats[m.rawValue] ?? 0 }
    mutating func add(_ m: Mat, _ n: Int) { mats[m.rawValue, default: 0] += n }
    func equipped(_ s: Slot) -> Gear? {
        let id: UUID?
        switch s {
        case .weapon: id = eqW
        case .armor: id = eqA
        case .charm: id = eqC
        }
        guard let want = id else { return nil }
        return gear.first { $0.id == want }
    }
    func isEquipped(_ g: Gear) -> Bool { g.id == eqW || g.id == eqA || g.id == eqC }
    mutating func equip(_ g: Gear) {
        switch g.slot {
        case .weapon: eqW = g.id
        case .armor: eqA = g.id
        case .charm: eqC = g.id
        }
    }
    func rank(_ k: Kind) -> Int {
        let n = kills[k.rawValue] ?? 0
        if n >= 150 { return 3 }
        if n >= 50 { return 2 }
        if n >= 10 { return 1 }
        return 0
    }
    func perkLevel(_ id: String) -> Int { perks[id] ?? 0 }

    func stats() -> Stats {
        var s = Stats()
        for slot in Slot.allCases {
            guard let g = equipped(slot) else { continue }
            switch slot {
            case .weapon: s.flatAtk += g.baseValue; s.element = g.element
            case .armor: s.flatDef += g.baseValue
            case .charm: s.flatHP += g.baseValue
            }
            for a in g.affixes { s[a.stat] += a.value }
        }
        for p in Perk.all { s[p.stat] += Float(perkLevel(p.id)) * p.per }
        return s
    }
    func power(_ job: Job, _ s: Stats) -> Float {
        (job.damage + s.flatAtk) * (1 + Float(level - 1) * 0.05) * (1 + s[.atk] / 100)
    }
    func maxHP(_ job: Job, _ s: Stats) -> Float {
        (job.hp * (1 + Float(level - 1) * 0.05) + s.flatHP) * (1 + s[.hp] / 100)
    }

    mutating func addGear(_ g: Gear) {
        gear.append(g)
        if gear.count > 80 {
            let cand = gear.filter { !isEquipped($0) }.sorted { $0.score < $1.score }
            if let w = cand.first { dismantle(w.id) }
        }
    }
    mutating func dismantle(_ id: UUID) {
        guard let i = gear.firstIndex(where: { $0.id == id }) else { return }
        let g = gear[i]
        if isEquipped(g) { return }
        gold += g.scrapGold
        add(Area.all[g.tier].ore, g.scrapOre)
        gear.remove(at: i)
    }
    func enhanceCost(_ g: Gear) -> (gold: Int, ore: Int) {
        ((40 + g.plus * 40) * (g.tier + 1), 4 + g.plus * 3)
    }
    @discardableResult
    mutating func enhance(_ id: UUID) -> Bool {
        guard let i = gear.firstIndex(where: { $0.id == id }), gear[i].plus < 10 else { return false }
        let c = enhanceCost(gear[i])
        let ore = Area.all[gear[i].tier].ore
        guard gold >= c.gold, count(ore) >= c.ore else { return false }
        gold -= c.gold; add(ore, -c.ore); gear[i].plus += 1
        return true
    }

    static func recipe(_ slot: Slot, _ tier: Int, _ element: Element, fine: Bool) -> Recipe {
        var m: [(Mat, Int)] = [(Area.all[tier].ore, 10 + tier * 2)]
        switch slot {
        case .weapon: m.append((Mat.fang, 4))
        case .armor:
            if tier == 0 { m.append((Mat.slime, 6)) } else { m.append((Mat.plate, 4)) }
        case .charm:
            m.append((Mat.feather, 5)); m.append((Mat.wing, 3))
        }
        var core = 0
        if slot == .weapon && element != .plain { core += 1 }
        if fine { core += 2; m.append((Mat.essence, 1)) }
        if core > 0 { m.append((Mat.core, core)) }
        return Recipe(mats: m, gold: 80 * (tier + 1) * (fine ? 2 : 1))
    }
    func canPay(_ r: Recipe) -> Bool {
        if gold < r.gold { return false }
        for (m, n) in r.mats where count(m) < n { return false }
        return true
    }
    @discardableResult
    mutating func craft(_ slot: Slot, _ tier: Int, _ element: Element, fine: Bool) -> Gear? {
        let r = Progress.recipe(slot, tier, element, fine: fine)
        guard canPay(r) else { return nil }
        gold -= r.gold
        for (m, n) in r.mats { add(m, -n) }
        let w: [Float] = fine ? [0, 22, 45, 28, 5] : [48, 33, 15, 4, 0]
        let g = Gear.make(slot, tier: tier, rarity: Gear.rollRarity(w), element: element)
        addGear(g)
        return g
    }
    @discardableResult
    mutating func brew() -> Bool {
        guard gold >= 30, count(.slime) >= 2 else { return false }
        gold -= 30; add(.slime, -2); potions += 1
        return true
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
        gold -= resetCost; points += refund; perks = [:]
    }
}
