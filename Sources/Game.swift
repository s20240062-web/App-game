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

final class Foe {
    let node = SCNNode()
    let kind: Kind
    var frail: Element
    let resist: Element
    var hp: Float
    let full: Float
    let dmg: Float
    let speed: Float
    let radius: Float
    let elite: Bool
    let armored: Bool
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

    init(_ kind: Kind, hp: Float, dmg: Float, frail: Element, resist: Element, elite: Bool, area: Area) {
        self.kind = kind; self.hp = hp; self.full = hp; self.dmg = dmg
        self.frail = frail; self.resist = resist; self.elite = elite
        self.speed = kind.speed
        self.radius = kind.radius * (elite ? 1.3 : 1)
        self.armored = kind == .knight
        node.addChildNode(foeModel(kind, area.tint))
        if elite {
            node.simdScale = SIMD3<Float>(repeating: kind.isBoss ? 1 : 1.3)
            let ring = glow(SCNTorus(ringRadius: 0.95, pipeRadius: 0.05), goldUI, 0, 0.08, 0)
            ring.runAction(.repeatForever(.rotateBy(x: 0, y: 6.28, z: 0, duration: 3)))
            node.addChildNode(ring)
        }
        if !kind.isBoss {
            barRoot.simdPosition = SIMD3<Float>(0, kind.barY, 0)
            let bg = SCNBox(width: 1.3, height: 0.16, length: 0.04, chamferRadius: 0)
            bg.firstMaterial?.diffuse.contents = UIColor(white: 0.04, alpha: 1)
            bg.firstMaterial?.lightingModel = .constant
            let bgn = SCNNode(geometry: bg); bgn.name = "glow"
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
            barRoot.addChildNode(bgn); barRoot.addChildNode(fill); barRoot.addChildNode(icn)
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

enum PKind { case barrel, vein, chest, spring, altar }
final class Prop {
    let node: SCNNode
    let kind: PKind
    var hp: Float
    var used = false
    init(_ node: SCNNode, _ kind: PKind, _ hp: Float) { self.node = node; self.kind = kind; self.hp = hp }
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
    @Published var message = ""
    @Published var bossName = ""
    @Published var bossFrac: Float = 0
    @Published var bossNow: Float = 0
    @Published var bossMax: Float = 1
    @Published var bossWeak = Element.plain
    @Published var dps = 0
    @Published var runDamage = 0
    @Published var cdSkill: Float = 0
    @Published var cdArt: Float = 0
    @Published var cdRoll: Float = 0
    @Published var choices: [RoomType] = []
    @Published var altarOpen = false
    @Published var holdUI = false
    @Published var feed: [FeedItem] = []
    @Published var roomNo = 0
    @Published var room = RoomType.battle
    @Published var areaIdx = 0
    @Published var depth = 0
    @Published var pro = Progress.load() { didSet { pro.save() } }

    let scene = SCNScene()
    let camera = SCNNode()
    var player = SCNNode()
    var playerBody: SCNNode?
    var playerWpn: SCNNode?
    var stick = CGSize.zero
    var attacking = false
    var job = Job.sword
    var stats = Stats()
    var foes: [Foe] = []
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
    let tap = UIImpactFeedbackGenerator(style: .light)
    let thud = UIImpactFeedbackGenerator(style: .heavy)

    var paused: Bool { !choices.isEmpty || altarOpen || holdUI }
    var power: Float { pro.power(job, stats) }
    var cdrMult: Float { max(0.4, 1 - stats[.cdr] / 100) }
    var areaName: String { Area.all[areaIdx].name }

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
        camera.simdEulerAngles = SIMD3<Float>(-0.95, 0, 0)
        camera.simdPosition = SIMD3<Float>(0, 14.5, 16)
        scene.rootNode.addChildNode(camera)
        job = Job(rawValue: pro.job) ?? .sword
        CADisplayLink(target: self, selector: #selector(tick)).add(to: .main, forMode: .common)
    }

    // MARK: 開始・遷移

    func refreshStats() {
        stats = pro.stats()
        let old = maxHP
        maxHP = pro.maxHP(job, stats)
        if maxHP > old { hp = min(maxHP, hp + (maxHP - old)) }
        hp = min(hp, maxHP)
    }

    func start(job j: Job, area: Int, depth d: Int) {
        job = j; areaIdx = area; depth = d; roomNo = 0
        pro.job = j.rawValue
        pro.runs += 1
        stats = pro.stats()
        maxHP = pro.maxHP(job, stats)
        hp = maxHP
        kills = 0; runXP = 0; runGold = 0; runLv = 0; bestDPS = 0
        runMats = [:]; runGear = []; damageF = 0; takenF = 0
        dpsLog = []; feed = []; runStart = time
        skillCool = 0; artCool = 0; rollCool = 0; invuln = 0; combo = 0
        bossDone = false
        phase = .play
        enterRoom(.battle)
    }

    func toHub() {
        phase = .hub
        choices = []; altarOpen = false; holdUI = false
        bossFrac = 0
        foes = []; zones = []; shots = []; props = []; timers = []
        if pro.bestDPS < bestDPS { pro.bestDPS = bestDPS }
    }

    func nextArea() {
        guard areaIdx < Area.all.count - 1 else { return }
        areaIdx += 1; roomNo = 0; bossDone = false
        hp = min(maxHP, hp + maxHP * 0.5)
        phase = .play
        enterRoom(.battle)
    }

    func enterRoom(_ t: RoomType) {
        room = t; wave = 0; portalOpen = false; spawning = false; ambushed = false
        choices = []; altarOpen = false
        foes = []; zones = []; shots = []; props = []; timers = []
        stick = .zero
        buildEnv()
        spawnPlayer(SIMD3<Float>(0, 0, 6.2))
        let a = Area.all[areaIdx]
        switch t {
        case .battle:
            waves = 2; spawnWave(); scatterBarrels(Int.random(in: 3...5))
        case .elite:
            waves = 1; spawnElite(); scatterBarrels(2)
        case .boss:
            spawnBoss()
        case .treasure:
            openPortal(); addChests()
        case .mine:
            openPortal(); addVeins(); scatterBarrels(2)
        case .spring:
            openPortal(); addSpring()
        case .altar:
            openPortal(); addAltar()
        }
        let tail: String
        switch t {
        case .battle: tail = "敵を殲滅せよ"
        case .elite: tail = "精鋭が潜んでいる"
        case .boss: tail = "守護者が現れた！ 弱点を突け"
        case .treasure: tail = "宝箱に近づこう。ミミックに注意"
        case .mine: tail = "鉱脈を叩いて素材を掘ろう"
        case .spring: tail = "泉に入ると回復できる"
        case .altar: tail = "祭壇に近づくと取引ができる"
        }
        say("\(a.name)　\(roomNo + 1)/7　\(t.name)　\(tail)")
    }

    func spawnPlayer(_ pos: SIMD3<Float>) {
        let n = hero(job)
        n.simdPosition = pos
        n.simdEulerAngles.y = Float.pi
        playerBody = n.childNode(withName: "body", recursively: false)
        playerWpn = n.childNode(withName: "wpn", recursively: true)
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
        camera.simdPosition = SIMD3<Float>(0, 14.5, pos.z * 0.5 + 10.4)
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
        var pool: [RoomType] = [.battle, .battle, .battle, .elite, .elite, .treasure, .treasure, .mine, .mine, .spring, .altar]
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
        roomNo += 1
        enterRoom(t)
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

    // MARK: 出現

    func spawnPos(_ minDist: Float = 6) -> SIMD3<Float> {
        for _ in 0..<12 {
            let v = SIMD3<Float>(Float.random(in: -7.5...7.5), 0, Float.random(in: -7...1))
            if dist2(v, player.simdPosition) > minDist { return v }
        }
        return SIMD3<Float>(0, 0, -5)
    }

    @discardableResult
    func spawnFoe(_ k: Kind, _ pos: SIMD3<Float>, elite: Bool = false) -> Foe {
        let a = Area.all[areaIdx]
        var frail = k.frail
        var res = Element.plain
        if k.isBoss {
            frail = k.bossFrail(1); res = a.element
        } else if a.element != .plain {
            res = a.element
            if frail == a.element { frail = a.element.counter }
        }
        let hpv = k.baseHP * a.scale * (1 + 0.3 * Float(depth)) * (elite ? 3.2 : 1)
        let dmv = k.dmg * a.dmg * (1 + 0.15 * Float(depth)) * (elite ? 1.35 : 1)
        let f = Foe(k, hp: hpv, dmg: dmv, frail: frail, resist: res, elite: elite, area: a)
        f.pos = SIMD3<Float>(pos.x, 0, pos.z)
        f.node.opacity = 0
        f.node.runAction(.fadeIn(duration: 0.5))
        scene.rootNode.addChildNode(f.node)
        foes.append(f)
        spark(pos + SIMD3<Float>(0, 0.5, 0), a.glow, 8, 0.1, 2)
        return f
    }

    func spawnWave() {
        let a = Area.all[areaIdx]
        let n = min(9, 3 + areaIdx + roomNo / 2 + wave)
        for _ in 0..<n {
            let k = a.pool[Int.random(in: 0..<a.pool.count)]
            spawnFoe(k, spawnPos())
        }
        if waves > 1 { say("\(a.name)　\(roomNo + 1)/7　第\(wave + 1)波 / \(waves)") }
    }

    func spawnElite() {
        let a = Area.all[areaIdx]
        let k = a.pool[Int.random(in: 0..<a.pool.count)]
        spawnFoe(k, SIMD3<Float>(0, 0, -4), elite: true)
        for _ in 0..<(2 + areaIdx) {
            spawnFoe(a.pool[Int.random(in: 0..<a.pool.count)], spawnPos())
        }
    }

    func spawnBoss() {
        let k = Area.all[areaIdx].boss
        let f = spawnFoe(k, SIMD3<Float>(0, 0, -4.5))
        f.spawnT = 1.2
        bossName = k.name
        bossWeak = f.frail
        bossNow = f.hp; bossMax = f.full; bossFrac = 1
    }

    func scatterBarrels(_ n: Int) {
        for _ in 0..<n {
            let b = SCNNode()
            b.addChildNode(part(cyl(0.45, 0.9), UIColor.brown, 0, 0.45, 0))
            b.addChildNode(part(cyl(0.47, 0.08), UIColor(white: 0.25, alpha: 1), 0, 0.28, 0))
            b.addChildNode(part(cyl(0.47, 0.08), UIColor(white: 0.25, alpha: 1), 0, 0.72, 0))
            b.simdPosition = SIMD3<Float>(Float.random(in: -7.5...7.5), 0, Float.random(in: -6.5...4))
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
        let mimic = Int.random(in: 0..<10) == 0 ? Int.random(in: 0..<3) : -1
        let goldenIdx = Int.random(in: 0..<3)
        for (i, s) in spots.enumerated() {
            let golden = i == goldenIdx
            let n = chestNode(golden: golden)
            n.simdPosition = s
            n.name = i == mimic ? "mimic" : (golden ? "golden" : "chest")
            scene.rootNode.addChildNode(n)
            props.append(Prop(n, .chest, 1))
        }
    }

    func addVeins() {
        let a = Area.all[areaIdx]
        let c: UIColor
        switch a.ore {
        case .crystal: c = UIColor(red: 0.5, green: 0.9, blue: 1, alpha: 1)
        case .magma: c = UIColor(red: 1, green: 0.45, blue: 0.1, alpha: 1)
        default: c = UIColor(red: 0.9, green: 0.7, blue: 0.4, alpha: 1)
        }
        for _ in 0..<5 {
            let n = SCNNode()
            let r = part(ball(0.7), UIColor(white: 0.3, alpha: 1), 0, 0.5, 0)
            r.simdScale = SIMD3<Float>(1, 0.8, 1)
            n.addChildNode(r)
            for k in 0..<3 {
                n.addChildNode(glow(cone(0, 0.18, 0.7), c, Float(k) * 0.35 - 0.35, 1.0, Float(k % 2) * 0.2))
            }
            n.simdPosition = SIMD3<Float>(Float.random(in: -7.5...7.5), 0, Float.random(in: -6.5...3))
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
        let dt = Float(min(link.timestamp - last, 0.05))
        last = link.timestamp
        guard dt > 0, phase == .play, !paused else { return }
        time += dt
        updateTimers(dt)
        cooldowns(dt)
        movePlayer(dt)
        if attacking && attackCool <= 0 { attack() }
        updateShots(dt)
        updateFoes(dt)
        updateZones(dt)
        updateProps()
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
        attackCool -= dt; skillCool -= dt; artCool -= dt; rollCool -= dt
        invuln -= dt; comboT -= dt; shake = max(0, shake - dt)
        if msgT > 0 { msgT -= dt; if msgT <= 0 { message = "" } }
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
        let spd: Float = 6.2 * (1 + stats[.speed] / 100)
        if rollT > 0 {
            rollT -= dt
            p += rollDir * 17 * dt
            spark(p + SIMD3<Float>(0, 0.3, 0), UIColor.white, 1, 0.1, 0.5)
        } else if len > 0.05 {
            p += mv * spd * dt
            player.simdEulerAngles.y = atan2(mv.x, mv.z)
        }
        p.x = min(8.6, max(-8.6, p.x))
        p.z = min(7.6, max(-7.6, p.z))
        player.simdPosition = p
        player.opacity = rollT > 0 ? 0.4 : 1
        if let b = playerBody {
            if len > 0.05 || rollT > 0 { b.simdPosition.y = abs(sin(time * 13)) * 0.12 } else { b.simdPosition.y = sin(time * 2) * 0.03 }
        }
        var target = SIMD3<Float>(p.x * 0.3, 14.5, p.z * 0.5 + 10.4)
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
        if let t = nearest(p, 16) { return dirTo(p, t.pos) }
        return fwd()
    }

    var atkColor: UIColor { stats.element == .plain ? job.color : stats.element.color }

    func attack() {
        let p = player.simdPosition
        attackCool = job.interval
        if let t = nearest(p, job == .sword ? 4.4 : 16) {
            let d = dirTo(p, t.pos)
            player.simdEulerAngles.y = atan2(d.x, d.z)
        }
        let fw = fwd()
        swingAnim()
        switch job {
        case .sword:
            if comboT > 0 { combo = (combo + 1) % 3 } else { combo = 0 }
            comboT = 0.85
            let big = combo == 2
            if big { attackCool = job.interval * 1.4 }
            let reach: Float = big ? 3.5 : 2.9
            let cosv: Float = big ? -1.1 : 0.35
            let mult: Float = big ? 1.9 : 1.0
            slashFX(p, big)
            for f in foes where f.hp > 0 && f.spawnT <= 0 {
                let dd = dist2(f.pos, p)
                if dd > reach + f.radius { continue }
                if simd_dot(dirTo(p, f.pos), fw) < cosv { continue }
                hit(f, mult, nil, false, big ? 2.5 : 1.2)
            }
            hitProps(p + fw * 1.2, 2.3)
        case .bow:
            fire(aimDir(), speed: 30, mult: 1.0, pierce: 2, aoe: 0, arrow: true, color: atkColor, heals: false)
            hitProps(p + fw * 1.4, 2.2)
        case .mage:
            fire(aimDir(), speed: 15, mult: 1.0, pierce: 0, aoe: 2.2, arrow: false, color: atkColor, heals: false)
            hitProps(p + fw * 1.4, 2.2)
        case .priest:
            fire(aimDir(), speed: 18, mult: 1.0, pierce: 0, aoe: 0, arrow: false, color: UIColor.white, heals: true)
            hitProps(p + fw * 1.4, 2.2)
        }
    }

    func swingAnim() {
        guard let w = playerWpn else { return }
        w.removeAllActions()
        w.simdEulerAngles = SIMD3<Float>(0, 0, 0)
        w.runAction(.sequence([.rotateBy(x: 1.3, y: 0, z: 0, duration: 0.06), .rotateBy(x: -1.3, y: 0, z: 0, duration: 0.1)]))
    }

    func slashFX(_ p: SIMD3<Float>, _ big: Bool) {
        let heading = player.simdEulerAngles.y
        let c = SCNNode()
        c.simdPosition = SIMD3<Float>(p.x, 1.0, p.z)
        c.simdEulerAngles.y = big ? heading : heading - 1.1
        let col = stats.element == .plain ? UIColor.white : stats.element.color
        let len: CGFloat = big ? 1.8 : 1.3
        c.addChildNode(glow(box(0.14, 0.06, len), col, 0, 0, big ? 2.2 : 1.7))
        scene.rootNode.addChildNode(c)
        let spin: CGFloat = big ? 6.28 : 2.2
        c.runAction(.sequence([.group([.rotateBy(x: 0, y: spin, z: 0, duration: 0.14), .fadeOut(duration: 0.2)]), .removeFromParentNode()]))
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
        scene.rootNode.addChildNode(node)
        let s = Shot(node: node, vel: dir * speed, damage: 0, radius: aoe > 0 ? 0.6 : 0.45, mine: true, pierce: pierce, mult: mult, aoe: aoe, heals: heals)
        s.life = 1.2
        shots.append(s)
    }

    func bullet(_ from: SIMD3<Float>, _ dir: SIMD3<Float>, _ speed: Float, _ dmg: Float, _ color: UIColor, _ size: CGFloat = 0.22) {
        let n = glow(ball(size), color, 0, 0, 0)
        n.simdPosition = SIMD3<Float>(from.x, 1.0, from.z)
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
            if dist2(f.pos, at) < r + f.radius { hit(f, mult, nil, false, 1) }
        }
    }

    // MARK: ダメージ

    func hit(_ f: Foe, _ mult: Float, _ el: Element?, _ force: Bool, _ kb: Float) {
        guard f.hp > 0, f.spawnT <= 0 else { return }
        let e = el ?? stats.element
        var d = power * mult * Float.random(in: 0.92...1.08)
        var weak = false
        var resisted = false
        if e != .plain {
            d *= 1 + stats[.elem] / 100
            if e == f.frail { d *= 1.5; weak = true } else if e == f.resist { d *= 0.6; resisted = true }
        }
        if f.armored && !weak { d *= 0.7 }
        if f.state == 3 && !f.boss { d *= 1.3 }
        d *= 1 + 0.03 * Float(pro.rank(f.kind))
        var cc: Float = 0.05 + stats[.crit] / 100
        if weak { cc += 0.2 }
        let crit = Float.random(in: 0..<1) < cc
        if crit { d *= 1.5 + stats[.critDmg] / 100 }
        dealt(f, d)
        var label = "\(Int(d))"
        var color = UIColor.white
        var size: Float = 1
        if resisted { color = UIColor.lightGray; size = 0.8 }
        if weak { color = e.color; label = "弱点 " + label; size = 1.2 }
        if crit { color = UIColor.systemYellow; label += "!"; size = 1.7 }
        else if e != .plain && !weak && !resisted { color = e.color }
        popup(label, f.pos, color, size)
        if f.hp > 0 && !f.boss && kb > 0 {
            f.knock += dirTo(player.simdPosition, f.pos) * 3.2 * kb
        }
        applyStatus(f, e, force)
        if stats[.steal] > 0 { heal(d * stats[.steal] / 100) }
        if crit { tap.impactOccurred() }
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

    /// 敵にダメージを与える共通処理
    func dealt(_ f: Foe, _ d: Float) {
        f.hp -= d
        damageF += d
        dpsLog.append((time, d))
        if !f.boss { f.fill.simdScale.x = max(0.001, f.hp / f.full) }
        f.flash = 0.08
        setFlash(f.node, UIColor(white: 0.55, alpha: 1))
        if f.boss {
            bossNow = max(0, f.hp)
            if f.phase == 1 && f.hp > 0 && f.hp < f.full * 0.5 { phaseTwo(f) }
        }
    }

    func dot(_ f: Foe) {
        let d = power * 0.14 * (1 + stats[.elem] / 100)
        dealt(f, d)
        popup("\(Int(d))", f.pos, UIColor.orange, 0.7)
        spark(f.pos + SIMD3<Float>(0, 1, 0), UIColor.orange, 3, 0.1, 1.5)
    }

    func phaseTwo(_ f: Foe) {
        f.phase = 2
        f.frail = f.kind.bossFrail(2)
        bossWeak = f.frail
        shake = 0.6
        thud.impactOccurred()
        ring(f.pos, 7, UIColor.red, 0.8)
        say("\(f.kind.name)が激昂した！ 弱点が\(f.frail.name)に変化")
        let adds: Kind = f.kind == .warden ? .slime : (f.kind == .queen ? .bat : .charger)
        for _ in 0..<2 { spawnFoe(adds, f.pos + rnd(4)) }
    }

    func hurt(_ amount: Float) {
        guard invuln <= 0, phase == .play else { return }
        let defv = stats.flatDef * (1 + stats[.def] / 100)
        let d = max(1, amount * 100 / (100 + defv))
        hp -= d
        takenF += d
        invuln = 0.3
        shake = max(shake, 0.3)
        popup("-\(Int(d))", player.simdPosition, UIColor.systemRed, 1.3)
        spark(player.simdPosition + SIMD3<Float>(0, 1, 0), UIColor.red, 8, 0.12, 3)
        thud.impactOccurred()
        let n = player
        setFlash(n, UIColor.red)
        after(0.12) { setFlash(n, nil) }
    }

    func heal(_ v: Float) {
        guard v > 0.5, hp < maxHP else { return }
        let a = min(v, maxHP - hp)
        hp += a
        if a >= 3 { popup("+\(Int(a))", player.simdPosition, UIColor.systemGreen, 0.9) }
    }

    func usePotion() {
        guard phase == .play, !paused, pro.potions > 0, hp < maxHP else { return }
        pro.potions -= 1
        heal(maxHP * 0.45)
        ring(player.simdPosition, 2, UIColor.green, 0.5)
        feedAdd("🧪 回復薬を使った（残り\(pro.potions)）", .green)
    }

    // MARK: スキル

    func useSkill() {
        guard phase == .play, !paused, skillCool <= 0 else { return }
        skillCool = 8 * cdrMult
        let p = player.simdPosition
        shake = max(shake, 0.2)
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
                fire(rot(base, Float(i) * 0.2), speed: 28, mult: 1.7, pierce: 3, aoe: 0, arrow: true, color: atkColor, heals: false)
            }
        case .mage:
            var c = p + fwd() * 5
            if let t = nearest(p, 20) { c = t.pos }
            ring(c, 4.2, UIColor.orange, 0.6)
            spark(c + SIMD3<Float>(0, 0.5, 0), UIColor.orange, 40, 0.18, 6)
            for f in foes where f.hp > 0 && dist2(f.pos, c) < 4.2 + f.radius { hit(f, 4.0, .fire, true, 2) }
        case .priest:
            heal(maxHP * 0.4)
            ring(p, 4, UIColor.green, 0.6)
            ring(p, 2.2, UIColor.white, 0.4)
            for f in foes where f.hp > 0 && dist2(f.pos, p) < 3.8 + f.radius { hit(f, 2.4, nil, false, 2) }
        }
    }

    func useArt() {
        guard phase == .play, !paused, artCool <= 0 else { return }
        artCool = 12 * cdrMult
        let e = stats.element
        let p = player.simdPosition
        shake = max(shake, 0.3)
        switch e {
        case .plain:
            ring(p, 6, UIColor.white, 0.6)
            for f in foes where f.hp > 0 && dist2(f.pos, p) < 6.5 + f.radius { hit(f, 3.0, .plain, false, 3.5) }
        case .fire:
            ring(p, 5.5, UIColor.orange, 0.7)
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
    }

    func roll() {
        guard phase == .play, !paused, rollCool <= 0, rollT <= 0 else { return }
        var d = SIMD3<Float>(Float(stick.width), 0, Float(stick.height))
        if simd_length(d) < 3 { d = fwd() } else { d = simd_normalize(d) }
        rollDir = d
        rollT = 0.26
        rollCool = 0.85
        invuln = max(invuln, 0.38)
        player.simdEulerAngles.y = atan2(d.x, d.z)
    }

    // MARK: 演出

    func popup(_ text: String, _ at: SIMD3<Float>, _ color: UIColor, _ size: Float = 1) {
        let t = SCNText(string: text, extrusionDepth: 0)
        t.font = UIFont.boldSystemFont(ofSize: 10)
        t.flatness = 0.3
        let n = SCNNode(geometry: t)
        t.firstMaterial?.diffuse.contents = color
        t.firstMaterial?.lightingModel = .constant
        t.firstMaterial?.readsFromDepthBuffer = false
        let (mn, mx) = n.boundingBox
        n.pivot = SCNMatrix4MakeTranslation((mx.x + mn.x) / 2, (mx.y + mn.y) / 2, 0)
        n.simdPosition = SIMD3<Float>(at.x + Float.random(in: -0.5...0.5), 2.3, at.z + 0.5)
        n.simdScale = SIMD3<Float>(repeating: 0.075 * size)
        n.simdEulerAngles.x = -0.95
        n.renderingOrder = 100
        scene.rootNode.addChildNode(n)
        n.runAction(.sequence([.group([.moveBy(x: 0, y: 1.4, z: 0, duration: 0.75), .fadeOut(duration: 0.75)]), .removeFromParentNode()]))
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
        n.runAction(.sequence([.wait(duration: time), .removeFromParentNode()]))
    }

    // MARK: 敵AI

    func updateFoes(_ dt: Float) {
        let p = player.simdPosition
        for f in foes {
            if f.hp <= 0 { continue }
            if f.spawnT > 0 { f.spawnT -= dt; continue }
            if f.flash > 0 { f.flash -= dt; if f.flash <= 0 { setFlash(f.node, nil) } }
            if f.burn > 0 {
                f.burn -= dt; f.burnT -= dt
                if f.burnT <= 0 { f.burnT = 0.5; dot(f) }
            }
            if f.slow > 0 { f.slow -= dt }
            if f.stun > 0 { f.stun -= dt; continue }
            if simd_length(f.knock) > 0.05 {
                f.pos += f.knock * dt
                f.knock *= max(0, 1 - 9 * dt)
            } else {
                f.knock = SIMD3<Float>(0, 0, 0)
            }
            var fp = f.pos
            fp.x = min(8.6, max(-8.6, fp.x)); fp.z = min(7.6, max(-7.6, fp.z))
            f.pos = fp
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
            case .warden, .queen, .lord:
                bossAI(f, to, dist, dt, sp)
            }
        }
    }

    func bossAI(_ f: Foe, _ to: SIMD3<Float>, _ dist: Float, _ dt: Float, _ sp: Float) {
        let p = player.simdPosition
        let enraged = f.phase == 2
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
        let mulCool: Float = enraged ? 0.72 : 1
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
                f.cool = 2.8 * mulCool
            case 1:
                let n = enraged ? 8 : 5
                for i in 0..<n { danger(i == 0 ? p : p + rnd(5), 1.9, f.dmg * 1.1, time: 1.0 + Float(i) * 0.1) }
                popup("落石！", f.pos, UIColor.orange, 1.4)
                f.cool = 2.6 * mulCool
            default:
                radial(f.pos, enraged ? 18 : 12, 7, f.dmg * 0.7, UIColor.systemTeal)
                f.cool = 2.4 * mulCool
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
                f.cool = 3.0 * mulCool
            case 1:
                let n = enraged ? 10 : 6
                for i in 0..<n {
                    after(Float(i) * 0.12) {
                        self.danger(self.player.simdPosition + rnd(3.2), 1.5, f.dmg, time: 0.9, color: UIColor.cyan)
                    }
                }
                popup("氷柱！", f.pos, UIColor.cyan, 1.4)
                f.cool = 3.2 * mulCool
            case 2:
                spark(f.pos + SIMD3<Float>(0, 1, 0), UIColor.cyan, 20, 0.16, 5)
                f.pos = SIMD3<Float>(Float.random(in: -7...7), 0, Float.random(in: -7...-1))
                spark(f.pos + SIMD3<Float>(0, 1, 0), UIColor.cyan, 20, 0.16, 5)
                after(0.25) {
                    let o = f.pos
                    self.fan(o, dirTo(o, self.player.simdPosition), 5, 0.6, 10, f.dmg * 0.8, UIColor.cyan)
                }
                f.cool = 2.0 * mulCool
            default:
                if enraged {
                    f.spiral = 3.2
                    popup("螺旋弾！", f.pos, UIColor.cyan, 1.4)
                } else {
                    radial(f.pos, 14, 7, f.dmg * 0.7, UIColor.cyan)
                }
                f.cool = 3.6 * mulCool
            }
        case .lord:
            switch k % 4 {
            case 0:
                for i in 0..<5 { danger(i == 0 ? p : p + rnd(5.5), 2.3, f.dmg * 0.9, time: 1.1, linger: 4, color: UIColor.orange) }
                popup("溶岩！", f.pos, UIColor.orange, 1.4)
                f.cool = 3.0 * mulCool
            case 1:
                f.state = 1; f.stateT = 0.9; f.dir = to
                lineTele(f.pos, to, 14, 2.8, 0.9)
                popup("突進！", f.pos, UIColor.red, 1.6)
                f.cool = 3.2 * mulCool
            case 2:
                let n = enraged ? 11 : 7
                for i in 0..<n {
                    after(Float(i) * 0.14) {
                        self.danger(self.player.simdPosition + rnd(6), 2.0, f.dmg * 1.2, time: 1.2, color: UIColor.orange)
                    }
                }
                popup("隕石！", f.pos, UIColor.orange, 1.4)
                f.cool = 3.4 * mulCool
            default:
                radial(f.pos, 16, 7, f.dmg * 0.7, UIColor.orange)
                if enraged {
                    let o = f.pos
                    after(0.6) { self.radial(o, 16, 7, f.dmg * 0.7, UIColor.orange, 0.2) }
                }
                f.cool = 3.0 * mulCool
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

    // MARK: 探索物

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
        let a = Area.all[areaIdx]
        let dr = min(2.0, 1 + stats[.drop] / 100)
        let pos = pr.node.simdPosition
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
                let n = 2 + areaIdx
                for _ in 0..<n { spawnFoe(a.pool[Int.random(in: 0..<a.pool.count)], spawnPos(5)) }
            }
        }
    }

    func updateProps() {
        let p = player.simdPosition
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
            default: break
            }
        }
    }

