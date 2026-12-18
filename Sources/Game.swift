import SwiftUI
import SceneKit
import simd

let gold = Color(red: 0.79, green: 0.64, blue: 0.36)
let goldUI = UIColor(red: 0.79, green: 0.64, blue: 0.36, alpha: 1)
let ink = Color(white: 0.09)

@main struct RelicKeepApp: App {
    var body: some Scene { WindowGroup { RootView().preferredColorScheme(.dark) } }
}

// MARK: - 補助

func dist2(_ a: SIMD3<Float>, _ b: SIMD3<Float>) -> Float {
    let dx = a.x - b.x, dz = a.z - b.z
    return (dx * dx + dz * dz).squareRoot()
}
func dirTo(_ a: SIMD3<Float>, _ b: SIMD3<Float>) -> SIMD3<Float> {
    let d = SIMD3<Float>(b.x - a.x, 0, b.z - a.z)
    let l = max(0.001, simd_length(d))
    return d / l
}
func rnd(_ r: Float) -> SIMD3<Float> {
    let a = Float.random(in: 0..<(2 * Float.pi))
    let d = Float.random(in: 0...r)
    return SIMD3<Float>(cos(a) * d, 0, sin(a) * d)
}
func rot(_ v: SIMD3<Float>, _ a: Float) -> SIMD3<Float> {
    SIMD3<Float>(v.x * cos(a) - v.z * sin(a), 0, v.x * sin(a) + v.z * cos(a))
}
func clampArena(_ p: SIMD3<Float>) -> SIMD3<Float> {
    SIMD3<Float>(min(8.6, max(-8.6, p.x)), p.y, min(7.6, max(-7.6, p.z)))
}

final class Foe {
    var nid = 0                       // ネット協力での敵ID（ホストが採番）
    var tgt: SIMD3<Float>?            // ゲスト側：ホストの位置へ補間
    let node = SCNNode()
    let kind: Kind
    let level: Int
    var frail: Element
    let resist: Element
    var hp: Float
    let full: Float
    var dmg: Float
    var speed: Float
    let radius: Float
    let elite: Bool
    let armored: Bool
    var mod = 0
    var noLoot = false
    var phased = false
    var cool: Float = 1.2
    var state = 0
    var stateT: Float = 0
    var dir = SIMD3<Float>(0, 0, 1)
    var struck = false
    var burn: Float = 0
    var burnT: Float = 0
    var slow: Float = 0
    var stun: Float = 0
    var flash: Float = 0
    var spawnT: Float = 0.6
    var phase = 1
    var pattern = 0
    var knock = SIMD3<Float>(0, 0, 0)
    var angle = Float.random(in: 0..<6.28)
    var spiral: Float = 0
    var spiralT: Float = 0
    var spiralA: Float = 0
    let fill = SCNNode()
    let barRoot = SCNNode()
    var boss: Bool { kind.isBoss }
    var pos: SIMD3<Float> {
        get { node.simdPosition }
        set { node.simdPosition = newValue }
    }

    init(_ kind: Kind, level: Int, hp: Float, dmg: Float, frail: Element, resist: Element, elite: Bool, area: Area) {
        self.kind = kind; self.level = level
        self.hp = hp; self.full = hp; self.dmg = dmg
        self.frail = frail; self.resist = resist; self.elite = elite
        self.speed = kind.speed
        self.radius = kind.radius * (elite ? 1.3 : 1)
        self.armored = kind == .knight || kind == .golem
        node.addChildNode(foeModel(kind, area.tint))
        if elite {
            node.simdScale = SIMD3<Float>(repeating: 1.3)
            let ring = glow(SCNTorus(ringRadius: 0.95, pipeRadius: 0.05), goldUI, 0, 0.08, 0)
            ring.runAction(.repeatForever(.rotateBy(x: 0, y: 6.28, z: 0, duration: 3)))
            node.addChildNode(ring)
        }
        if !kind.isBoss {
            barRoot.simdPosition = SIMD3<Float>(0, kind.barY, 0)
            let bg = SCNBox(width: 1.3, height: 0.16, length: 0.04, chamferRadius: 0)
            bg.firstMaterial?.diffuse.contents = UIColor(white: 0.04, alpha: 1)
            bg.firstMaterial?.lightingModel = .constant
            let bgn = SCNNode(geometry: bg)
            bgn.name = "glow"
            let fg = SCNBox(width: 1.2, height: 0.1, length: 0.04, chamferRadius: 0)
            fg.firstMaterial?.diffuse.contents = elite ? goldUI : UIColor.systemRed
            fg.firstMaterial?.lightingModel = .constant
            fill.geometry = fg
            fill.name = "glow"
            fill.pivot = SCNMatrix4MakeTranslation(-0.6, 0, 0)
            fill.simdPosition = SIMD3<Float>(-0.6, 0, 0.03)
            let ic = SCNBox(width: 0.2, height: 0.2, length: 0.05, chamferRadius: 0)
            ic.firstMaterial?.diffuse.contents = frail.color
            ic.firstMaterial?.lightingModel = .constant
            let icn = SCNNode(geometry: ic)
            icn.name = "glow"
            icn.simdPosition = SIMD3<Float>(-0.85, 0, 0)
            let lt = SCNText(string: "Lv\(level)", extrusionDepth: 0)
            lt.font = UIFont.boldSystemFont(ofSize: 10)
            lt.flatness = 0.3
            lt.firstMaterial?.diffuse.contents = UIColor.white
            lt.firstMaterial?.lightingModel = .constant
            let ltn = SCNNode(geometry: lt)
            ltn.name = "glow"
            ltn.simdScale = SIMD3<Float>(repeating: 0.06)
            ltn.simdPosition = SIMD3<Float>(0.72, -0.07, 0.03)
            barRoot.addChildNode(bgn); barRoot.addChildNode(fill); barRoot.addChildNode(icn); barRoot.addChildNode(ltn)
            barRoot.constraints = [SCNBillboardConstraint()]
            node.addChildNode(barRoot)
        }
    }
}

final class Zone {
    let node = SCNNode()
    let at: SIMD3<Float>
    let radius: Float
    var time: Float
    let damage: Float
    var linger: Float
    var tick: Float = 0
    var fired = false
    init(at: SIMD3<Float>, radius: Float, time: Float, damage: Float, linger: Float) {
        self.at = at; self.radius = radius; self.time = time; self.damage = damage; self.linger = linger
    }
}

final class Shot {
    let node: SCNNode
    var vel: SIMD3<Float>
    var life: Float = 2
    let damage: Float
    let radius: Float
    let mine: Bool
    var pierce: Int
    let mult: Float
    let aoe: Float
    let heals: Bool
    var done: [ObjectIdentifier] = []
    init(node: SCNNode, vel: SIMD3<Float>, damage: Float, radius: Float, mine: Bool, pierce: Int, mult: Float, aoe: Float, heals: Bool) {
        self.node = node; self.vel = vel; self.damage = damage; self.radius = radius
        self.mine = mine; self.pierce = pierce; self.mult = mult; self.aoe = aoe; self.heals = heals
    }
}

enum PKind { case barrel, vein, chest, spring, altar, merchant, pad }
final class Prop {
    let node: SCNNode
    let kind: PKind
    var hp: Float
    var used = false
    var tag = 0
    init(_ node: SCNNode, _ kind: PKind, _ hp: Float, tag: Int = 0) { self.node = node; self.kind = kind; self.hp = hp; self.tag = tag }
}

struct Delayed {
    var t: Float
    let fn: () -> Void
}

struct FeedItem: Identifiable {
    let id = UUID()
    let text: String
    let color: Color
    let t: Float
}

// MARK: - ゲーム本体

@MainActor final class Game: NSObject, ObservableObject {
    enum Phase { case hub, play, win, lose }
    @Published var phase = Phase.hub
    @Published var hp: Float = 100
    @Published var maxHP: Float = 100
    @Published var shield: Float = 0
    @Published var message = ""
    @Published var bossName = ""
    @Published var bossLevel = 1
    @Published var bossFrac: Float = 0
    @Published var bossNow: Float = 0
    @Published var bossMax: Float = 1
    @Published var bossWeak = Element.plain
    @Published var dps = 0
    @Published var runDamage = 0
    @Published var cdSkill: Float = 0
    @Published var cdArt: Float = 0
    @Published var cdRoll: Float = 0
    @Published var choices: [RoomType] = [] { didSet { syncPause() } }
    @Published var altarOpen = false { didSet { syncPause() } }
    @Published var holdUI = false { didSet { syncPause() } }
    @Published var shopOpen = false { didSet { syncPause() } }
    @Published var feed: [FeedItem] = []
    @Published var roomNo = 0
    @Published var room = RoomType.battle
    @Published var areaIdx = 0
    @Published var depth = 0
    @Published var streak = 0
    @Published var flashColor: Color?
    @Published var banner: String?
    @Published var bannerSub = ""
    @Published var radar: [CGPoint] = []
    @Published var radarMe = CGPoint.zero
    @Published var puzzleHint = ""
    @Published var blessed = false
    @Published var shortcut = false
    @Published var pvp = false
    @Published var oppHP: Float = 1
    @Published var oppMax: Float = 1
    @Published var oppName = ""
    @Published var pro = Progress.load() { didSet { scheduleSave() } }
    @Published var ctl = ControlLayout.load()
    @Published var nearDrop: DropInfo? = nil

    let scene = SCNScene()
    let camera = SCNNode()
    var player = SCNNode()
    var playerBody: SCNNode?
    var playerWpn: SCNNode?
    var limbs: [String: SCNNode] = [:]
    var walkPh: Float = 0
    var walkAmp: Float = 0
    var atkAnimT: Float = 0
    // 床ドロップ
    var drops: [Drop] = []
    var dropOrigin: SIMD3<Float>? = nil
    var winPending = false
    var winWait: Float = 0
    var stick = CGSize.zero
    var aimStick = CGSize.zero
    @Published var cdArtifact: [Float] = [0, 0, 0]
    var afx: [String: Float] = [:]
    var afxV: [String: Float] = [:]
    var lastAtkT: Float = 0
    var chests: [Chest] = []
    @Published var showInv = false
    var aiming: Bool { job == .bow && hypot(aimStick.width, aimStick.height) > 14 }
    var attacking = false
    var job = Job.sword
    var stats = Stats()
    var foes: [Foe] = []
    var nidCounter = 0
    var netGuest: Bool { FireNet.shared.roomID != nil && !FireNet.shared.isHost }
    var zones: [Zone] = []
    var shots: [Shot] = []
    var props: [Prop] = []
    var timers: [Delayed] = []
    var gate: SCNNode?
    var portal: SCNNode?
    var portalOpen = false
    var waves = 2
    var wave = 0
    var spawning = false
    var ambushed = false
    var bossDone = false
    var last: CFTimeInterval = 0
    var time: Float = 0
    var runStart: Float = 0
    var attackCool: Float = 0
    var skillCool: Float = 0
    var artCool: Float = 0
    var rollCool: Float = 0
    var rollT: Float = 0
    var invuln: Float = 0
    var comboT: Float = 0
    var shake: Float = 0
    var rollDir = SIMD3<Float>(0, 0, 1)
    var combo = 0
    var msgT: Float = 0
    var hudT: Float = 0
    var dustT: Float = 0
    var dpsLog: [(Float, Float)] = []
    var damageF: Float = 0
    var takenF: Float = 0
    var kills = 0
    var runXP = 0
    var runGold = 0
    var runLv = 0
    var bestDPS = 0
    var runMats: [Mat: Int] = [:]
    var runGear: [Gear] = []
    @Published var got: [GotItem] = []
    var bannerID = 0
    var flashGen = 0
    var hitStop: Float = 0
    var fovKick: Float = 0
    var streakT: Float = 0
    var hitCount = 0
    var guardianUsed = false
    var reapStacks = 0
    var starT: Float = 8
    var shopCool: Float = 0
    var saveToken = 0
    // 謎解き
    var puzzleKind = 0
    var puzzleOrder: [Int] = []
    var puzzleProgress = 0
    var puzzleSolved = false
    var puzzleInput = true
    var padLatch = -1
    var padNodes: [SCNNode] = []
    // 通信
    var net: Net?
    var ghost: SCNNode?
    var ghostTarget = SIMD3<Float>(0, 0, -6)
    var ghostYaw: Float = 0
    var sendT: Float = 0
    var pvpNorm = false
    var oppJob = Job.sword
    var lastSeq = 0
    let tap = UIImpactFeedbackGenerator(style: .light)
    let thud = UIImpactFeedbackGenerator(style: .heavy)

    var paused: Bool { !choices.isEmpty || altarOpen || holdUI || shopOpen }
    var power: Float {
        let base: Float = (pvp && pvpNorm) ? job.damage * 1.6 : pro.power(job, stats)
        return base * (blessed ? 1.15 : 1)
    }
    var cdrMult: Float { max(0.4, 1 - stats[.cdr] / 100) }
    var areaName: String { Area.of(areaIdx).name }