    func openChest(_ pr: Prop) {
        pr.used = true
        let a = Area.all[areaIdx]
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
        pr.node.childNode(withName: "lid", recursively: false)?.runAction(.rotateBy(x: -1.8, y: 0, z: 0, duration: 0.3))
        spark(pos + SIMD3<Float>(0, 0.8, 0), UIColor.yellow, 16, 0.14, 4)
        addGold(Int(Float.random(in: 40...90) * (1 + Float(areaIdx)) * (golden ? 2 : 1)))
        give(a.ore, Int(Float(Int.random(in: 2...4) + (golden ? 3 : 0)) * dr))
        if let m = a.mobMats.randomElement() { give(m, Int.random(in: 1...3)) }
        if golden { give(.core, 1) }
        if golden { dropGear([0, 20, 45, 30, 5]) } else if Int.random(in: 0..<100) < 25 { dropGear([45, 35, 15, 5, 0]) }
    }

    // MARK: 報酬

    func addGold(_ n: Int) {
        guard n > 0 else { return }
        pro.gold += n; runGold += n
        feedAdd("🪙 +\(n)", Color.yellow)
    }

    func give(_ m: Mat, _ n: Int) {
        guard n > 0 else { return }
        pro.add(m, n)
        runMats[m, default: 0] += n
        feedAdd("\(m.icon) \(m.name) ×\(n)")
    }

    func dropGear(_ w: [Float]) {
        let slot = Slot.allCases[Int.random(in: 0..<Slot.allCases.count)]
        let el = Element.allCases[Int.random(in: 0..<Element.allCases.count)]
        let g = Gear.make(slot, tier: areaIdx, rarity: Gear.rollRarity(w), element: el)
        pro.addGear(g)
        runGear.append(g)
        feedAdd("\(g.slot.icon) \(g.name)【\(g.rarityName)】入手！", g.color)
        popup("装備入手！", player.simdPosition, Gear.rarityColors[g.rarity], 1.3)
    }

    func gainXP(_ n: Int) {
        runXP += n
        var p = pro
        p.xp += n
        var up = 0
        while p.level < 40 && p.xp >= p.xpNeed {
            p.xp -= p.xpNeed; p.level += 1; p.points += 2; up += 1
        }
        if p.level >= 40 { p.xp = min(p.xp, p.xpNeed) }
        pro = p
        if up > 0 {
            runLv += up
            refreshStats()
            hp = min(maxHP, hp + maxHP * 0.3)
            popup("LEVEL UP!", player.simdPosition, UIColor.systemYellow, 1.8)
            say("レベル \(pro.level) ！ 能力ポイント +\(up * 2)")
            feedAdd("⭐ Lv\(pro.level) 能力ポイント+\(up * 2)", Color.yellow)
        }
    }