    override init() {
        super.init()
        let cam = SCNCamera()
        cam.fieldOfView = 48
        cam.zNear = 0.5
        cam.zFar = 120
        cam.wantsHDR = true
        cam.bloomIntensity = 0.9
        cam.bloomThreshold = 0.8
        cam.bloomBlurRadius = 10
        cam.vignettingIntensity = 0.55
        cam.vignettingPower = 1.2
        cam.wantsExposureAdaptation = false
        camera.camera = cam
        camera.simdEulerAngles = SIMD3<Float>(-0.72, 0, 0)
        camera.simdPosition = SIMD3<Float>(0, 10.5, 15)
        scene.rootNode.addChildNode(camera)
        job = Job(rawValue: pro.job) ?? .sword
        CADisplayLink(target: self, selector: #selector(tick)).add(to: .main, forMode: .common)
    }

    func syncPause() { scene.isPaused = paused }

    func scheduleSave() {
        saveToken += 1
        let t = saveToken
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 700_000_000)
            if t == self.saveToken { self.pro.save() }
        }
    }

    func refreshStats() {
        stats = pro.stats()
        let old = maxHP
        maxHP = pro.maxHP(job, stats)
        if maxHP > old { hp = min(maxHP, hp + (maxHP - old)) }
        hp = min(hp, maxHP)
    }

    // MARK: 開始・遷移

    func resetRunState() {
        attacking = false; stick = .zero
        choices = []; altarOpen = false; holdUI = false; shopOpen = false
        kills = 0; runXP = 0; runGold = 0; runLv = 0; bestDPS = 0
        runMats = [:]; runGear = []; damageF = 0; takenF = 0
        dpsLog = []; feed = []; runStart = time; runDamage = 0; dps = 0
        skillCool = 0; artCool = 0; rollCool = 0; rollT = 0; invuln = 0; combo = 0; comboT = 0
        attackCool = 0; hitStop = 0; fovKick = 0; shake = 0
        bossDone = false; bossFrac = 0; bossName = ""
        shield = 0; streak = 0; streakT = 0; guardianUsed = false; reapStacks = 0; hitCount = 0
        starT = 8; shopCool = 0
        blessed = false; shortcut = false; puzzleHint = ""
        pvp = false; pvpNorm = false
        message = ""
        drops = []; nearDrop = nil; dropOrigin = nil; winPending = false; winWait = 0
    }

    func start(job j: Job, area: Int, depth d: Int) {
        afx = [:]; afxV = [:]; cdArtifact = [0, 0, 0]
        if !pro.artGiven {
            pro.artGiven = true
            let b = ArtifactItem(kind: ArtifactKind.swift_boots.rawValue, iv: 45)   // 加速ブーツは初期入手
            pro.artifacts.append(b); pro.artSlots[0] = b.id
        }
        if let wi = pro.gear.firstIndex(where: { $0.id == pro.eqW }) {
            if pro.gear[wi].wtype == nil && pro.job != 0 { pro.gear[wi].wtype = pro.job }   // 旧セーブの職業を武器へ引き継ぐ
            pro.job = pro.gear[wi].wtype ?? 0
        } else { pro.job = 0 }
        pro.arrows = max(pro.arrows, 10)
        chests.forEach { $0.node.removeFromParentNode() }; chests = []
        Sound.shared.bgm(area)
        job = Job(rawValue: pro.job) ?? j
        areaIdx = min(max(area, 0), Area.all.count - 1)
        depth = max(0, min(d, pro.depth))
        roomNo = 0
        pro.job = j.rawValue
        pro.runs += 1
        pro.rollShop()
        resetRunState()
        stats = pro.stats()
        maxHP = pro.maxHP(job, stats)
        hp = maxHP
        phase = .play
        enterRoom(.battle)
    }

    func toHub() {
        flushDrops()
        Sound.shared.bgm(-1)
        phase = .hub
        choices = []; altarOpen = false; holdUI = false; shopOpen = false
        bossFrac = 0; puzzleHint = ""
        foes = []; zones = []; shots = []; props = []; timers = []
        ghost = nil
        pvp = false; pvpNorm = false
        net?.busy = false
        scene.isPaused = false
        if pro.bestDPS < bestDPS { pro.bestDPS = bestDPS }
        stats = pro.stats()
        maxHP = pro.maxHP(job, stats)
        hp = maxHP
        pro.save()
    }

    func nextArea() {
        guard areaIdx < Area.all.count - 1 else { return }
        areaIdx += 1
        roomNo = 0
        bossDone = false; bossFrac = 0
        hp = min(maxHP, hp + maxHP * 0.5)
        phase = .play
        enterRoom(.battle)
    }

    func enterRoom(_ t: RoomType) {
        flushDrops()
        winPending = false
        room = t; wave = 0; portalOpen = false; spawning = false; ambushed = false
        choices = []; altarOpen = false; shopOpen = false
        foes = []; zones = []; shots = []; props = []; timers = []
        puzzleHint = ""; puzzleSolved = false; padLatch = -1; padNodes = []
        if t != .boss { bossFrac = 0; bossName = "" }
        stick = .zero
        buildEnv()
        spawnPlayer(SIMD3<Float>(0, 0, 6.2))
        if stats.has(.barrier) { shield = maxHP * 0.2 }
        let a = Area.of(areaIdx)
        let tail: String
        switch t {
        case .battle:
            waves = 2; spawnWave(); scatterBarrels(Int.random(in: 3...5, using: &envRNG)); tail = "敵を殲滅せよ"
        case .elite:
            waves = 1; spawnElite(); scatterBarrels(2); tail = "精鋭が潜んでいる"
        case .boss:
            spawnBoss(); tail = "守護者が現れた！ 弱点を突け"
        case .treasure:
            openPortal(); addChests(); tail = "宝箱に近づこう。ミミックに注意"
        case .mine:
            openPortal(); addVeins(); scatterBarrels(2); tail = "鉱脈を叩いて素材を掘ろう"
        case .spring:
            openPortal(); addSpring(); tail = "泉に入ると回復できる"
        case .altar:
            openPortal(); addAltar(); tail = "祭壇に近づくと取引ができる"
        case .shop:
            openPortal(); addShop(); scatterBarrels(1); tail = "商人に近づくと取引できる"
        case .puzzle:
            openPortal(); setupPuzzle(); tail = "床の仕掛けを解こう（解かなくても進めます）"
        }
        say("\(a.name)　\(roomNo + 1)/7　\(t.name)　\(tail)")
        if roomNo == 0 && t == .battle { showBanner(a.name, depth > 0 ? "\(depth + 1)周目" : a.sub) }
    }

    func spawnPlayer(_ pos: SIMD3<Float>) {
        let n = hero(job, look: pvp && pvpNorm ? HeroLook.none : pro.look())
        n.simdPosition = pos
        n.simdEulerAngles.y = Float.pi
        playerBody = n.childNode(withName: "body", recursively: false)
        playerWpn = n.childNode(withName: "wpn", recursively: true)
        limbs = [:]
        for k in ["legL", "legR", "armL", "armR"] {
            if let c = n.childNode(withName: k, recursively: true) { limbs[k] = c }
        }
        walkPh = 0; walkAmp = 0; atkAnimT = 0
        let l = SCNLight()
        l.type = .omni
        l.color = UIColor(red: 1, green: 0.88, blue: 0.7, alpha: 1)
        l.intensity = 450
        l.attenuationStartDistance = 1
        l.attenuationEndDistance = 10
        let ln = SCNNode()
        ln.light = l
        ln.simdPosition = SIMD3<Float>(0, 3, 0)
        n.addChildNode(ln)
        scene.rootNode.addChildNode(n)
        player = n
        camera.simdPosition = SIMD3<Float>(pos.x * 0.45, 10.5, pos.z * 0.6 + 12)
    }

    func openPortal() {
        guard !portalOpen else { return }
        portalOpen = true
        gate?.runAction(.sequence([.moveBy(x: 0, y: 3.4, z: 0, duration: 0.8), .removeFromParentNode()]))
        buildPortal()
    }

    func showChoices() {
        guard choices.isEmpty else { return }
        stick = .zero; attacking = false
        let nextNo = roomNo + 1
        if nextNo >= 6 { choices = [.boss]; return }
        var pool: [RoomType] = [.battle, .battle, .battle, .elite, .elite, .treasure, .treasure, .mine, .mine, .spring, .altar, .shop, .puzzle, .puzzle]
        pool.shuffle()
        var opts: [RoomType] = []
        for r in pool where !opts.contains(r) {
            opts.append(r)
            if opts.count == 3 { break }
        }
        if opts.count > 2 && Int.random(in: 0..<3) != 0 { opts.removeLast() }
        if nextNo == 5 && !opts.contains(.spring) { opts[opts.count - 1] = .spring }
        choices = opts
    }

    func choose(_ t: RoomType) {
        var type = t
        if shortcut {
            shortcut = false
            roomNo = min(roomNo + 2, 6)
            if roomNo >= 6 { type = .boss }
            showBanner("近道！", "部屋をひとつ飛ばした")
        } else {
            roomNo += 1
        }
        enterRoom(type)
    }

    func altarChoose(_ accept: Bool) {
        altarOpen = false
        guard accept else { say("祭壇を後にした"); return }
        hp = max(1, hp - maxHP * 0.3)
        dropGear([0, 0, 50, 40, 10])
        shake = 0.5
        spark(player.simdPosition + SIMD3<Float>(0, 1, 0), UIColor.red, 30, 0.14, 5)
        say("血を捧げた…")
    }

    func say(_ s: String) { message = s; msgT = 4 }
    func feedAdd(_ s: String, _ c: Color = .white) {
        feed.append(FeedItem(text: s, color: c, t: time))
        if feed.count > 6 { feed.removeFirst() }
    }
    func after(_ t: Float, _ fn: @escaping () -> Void) { timers.append(Delayed(t: t, fn: fn)) }

    // MARK: 出現（敵レベル制）

    func enemyLevel(_ k: Kind, _ elite: Bool) -> Int {
        var l = Area.of(areaIdx).recLv + roomNo + depth * 12 + Int.random(in: 0...2)
        if elite { l += 2 }
        if k.isBoss { l += 3 }
        return max(1, l)
    }

    func spawnPos(_ minDist: Float = 6) -> SIMD3<Float> {
        for _ in 0..<12 {
            let v = SIMD3<Float>(Float.random(in: -7.5...7.5), 0, Float.random(in: -7...1))
            if dist2(v, player.simdPosition) > minDist { return v }
        }
        return SIMD3<Float>(0, 0, -5)
    }

    @discardableResult
    func spawnFoe(_ k: Kind, _ pos: SIMD3<Float>, elite eliteReq: Bool = false) -> Foe {
        let a = Area.of(areaIdx)
        let elite = eliteReq && !k.isBoss
        var frail = k.frail
        var res = Element.plain
        if k.isBoss {
            frail = k.bossFrail(1); res = a.element
        } else if a.element != .plain {
            res = a.element
            if frail == a.element { frail = a.element.counter }
        }
        let lv = enemyLevel(k, elite)
        let hpv = k.baseHP * pow(1.055, Float(lv - 1)) * (elite ? 3.2 : 1)
        let dmv = k.dmg * pow(1.04, Float(lv - 1)) * (1 + 0.1 * Float(depth)) * (elite ? 1.35 : 1)
        let f = Foe(k, level: lv, hp: hpv * FireNet.shared.hpScale, dmg: dmv * FireNet.shared.dmgScale, frail: frail, resist: res, elite: elite, area: a)
        f.speed *= 1 + min(0.3, Float(lv) * 0.003)
        nidCounter += 1; f.nid = nidCounter
        if elite {
            f.mod = Int.random(in: 1...3)
            switch f.mod {
            case 1: f.speed *= 1.4
            case 2: f.dmg *= 1.4
            default: break
            }
        }
        f.pos = clampArena(SIMD3<Float>(pos.x, 0, pos.z))
        f.node.opacity = 0
        f.node.runAction(.fadeIn(duration: 0.5))
        scene.rootNode.addChildNode(f.node)
        foes.append(f)
        spark(pos + SIMD3<Float>(0, 0.5, 0), a.glow, 8, 0.1, 2)
        ring(pos, 1.2, a.glow, 0.4)
        if elite { popup("【" + ["", "加速", "狂暴", "再生"][f.mod] + "】", pos, goldUI, 1.1) }
        return f
    }

    func spawnWave() {
        if netGuest { return }   // ネット協力の敵はホストが出す
        let a = Area.of(areaIdx)
        let party = Float(max(0, FireNet.shared.members.count - 1))
        let n = min(16, Int(Float(min(10, 3 + areaIdx / 2 + roomNo / 2 + wave)) * (1 + 0.35 * party)))
        for _ in 0..<n {
            let k = a.pool[Int.random(in: 0..<a.pool.count)]
            let mutant = depth >= 1 && Int.random(in: 0..<100) < 6 + depth * 2
            spawnFoe(k, spawnPos(), elite: mutant)
        }
        if waves > 1 { say("\(a.name)　\(roomNo + 1)/7　第\(wave + 1)波 / \(waves)") }
    }

    func spawnElite() {
        if netGuest { return }   // ネット協力の敵はホストが出す
        let a = Area.of(areaIdx)
        let k = a.pool[Int.random(in: 0..<a.pool.count)]
        spawnFoe(k, SIMD3<Float>(0, 0, -4), elite: true)
        for _ in 0..<(2 + areaIdx / 2) {
            spawnFoe(a.pool[Int.random(in: 0..<a.pool.count)], spawnPos())
        }
    }

    func spawnBoss() {
        if netGuest { return }   // ネット協力の敵はホストが出す
        let k = Area.of(areaIdx).boss
        let f = spawnFoe(k, SIMD3<Float>(0, 0, -4.5))
        f.spawnT = 1.2
        bossName = k.name
        bossLevel = f.level
        bossWeak = f.frail
        bossNow = f.hp; bossMax = f.full; bossFrac = 1
        showBanner("⚠ WARNING ⚠", "\(k.name)　Lv\(f.level)")
        screenFlash(Color.red.opacity(0.3))
        shake = 0.6
    }

    func scatterBarrels(_ n: Int) {
        for _ in 0..<n {
            let b = SCNNode()
            b.addChildNode(part(cyl(0.45, 0.9), UIColor.brown, 0, 0.45, 0))
            b.addChildNode(part(cyl(0.47, 0.08), UIColor(white: 0.25, alpha: 1), 0, 0.28, 0))
            b.addChildNode(part(cyl(0.47, 0.08), UIColor(white: 0.25, alpha: 1), 0, 0.72, 0))
            b.simdPosition = SIMD3<Float>(Float.random(in: -7.5...7.5, using: &envRNG), 0, Float.random(in: -6.5...4, using: &envRNG))
            scene.rootNode.addChildNode(b)
            props.append(Prop(b, .barrel, 1))
        }
    }

    func chestNode(golden: Bool) -> SCNNode {
        let n = SCNNode()
        let wood = golden ? UIColor(red: 0.55, green: 0.38, blue: 0.1, alpha: 1) : UIColor.brown
        n.addChildNode(part(box(1.0, 0.6, 0.7), wood, 0, 0.3, 0))
        let lid = SCNNode()
        lid.name = "lid"
        lid.simdPosition = SIMD3<Float>(0, 0.6, -0.35)
        lid.addChildNode(part(box(1.04, 0.22, 0.74), wood, 0, 0.1, 0.35))
        lid.addChildNode(part(box(0.18, 0.2, 0.08), goldUI, 0, 0.0, 0.74))
        n.addChildNode(lid)
        n.addChildNode(part(box(1.06, 0.1, 0.76), goldUI, 0, 0.35, 0))
        if golden { n.addChildNode(glow(ball(0.12), UIColor.yellow, 0, 1.0, 0)) }
        return n
    }

    func addChests() {
        let spots: [SIMD3<Float>] = [SIMD3<Float>(-5, 0, -2), SIMD3<Float>(0, 0, -4.5), SIMD3<Float>(5, 0, -2)]
        let mimic = Int.random(in: 0..<10, using: &envRNG) == 0 ? Int.random(in: 0..<3, using: &envRNG) : -1
        let goldenIdx = Int.random(in: 0..<3, using: &envRNG)
        for (i, s) in spots.enumerated() {
            let golden = i == goldenIdx
            if i != mimic {
                // レア度付きの宝箱（全員同じ配置になるようシード付き乱数で決める）
                let roll = Int.random(in: 0..<100, using: &envRNG) + areaIdx * 4 + depth * 4 + (golden ? 25 : 0)
                spawnChest(roll >= 95 ? 3 : roll >= 75 ? 2 : roll >= 45 ? 1 : 0, at: s, exact: true)
                continue
            }
            let n = chestNode(golden: false)
            n.simdPosition = s
            n.name = "mimic"
            scene.rootNode.addChildNode(n)
            props.append(Prop(n, .chest, 1))
        }
    }

    func addVeins() {
        let a = Area.of(areaIdx)
        let c: UIColor = a.glow.blended(0.1)
        for _ in 0..<5 {
            let n = SCNNode()
            let r = part(ball(0.7), UIColor(white: 0.3, alpha: 1), 0, 0.5, 0)
            r.simdScale = SIMD3<Float>(1, 0.8, 1)
            n.addChildNode(r)
            for k in 0..<3 {
                n.addChildNode(glow(cone(0, 0.18, 0.7), c, Float(k) * 0.35 - 0.35, 1.0, Float(k % 2) * 0.2))
            }
            n.simdPosition = SIMD3<Float>(Float.random(in: -7.5...7.5, using: &envRNG), 0, Float.random(in: -6.5...3, using: &envRNG))
            scene.rootNode.addChildNode(n)
            props.append(Prop(n, .vein, 3))
        }
    }

    func addSpring() {
        let n = SCNNode()
        n.addChildNode(part(cyl(1.6, 0.25), UIColor(white: 0.35, alpha: 1), 0, 0.1, 0))
        let water = glow(cyl(1.35, 0.1), UIColor(red: 0.3, green: 0.8, blue: 1, alpha: 1), 0, 0.26, 0)
        water.geometry?.firstMaterial?.transparency = 0.8
        n.addChildNode(water)
        let ps = SCNParticleSystem()
        ps.birthRate = 20
        ps.particleLifeSpan = 1.4
        ps.particleVelocity = 1.6
        ps.particleSize = 0.09
        ps.particleColor = UIColor(red: 0.5, green: 1, blue: 0.9, alpha: 1)
        ps.blendMode = .additive
        ps.isLightingEnabled = false
        ps.emitterShape = SCNCylinder(radius: 1.2, height: 0.01)
        n.addParticleSystem(ps)
        n.simdPosition = SIMD3<Float>(0, 0, -2)
        scene.rootNode.addChildNode(n)
        props.append(Prop(n, .spring, 1))
    }

    func addAltar() {
        let n = SCNNode()
        n.addChildNode(part(box(2.0, 0.5, 1.2), UIColor(white: 0.12, alpha: 1), 0, 0.25, 0))
        n.addChildNode(part(box(1.4, 0.4, 0.8), UIColor(white: 0.18, alpha: 1), 0, 0.7, 0))
        let gem = glow(cone(0.0, 0.3, 0.8), UIColor(red: 1, green: 0.1, blue: 0.2, alpha: 1), 0, 1.4, 0)
        gem.runAction(.repeatForever(.rotateBy(x: 0, y: 6.28, z: 0, duration: 3)))
        n.addChildNode(gem)
        n.simdPosition = SIMD3<Float>(0, 0, -2.5)
        scene.rootNode.addChildNode(n)
        props.append(Prop(n, .altar, 1))
    }

    // MARK: メインループ

    @objc func tick(_ link: CADisplayLink) {
        let raw = Float(min(link.timestamp - last, 0.05))
        last = link.timestamp
        guard raw > 0, phase == .play, !paused else { return }
        var dt = raw
        if hitStop > 0 { hitStop -= raw; dt = raw * 0.1 }
        time += dt
        updateTimers(dt)
        cooldowns(dt)
        movePlayer(dt)
        if (attacking || aiming) && attackCool <= 0 { attack() }
        updateShots(dt)
        updateFoes(dt)
        separate()
        updateZones(dt)
        updateProps()
        updateDrops(dt)
        checkFlow()
        refreshHUD(dt)
    }

    func updateTimers(_ dt: Float) {
        var keep: [Delayed] = []
        var due: [Delayed] = []
        for var d in timers {
            d.t -= dt
            if d.t <= 0 { due.append(d) } else { keep.append(d) }
        }
        timers = keep
        for d in due { d.fn() }
    }

    func cooldowns(_ dt: Float) {
        let cd = stats.has(.timeWarp) ? dt * 1.4 : dt
        attackCool -= dt; skillCool -= cd; artCool -= cd; rollCool -= cd; shopCool -= dt
        invuln -= dt; comboT -= dt; shake = max(0, shake - dt)
        if msgT > 0 { msgT -= dt; if msgT <= 0 { message = "" } }
        if stats.has(.regen) && hp < maxHP && phase == .play { hp = min(maxHP, hp + maxHP * 0.01 * dt) }
        if streakT > 0 { streakT -= dt; if streakT <= 0 && streak != 0 { streak = 0 } }
        if fovKick > 0 { fovKick = max(0, fovKick - dt * 14) }
        camera.camera?.fieldOfView = CGFloat(48 - fovKick)
        if stats.has(.starfall) && !pvp {
            starT -= dt
            if starT <= 0 { starT = 8; starfall() }
        }
        if pvp { pvpTick(dt) }
    }

    func starfall() {
        guard let t = nearest(player.simdPosition, 20) else { return }
        let c = t.pos
        meteorFX(c, UIColor.orange)
        after(0.35) {
            for f in self.foes where f.hp > 0 && dist2(f.pos, c) < 3.2 + f.radius { self.hit(f, 3.0, .fire, false, 1.5, chain: false) }
        }
    }

    func fwd() -> SIMD3<Float> {
        let y = player.simdEulerAngles.y
        return SIMD3<Float>(sin(y), 0, cos(y))
    }

    func movePlayer(_ dt: Float) {
        var p = player.simdPosition
        var mv = SIMD3<Float>(Float(stick.width), 0, Float(stick.height)) / 60
        let len = simd_length(mv)
        if len > 1 { mv = mv / len }
        if len < 0.01 { mv = .zero }
        let spd: Float = 6.2 * (1 + stats[.speed] / 100) * artSpeedMul()
        if rollT > 0 {
            rollT -= dt
            p += rollDir * 17 * dt
            spark(p + SIMD3<Float>(0, 0.3, 0), UIColor.white, 1, 0.1, 0.5)
        } else if len > 0.05 {
            p += mv * spd * dt
            player.simdEulerAngles.y = atan2(mv.x, mv.z)
            dustT -= dt
            if dustT <= 0 { dustT = 0.16; dust(p) }
        }
        p = clampArena(p)
        player.simdPosition = p
        player.opacity = rollT > 0 ? 0.4 : 1
        poseHero(dt, moving: len > 0.05, rolling: rollT > 0)
        var target = SIMD3<Float>(p.x * 0.45, 10.5, p.z * 0.6 + 12)
        if shake > 0 {
            target.x += Float.random(in: -1...1) * shake * 0.6
            target.z += Float.random(in: -1...1) * shake * 0.6
        }
        camera.simdPosition += (target - camera.simdPosition) * min(1, dt * 9)
    }

    // MARK: 攻撃

    func nearest(_ from: SIMD3<Float>, _ maxD: Float) -> Foe? {
        var best: Foe?
        var bd = maxD
        for f in foes where f.hp > 0 && f.spawnT <= 0 {
            let d = dist2(f.pos, from) - f.radius
            if d < bd { bd = d; best = f }
        }
        return best
    }

    func aimDir() -> SIMD3<Float> {
        let p = player.simdPosition
        if aiming { return simd_normalize(SIMD3<Float>(Float(aimStick.width), 0, Float(aimStick.height))) }
        if let t = nearest(p, 16) { return dirTo(p, t.pos) }
        if pvp, let g = ghost { return dirTo(p, g.simdPosition) }
        return fwd()
    }

    var atkColor: UIColor { stats.element == .plain ? job.color : stats.element.color }

    func sendAtk(_ dir: SIMD3<Float>) {
        guard pvp else { return }
        net?.send(Packet(t: "atk", a: dir.x, b: dir.z, i: job.rawValue))
    }

    func attack() {
        lastAtkT = time
        if job == .bow && pro.arrows <= 0 {
            attackCool = 0.4
            popup("矢切れ", player.simdPosition, UIColor.orange, 1)
            return
        }
        FireNet.shared.atk += 1
        Sound.shared.play(.attack)
        let p = player.simdPosition
        let speedUp = 1 + stats[.aspd] / 100 + (stats.has(.rapid) ? 0.2 : 0)
        attackCool = job.interval / speedUp
        if aiming {
            let d = aimDir()
            player.simdEulerAngles.y = atan2(d.x, d.z)
        } else if let t = nearest(p, job == .sword ? 4.4 : 16) {
            let d = dirTo(p, t.pos)
            player.simdEulerAngles.y = atan2(d.x, d.z)
        } else if pvp, let g = ghost {
            let d = dirTo(p, g.simdPosition)
            player.simdEulerAngles.y = atan2(d.x, d.z)
        }
        let fw = fwd()
        swingAnim()
        sendAtk(fw)
        let extraPierce = stats.has(.pierce) ? 2 : 0
        switch job {
        case .sword:
            if comboT > 0 { combo = (combo + 1) % 3 } else { combo = 0 }
            comboT = 0.85
            let big = combo == 2
            if big { attackCool *= 1.4 }
            let reach: Float = (big ? 3.5 : 2.9) * (stats.has(.pierce) ? 1.15 : 1)
            let cosv: Float = big ? -1.1 : 0.35
            let mult: Float = big ? 1.9 : 1.0
            slashFX(p, big)
            for f in foes where f.hp > 0 && f.spawnT <= 0 {
                let dd = dist2(f.pos, p)
                if dd > reach + f.radius { continue }
                if simd_dot(dirTo(p, f.pos), fw) < cosv { continue }
                hit(f, mult, nil, false, big ? 2.5 : 1.2)
            }
            if pvp { pvpMelee(p, fw, reach, cosv, mult) }
            hitProps(p + fw * 1.2, 2.3)
        case .bow:
            pro.arrows -= 1
            fire(aimDir(), speed: 30, mult: 1.0, pierce: 2 + extraPierce, aoe: 0, arrow: true, color: atkColor, heals: false)
            hitProps(p + fw * 1.4, 2.2)
        case .mage:
            fire(aimDir(), speed: 15, mult: 1.0, pierce: extraPierce, aoe: 2.2, arrow: false, color: atkColor, heals: false)
            hitProps(p + fw * 1.4, 2.2)
        case .priest:
            fire(aimDir(), speed: 18, mult: 1.0, pierce: extraPierce, aoe: 0, arrow: false, color: UIColor.white, heals: true)
            hitProps(p + fw * 1.4, 2.2)
        }
    }

    func swingAnim() {
        atkAnimT = 0.34
        guard let w = playerWpn else { return }
        w.removeAllActions()
        w.simdEulerAngles = SIMD3<Float>(0, 0, 0)
        w.runAction(.sequence([.rotateBy(x: 1.3, y: 0, z: 0, duration: 0.06), .rotateBy(x: -1.3, y: 0, z: 0, duration: 0.1)]))
    }

    func fire(_ dir: SIMD3<Float>, speed: Float, mult: Float, pierce: Int, aoe: Float, arrow: Bool, color: UIColor, heals: Bool) {
        let p = player.simdPosition
        let node: SCNNode
        if arrow {
            node = glow(box(0.1, 0.1, 0.9), color, 0, 0, 0)
        } else {
            node = glow(ball(aoe > 0 ? 0.3 : 0.22), color, 0, 0, 0)
        }
        node.simdPosition = p + dir * 0.9 + SIMD3<Float>(0, 1.1, 0)
        node.simdEulerAngles.y = atan2(dir.x, dir.z)
        node.addParticleSystem(trailSystem(color))
        scene.rootNode.addChildNode(node)
        spark(node.simdPosition, color, 4, 0.1, 2)
        let s = Shot(node: node, vel: dir * speed, damage: 0, radius: aoe > 0 ? 0.6 : 0.45, mine: true, pierce: pierce, mult: mult, aoe: aoe, heals: heals)
        s.life = 1.2
        shots.append(s)
    }

    func bullet(_ from: SIMD3<Float>, _ dir: SIMD3<Float>, _ speed: Float, _ dmg: Float, _ color: UIColor, _ size: CGFloat = 0.22) {
        let n = glow(ball(size), color, 0, 0, 0)
        n.simdPosition = SIMD3<Float>(from.x, 1.0, from.z)
        n.addParticleSystem(trailSystem(color))
        scene.rootNode.addChildNode(n)
        let s = Shot(node: n, vel: dir * speed, damage: dmg, radius: Float(size) + 0.15, mine: false, pierce: 0, mult: 0, aoe: 0, heals: false)
        s.life = 4
        shots.append(s)
    }

    func radial(_ from: SIMD3<Float>, _ count: Int, _ speed: Float, _ dmg: Float, _ color: UIColor, _ offset: Float = 0) {
        for i in 0..<count {
            let a = Float(i) / Float(count) * 2 * Float.pi + offset
            bullet(from, SIMD3<Float>(sin(a), 0, cos(a)), speed, dmg, color)
        }
    }

    func fan(_ from: SIMD3<Float>, _ toward: SIMD3<Float>, _ count: Int, _ spread: Float, _ speed: Float, _ dmg: Float, _ color: UIColor) {
        for i in 0..<count {
            let t = count == 1 ? 0 : (Float(i) / Float(count - 1) - 0.5) * spread
            bullet(from, rot(toward, t), speed, dmg, color)
        }
    }

    func updateShots(_ dt: Float) {
        var keep: [Shot] = []
        let p = player.simdPosition
        for s in shots {
            s.node.simdPosition += s.vel * dt
            s.life -= dt
            var dead = s.life <= 0
            let sp = s.node.simdPosition
            if abs(sp.x) > 11 || abs(sp.z) > 10 { dead = true }
            if !dead {
                if s.mine {
                    if pvp, let g = ghost, dist2(sp, g.simdPosition) < s.radius + 0.8 {
                        pvpDamage(s.mult, nil)
                        if s.aoe > 0 { ring(sp, s.aoe, atkColor, 0.3) }
                        dead = true
                    }
                    if !dead {
                        for f in foes where f.hp > 0 && f.spawnT <= 0 {
                            if s.done.contains(ObjectIdentifier(f)) { continue }
                            if dist2(sp, f.pos) < s.radius + f.radius {
                                s.done.append(ObjectIdentifier(f))
                                hit(f, s.mult, nil, false, 0.8)
                                if s.heals { heal(maxHP * 0.02) }
                                if s.aoe > 0 {
                                    explode(sp, s.aoe, s.mult * 0.6, except: f)
                                    dead = true
                                    break
                                }
                                s.pierce -= 1
                                if s.pierce < 0 { dead = true; break }
                            }
                        }
                    }
                } else if invuln <= 0 && dist2(sp, p) < s.radius + 0.5 {
                    hurt(s.damage)
                    dead = true
                }
            }
            if dead { s.node.removeFromParentNode() } else { keep.append(s) }
        }
        shots = keep
    }

    func explode(_ at: SIMD3<Float>, _ r: Float, _ mult: Float, except: Foe?) {
        ring(at, r, atkColor, 0.35)
        spark(at + SIMD3<Float>(0, 0.5, 0), atkColor, 14, 0.14, 4)
        for f in foes where f.hp > 0 && f.spawnT <= 0 && f !== except {
            if dist2(f.pos, at) < r + f.radius { hit(f, mult, nil, false, 1, chain: false) }
        }
    }

    // MARK: ダメージ

    func hit(_ f: Foe, _ mult: Float, _ el: Element?, _ force: Bool, _ kb: Float, chain: Bool = true) {
        guard f.hp > 0, f.spawnT <= 0, !f.phased else { return }
        let e = el ?? stats.element
        var d = power * mult * Float.random(in: 0.92...1.08)
        var isWeak = false
        var resisted = false
        if e != .plain {
            d *= 1 + stats[.elem] / 100
            if e == f.frail { d *= 1.5; isWeak = true } else if e == f.resist { d *= 0.6; resisted = true }
        }
        if f.armored && !isWeak { d *= 0.7 }
        if f.state == 3 && !f.boss { d *= 1.3 }
        d *= 100 / (100 + Float(f.level) * 0.8)
        d *= 1 + 0.03 * Float(pro.rank(f.kind))
        d *= 1 + min(0.3, Float(streak) * 0.01)
        d *= 1 + Float(reapStacks) * 0.01
        if stats.has(.rage) && hp < maxHP * 0.5 { d *= 1.25 }
        if stats.has(.execute) && f.hp < f.full * 0.3 { d *= 1.4 }
        if chain { hitCount += 1 }
        if chain && stats.has(.overload) && hitCount % 10 == 0 { d *= 3; popup("過負荷！", f.pos, UIColor.red, 1.3) }
        var cc: Float = 0.05 + stats[.crit] / 100
        if isWeak { cc += 0.2 }
        let crit = Float.random(in: 0..<1) < cc
        if crit { d *= 1.5 + stats[.critDmg] / 100 }
        dealt(f, d)
        var label = "\(Int(d))"
        var color = UIColor.white
        var size: Float = 1
        if resisted { color = UIColor.lightGray; size = 0.8 }
        if isWeak { color = e.color; label = "弱点 " + label; size = 1.2 }
        if crit {
            color = UIColor.systemYellow; label += "!"; size = 1.7
        } else if e != .plain && !isWeak && !resisted {
            color = e.color
        }
        popup(label, f.pos, color, size)
        hitFX(f.pos, e == .plain ? UIColor.white : e.color, crit)
        squash(f)
        if f.hp > 0 && !f.boss && kb > 0 {
            f.knock += dirTo(player.simdPosition, f.pos) * 3.2 * kb
        }
        applyStatus(f, e, force)
        if stats[.steal] > 0 { heal(d * stats[.steal] / 100) }
        if crit { tap.impactOccurred() }
        if chain {
            if crit && stats.has(.chain) { chainLightning(from: f, mult) }
            if stats.has(.strike) && Float.random(in: 0..<1) < 0.15 {
                popup("追撃", f.pos, UIColor.systemOrange, 0.9)
                hit(f, mult * 0.7, el, false, 0, chain: false)
            }
            if stats.has(.frost) && Float.random(in: 0..<1) < 0.2 { applyStatus(f, .ice, true) }
        }
    }

    func applyStatus(_ f: Foe, _ e: Element, _ force: Bool) {
        let roll = Float.random(in: 0..<1)
        switch e {
        case .fire:
            if force || roll < 0.3 { if f.burn <= 0 { popup("炎上", f.pos, UIColor.orange, 0.8) }; f.burn = 3.5; f.burnT = 0.5 }
        case .ice:
            if force || roll < 0.4 { if f.slow <= 0 { popup("鈍足", f.pos, UIColor.cyan, 0.8) }; f.slow = f.boss ? 1.2 : 2.8 }
        case .bolt:
            if !f.boss && (force || roll < 0.25) { popup("麻痺", f.pos, UIColor.yellow, 0.8); f.stun = 0.8 }
        case .plain: break
        }
    }

    func dealt(_ f: Foe, _ d: Float) {
        let d = d * artDmgMul() * skillDmgMul(f)
        skillOnHit(f, d)
        if fxT("vamp") > 0 { hp = min(maxHP, hp + d * 0.12) }
        if netGuest && f.nid > 0 { FireNet.shared.queueDamage(f.nid, d) }   // ゲストの攻撃はホストの敵へ
        Sound.shared.play(d >= f.hp ? .kill : .hit)
        f.hp -= d
        if f.hp > 0 && f.hp < max(0.5, f.full * 0.003) { f.hp = 0 }   // ミリ残りは撃破扱い
        damageF += d
        dpsLog.append((time, d))
        if !f.boss { f.fill.simdScale.x = max(0.001, min(1, f.hp / f.full)) }
        f.flash = 0.08
        setFlash(f.node, UIColor(white: 0.55, alpha: 1))
        if f.boss {
            bossNow = max(0, f.hp)
            if f.phase == 1 && f.hp > 0 && f.hp < f.full * 0.5 { phaseUp(f, 2) }
            else if f.phase == 2 && depth >= 2 && f.hp > 0 && f.hp < f.full * 0.25 { phaseUp(f, 3) }
        }
    }

    func dot(_ f: Foe) {
        let d = power * 0.14 * (1 + stats[.elem] / 100) * 100 / (100 + Float(f.level) * 0.8)
        dealt(f, d)
        popup("\(Int(d))", f.pos, UIColor.orange, 0.7)
        spark(f.pos + SIMD3<Float>(0, 1, 0), UIColor.orange, 3, 0.1, 1.5)
    }

    func phaseUp(_ f: Foe, _ ph: Int) {
        f.phase = ph
        shake = 0.6
        thud.impactOccurred()
        ring(f.pos, 7, UIColor.red, 0.8)
        screenFlash(Color.red.opacity(0.25))
        if ph == 2 {
            f.frail = f.kind.bossFrail(2)
            bossWeak = f.frail
            say("\(f.kind.name)が激昂した！ 弱点が\(f.frail.name)に変化")
            showBanner("PHASE 2", "弱点：\(f.frail.name)")
            let adds: Kind
            switch f.kind {
            case .warden: adds = .slime
            case .queen: adds = .bat
            case .lord: adds = .charger
            case .broodmother: adds = .spider
            case .stormlord: adds = .wisp
            case .lich: adds = .ghost
            default: adds = .golem
            }
            for _ in 0..<2 { spawnFoe(adds, f.pos + rnd(4)) }
        } else {
            say("\(f.kind.name)が最終形態に！")
            showBanner("FINAL PHASE", "周回ボーナス：攻撃が激化")
        }
    }

    func hurt(_ amount: Float) {
        let amount = amount * artTakenMul()
        let ev = pro.skillLv("evasion")
        if ev > 0 && Float.random(in: 0..<1) < 0.02 * Float(ev) { popup("回避", player.simdPosition, UIColor.white, 1); return }
        if fxT("mist") > 0 || fxT("ghost") > 0 { return }   // 透明化中は狙われない
        guard invuln <= 0, phase == .play else { return }
        if stats.has(.mirror) && Float.random(in: 0..<1) < 0.1 {
            popup("反射！", player.simdPosition, UIColor.cyan, 1.2)
            invuln = 0.3
            return
        }
        let defv = (pvp && pvpNorm) ? 0 : stats.flatDef * (1 + stats[.def] / 100)
        var d = max(1, amount * 100 / (100 + defv))
        takenF += d
        streak = 0
        if shield > 0 {
            let ab = min(shield, d)
            shield -= ab; d -= ab
            popup("防", player.simdPosition, UIColor.cyan, 1.0)
            if d <= 0 { invuln = 0.2; return }
        }
        hp -= d
        invuln = 0.3
        shake = max(shake, 0.3)
        Sound.shared.play(.hurt)
        popup("-\(Int(d))", player.simdPosition, UIColor.systemRed, 1.3)
        spark(player.simdPosition + SIMD3<Float>(0, 1, 0), UIColor.red, 8, 0.12, 3)
        screenFlash(Color.red.opacity(0.22))
        thud.impactOccurred()
        let n = player
        setFlash(n, UIColor.red)
        after(0.12) { setFlash(n, nil) }
        if stats.has(.thorns) && !pvp {
            ring(player.simdPosition, 3.2, UIColor.green, 0.3)
            for f in foes where f.hp > 0 && dist2(f.pos, player.simdPosition) < 3.2 + f.radius { hit(f, 1.5, nil, false, 2, chain: false) }
        }
        if hp <= 0 && stats.has(.guardian) && !guardianUsed {
            guardianUsed = true
            hp = maxHP * 0.3
            invuln = 1.5
            ring(player.simdPosition, 5, UIColor.yellow, 0.6)
            showBanner("不屈！", "致死ダメージを耐えた")
        }
    }

    func heal(_ v: Float) {
        guard v > 0.5, hp < maxHP else { return }
        let a = min(v, maxHP - hp)
        hp += a
        if a >= 3 { popup("+\(Int(a))", player.simdPosition, UIColor.systemGreen, 0.9) }
    }

    func usePotion() {
        guard phase == .play, !paused, pro.potions > 0, hp < maxHP else { return }
        if !(stats.has(.alchemist) && Int.random(in: 0..<5) == 0) { pro.potions -= 1 }
        heal(maxHP * 0.45 * (1 + stats[.potion] / 100) * (stats.has(.alchemist) ? 1.5 : 1) * healMul())
        ring(player.simdPosition, 2, UIColor.green, 0.5)
        spark(player.simdPosition + SIMD3<Float>(0, 1, 0), UIColor.green, 20, 0.12, 3)
        feedAdd("🧪 回復薬を使った（残り\(pro.potions)）", .green)
    }

    // MARK: スキル

    func useSkill() {
        guard phase == .play, !paused, skillCool <= 0 else { return }
        skillCool = 8 * cdrMult
        atkAnimT = 0.34
        let p = player.simdPosition
        shake = max(shake, 0.2)
        castCircle(p, job.color)
        sendAtk(fwd())
        switch job {
        case .sword:
            ring(p, 4.6, UIColor.white, 0.45)
            spark(p + SIMD3<Float>(0, 1, 0), UIColor.white, 30, 0.16, 7)
            slashFX(p, true)
            for f in foes where f.hp > 0 && dist2(f.pos, p) < 4.6 + f.radius { hit(f, 3.2, nil, false, 2.5) }
            hitProps(p, 4.6)
        case .bow:
            let base = aimDir()
            for i in -2...2 {
                fire(rot(base, Float(i) * 0.2), speed: 28, mult: 1.7, pierce: 3 + (stats.has(.pierce) ? 2 : 0), aoe: 0, arrow: true, color: atkColor, heals: false)
            }
        case .mage:
            var c = p + fwd() * 5
            if let t = nearest(p, 20) { c = t.pos } else if pvp, let g = ghost { c = g.simdPosition }
            meteorFX(c, UIColor.orange)
            let target = c
            after(0.35) {
                for f in self.foes where f.hp > 0 && dist2(f.pos, target) < 4.2 + f.radius { self.hit(f, 4.0, .fire, true, 2) }
            }
        case .priest:
            heal(maxHP * 0.4)
            ring(p, 4, UIColor.green, 0.6)
            ring(p, 2.2, UIColor.white, 0.4)
            pillar(p, UIColor.white, 9, 0.6)
            for f in foes where f.hp > 0 && dist2(f.pos, p) < 3.8 + f.radius { hit(f, 2.4, nil, false, 2) }
        }
        if pvp { pvpSkill() }
    }

    func useArt() {
        guard phase == .play, !paused, artCool <= 0 else { return }
        artCool = 12 * cdrMult
        let e = stats.element
        let p = player.simdPosition
        shake = max(shake, 0.3)
        castCircle(p, e == .plain ? UIColor.white : e.color)
        sendAtk(fwd())
        switch e {
        case .plain:
            ring(p, 6, UIColor.white, 0.6)
            for f in foes where f.hp > 0 && dist2(f.pos, p) < 6.5 + f.radius { hit(f, 3.0, .plain, false, 3.5) }
        case .fire:
            ring(p, 5.5, UIColor.orange, 0.7)
            pillar(p, UIColor.orange, 10, 0.7)
            spark(p + SIMD3<Float>(0, 0.5, 0), UIColor.orange, 40, 0.2, 7)
            for f in foes where f.hp > 0 && dist2(f.pos, p) < 5.8 + f.radius { hit(f, 3.4, .fire, true, 2) }
        case .ice:
            ring(p, 6, UIColor.cyan, 0.7)
            spark(p + SIMD3<Float>(0, 0.5, 0), UIColor.cyan, 40, 0.16, 7)
            for f in foes where f.hp > 0 && dist2(f.pos, p) < 6.3 + f.radius { hit(f, 2.8, .ice, true, 2) }
        case .bolt:
            let targets = foes.filter { $0.hp > 0 }.sorted { dist2($0.pos, p) < dist2($1.pos, p) }.prefix(5)
            for f in targets {
                let b = glow(box(0.2, 9, 0.2), UIColor.yellow, f.pos.x, 4.5, f.pos.z)
                scene.rootNode.addChildNode(b)
                b.runAction(.sequence([.fadeOut(duration: 0.3), .removeFromParentNode()]))
                spark(f.pos + SIMD3<Float>(0, 0.5, 0), UIColor.yellow, 16, 0.14, 5)
                hit(f, 3.4, .bolt, true, 1)
            }
            ring(p, 2, UIColor.yellow, 0.4)
        }
        if pvp { pvpArt(e) }
    }

    func roll() {
        guard phase == .play, !paused, rollCool <= 0, rollT <= 0 else { return }
        var d = SIMD3<Float>(Float(stick.width), 0, Float(stick.height))
        if simd_length(d) < 3 { d = fwd() } else { d = simd_normalize(d) }
        rollDir = d
        rollT = 0.26
        rollCool = stats.has(.phantom) ? 0.6 : 0.85
        invuln = max(invuln, stats.has(.phantom) ? 0.55 : 0.38)
        player.simdEulerAngles.y = atan2(d.x, d.z)
        if stats.has(.blast) {
            let p = player.simdPosition
            ring(p, 3, UIColor.orange, 0.35)
            spark(p + SIMD3<Float>(0, 0.4, 0), UIColor.orange, 18, 0.15, 6)
            for f in foes where f.hp > 0 && dist2(f.pos, p) < 3 + f.radius { hit(f, 1.2, nil, false, 2, chain: false) }
        }
    }

    // MARK: 演出（基本）

    func popup(_ text: String, _ at: SIMD3<Float>, _ color: UIColor, _ size: Float = 1) {
        let crit = color == UIColor.systemYellow && text.hasSuffix("!")
        let img = damageImage(text, color, crit)
        let k: CGFloat = 0.0125 * CGFloat(size)
        let g = SCNPlane(width: img.size.width * k, height: img.size.height * k)
        let m = g.firstMaterial!
        m.diffuse.contents = img
        m.lightingModel = .constant
        m.isDoubleSided = true
        m.readsFromDepthBuffer = false
        m.writesToDepthBuffer = false
        let n = SCNNode(geometry: g)
        n.constraints = [SCNBillboardConstraint()]
        n.castsShadow = false
        n.renderingOrder = 100
        n.simdPosition = SIMD3<Float>(at.x + Float.random(in: -0.5...0.5), 2.3, at.z)
        n.scale = SCNVector3(0.3, 0.3, 0.3)
        scene.rootNode.addChildNode(n)
        let drift = CGFloat.random(in: -0.4...0.4)
        n.runAction(.sequence([
            .scale(to: crit ? 1.7 : 1.35, duration: 0.09),
            .scale(to: 1.0, duration: 0.12),
            .wait(duration: crit ? 0.3 : 0.14),
            .group([.moveBy(x: drift, y: 1.3, z: 0, duration: 0.45), .fadeOut(duration: 0.45), .scale(to: 0.75, duration: 0.45)]),
            .removeFromParentNode()]))
    }

    private func damageImage(_ text: String, _ color: UIColor, _ crit: Bool) -> UIImage {
        let base = UIFont.systemFont(ofSize: 64, weight: .black)
        let desc = base.fontDescriptor.withSymbolicTraits([.traitBold, .traitItalic]) ?? base.fontDescriptor
        let font = UIFont(descriptor: desc, size: 64)
        let str = text as NSString
        let t = str.size(withAttributes: [.font: font])
        let size = CGSize(width: ceil(t.width) + 40, height: ceil(t.height) + 24)
        let o = CGPoint(x: 18, y: 10)
        return UIGraphicsImageRenderer(size: size).image { r in
            let c = r.cgContext
            c.saveGState()
            c.setShadow(offset: CGSize(width: 4, height: 6), blur: 3, color: UIColor(white: 0, alpha: 0.7).cgColor)
            c.setLineJoin(.round)
            str.draw(at: o, withAttributes: [.font: font, .strokeColor: UIColor(white: 0.05, alpha: 1), .strokeWidth: 22])
            c.restoreGState()
            str.draw(at: o, withAttributes: [.font: font, .foregroundColor: crit ? UIColor(red: 1, green: 0.45, blue: 0.05, alpha: 1) : color])
            c.saveGState()
            c.clip(to: CGRect(x: 0, y: 0, width: size.width, height: size.height * 0.5))
            str.draw(at: o, withAttributes: [.font: font, .foregroundColor: crit ? UIColor(red: 1, green: 0.95, blue: 0.3, alpha: 1) : UIColor(white: 1, alpha: 0.4)])
            c.restoreGState()
        }
    }

    func spark(_ at: SIMD3<Float>, _ color: UIColor, _ n: Int, _ size: CGFloat, _ speed: CGFloat) {
        let ps = SCNParticleSystem()
        ps.birthRate = CGFloat(max(1, n)) * 10
        ps.emissionDuration = 0.1
        ps.loops = false
        ps.particleLifeSpan = 0.5
        ps.particleLifeSpanVariation = 0.2
        ps.particleVelocity = speed
        ps.particleVelocityVariation = speed / 2
        ps.particleSize = size
        ps.particleColor = color
        ps.spreadingAngle = 180
        ps.emitterShape = SCNSphere(radius: 0.2)
        ps.blendMode = .additive
        ps.isLightingEnabled = false
        ps.acceleration = SCNVector3(0, -5, 0)
        let node = SCNNode()
        node.simdPosition = at
        node.addParticleSystem(ps)
        scene.rootNode.addChildNode(node)
        node.runAction(.sequence([.wait(duration: 1.0), .removeFromParentNode()]))
    }

    func ring(_ at: SIMD3<Float>, _ radius: Float, _ color: UIColor, _ time: Double) {
        let g = SCNTorus(ringRadius: CGFloat(radius), pipeRadius: 0.09)
        let n = glow(g, color, at.x, 0.12, at.z)
        n.simdScale = SIMD3<Float>(repeating: 0.4)
        scene.rootNode.addChildNode(n)
        n.runAction(.sequence([.group([.scale(to: 1.05, duration: time), .fadeOut(duration: time)]), .removeFromParentNode()]))
    }

    /// 予告円。ダメージはゲームの時間（tick）で進むので、ポーズ中は完全に止まる
    func danger(_ at: SIMD3<Float>, _ r: Float, _ dmg: Float, time t: Float = 1.0, linger: Float = 0, color: UIColor = UIColor.red) {
        let z = Zone(at: SIMD3<Float>(at.x, 0, at.z), radius: r, time: t, damage: dmg, linger: linger)
        z.node.simdPosition = SIMD3<Float>(at.x, 0.07, at.z)
        let outer = SCNCylinder(radius: CGFloat(r), height: 0.02)
        outer.firstMaterial?.diffuse.contents = color.withAlphaComponent(0.28)
        outer.firstMaterial?.lightingModel = .constant
        outer.firstMaterial?.writesToDepthBuffer = false
        let o = SCNNode(geometry: outer)
        o.renderingOrder = 10
        let edge = glow(SCNTorus(ringRadius: CGFloat(r), pipeRadius: 0.05), color, 0, 0, 0)
        let inner = SCNCylinder(radius: CGFloat(r), height: 0.03)
        inner.firstMaterial?.diffuse.contents = color.withAlphaComponent(0.5)
        inner.firstMaterial?.lightingModel = .constant
        inner.firstMaterial?.writesToDepthBuffer = false
        let i = SCNNode(geometry: inner)
        i.renderingOrder = 11
        i.simdScale = SIMD3<Float>(repeating: 0.03)
        i.runAction(.scale(to: 1, duration: Double(t)))
        z.node.addChildNode(o); z.node.addChildNode(edge); z.node.addChildNode(i)
        scene.rootNode.addChildNode(z.node)
        zones.append(z)
    }

    func lineTele(_ from: SIMD3<Float>, _ dir: SIMD3<Float>, _ length: Float, _ width: Float, _ time: Double) {
        let g = SCNBox(width: CGFloat(width), height: 0.03, length: CGFloat(length), chamferRadius: 0)
        g.firstMaterial?.diffuse.contents = UIColor.red.withAlphaComponent(0.35)
        g.firstMaterial?.lightingModel = .constant
        g.firstMaterial?.writesToDepthBuffer = false
        let n = SCNNode(geometry: g)
        n.renderingOrder = 10
        let c = from + dir * (length / 2)
        n.simdPosition = SIMD3<Float>(c.x, 0.07, c.z)
        n.simdEulerAngles.y = atan2(dir.x, dir.z)
        scene.rootNode.addChildNode(n)
        // 予告線もゲーム時間で消す（scene.isPausedで止まるが念のためtimerと併用）
        n.runAction(.sequence([.wait(duration: time), .removeFromParentNode()]))
    }
}