    func kill(_ f: Foe) {
        let p = f.pos
        spark(SIMD3<Float>(p.x, 0.8, p.z), f.boss ? UIColor.orange : f.frail.color, f.boss ? 40 : 14, 0.14, 5)
        f.node.removeFromParentNode()
        kills += 1
        pro.kills[f.kind.rawValue, default: 0] += 1
        let mulXP: Float = (1 + 0.6 * Float(areaIdx)) * (f.elite ? 3 : 1)
        gainXP(Int(Float(f.kind.xp) * mulXP))
        let dr = min(2.0, 1 + stats[.drop] / 100)
        let a = Area.all[areaIdx]
        if f.kind != .slime || true {
            if let m = f.kind.drop, !f.boss {
                let chance: Float = f.kind == .mage ? 0.3 : 0.55
                if Float.random(in: 0..<1) < chance * dr { give(m, f.elite ? 3 : 1) }
            }
        }
        if f.kind != .mini && !f.boss && Float.random(in: 0..<1) < 0.18 * dr { give(a.ore, 1) }
        let gv = Float.random(in: 3...8) * (1 + Float(areaIdx) * 1.2) * (f.elite ? 3 : 1)
        if f.kind != .mini { addGold(Int(gv)) }
        if f.elite { dropGear([10, 40, 35, 13, 2]) } else if !f.boss && Float.random(in: 0..<1) < 0.03 * dr { dropGear([60, 32, 7, 1, 0]) }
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
        addGold(200 * (areaIdx + 1))
        dropGear([0, 10, 45, 35, 10])
        if depth >= 1 { dropGear([0, 20, 45, 28, 7]) }
        pro.cleared = max(pro.cleared, areaIdx + 1)
        if areaIdx == Area.all.count - 1 && depth >= pro.depth && pro.depth < 9 {
            pro.depth += 1
            feedAdd("🔓 難度 \(pro.depth + 1) が解放された！", Color.yellow)
        }
        for o in foes where o !== f && o.hp > 0 { o.hp = 0 }
        zones.forEach { $0.time = 0.01 }
        shake = 0.8
        say("守護者を討ち取った！")
        after(2.0) { if self.phase == .play { self.phase = .win } }
    }

    // MARK: 進行管理

    func checkFlow() {
        if hp <= 0 {
            hp = 0
            if pro.bestDPS < bestDPS { pro.bestDPS = bestDPS }
            phase = .lose
            return
        }
        let dead = foes.filter { $0.hp <= 0 }
        if !dead.isEmpty {
            for f in dead { kill(f) }
            foes.removeAll { $0.hp <= 0 }
        }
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
        if room == .boss && foes.isEmpty && bossDone == false && !spawning {
            // 念のため（ボスがいない状態）
            bossDone = true
            after(0.5) { if self.phase == .play { self.phase = .win } }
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
            let fr = max(0, b.hp / b.full)
            if abs(fr - bossFrac) > 0.001 { bossFrac = fr }
            bossNow = max(0, b.hp); bossMax = b.full
            if bossWeak != b.frail { bossWeak = b.frail }
        } else if bossFrac != 0 {
            bossFrac = 0
        }
        let cs = max(0, min(1, skillCool / (8 * cdrMult)))
        let ca = max(0, min(1, artCool / (12 * cdrMult)))
        let cr = max(0, min(1, rollCool / 0.85))
        if abs(cs - cdSkill) > 0.01 { cdSkill = cs }
        if abs(ca - cdArt) > 0.01 { cdArt = ca }
        if abs(cr - cdRoll) > 0.01 { cdRoll = cr }
        if !feed.isEmpty {
            let before = feed.count
            feed.removeAll { time - $0.t > 5 }
            if feed.count == before { return }
        }
    }
}
