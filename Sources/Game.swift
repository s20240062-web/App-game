import SwiftUI
import SceneKit

let gold = Color(red: 0.79, green: 0.64, blue: 0.36)
let ink = Color(white: 0.09)

@main struct RelicKeepApp: App {
    var body: some Scene { WindowGroup { RootView().preferredColorScheme(.dark) } }
}

enum Job: String, CaseIterable, Identifiable {
    case sword = "剣士", bow = "弓使い", mage = "魔法使い", priest = "僧侶"
    var id: String { rawValue }
    var hp: Float { [.sword: 160, .bow: 100, .mage: 90, .priest: 130][self]! }
    var range: Float { [.sword: 2.6, .bow: 9, .mage: 7, .priest: 3][self]! }
    var damage: Float { [.sword: 22, .bow: 15, .mage: 20, .priest: 15][self]! }
    var interval: Float { [.sword: 0.45, .bow: 0.5, .mage: 0.8, .priest: 0.55][self]! }
    var skill: String { [.sword: "回転斬り", .bow: "連射", .mage: "爆炎", .priest: "癒し"][self]! }
    var color: UIColor { [.sword: .systemRed, .bow: .systemGreen, .mage: .systemPurple, .priest: .white][self]! }
}

final class Foe {
    let node: SCNNode; var hp: Float; let boss: Bool; var cool: Float = 1
    init(_ node: SCNNode, _ hp: Float, _ boss: Bool) { self.node = node; self.hp = hp; self.boss = boss }
}

func part(_ g: SCNGeometry, _ c: UIColor, _ x: Float, _ y: Float, _ z: Float) -> SCNNode {
    g.firstMaterial?.diffuse.contents = c
    let n = SCNNode(geometry: g); n.simdPosition = SIMD3(x, y, z); return n
}
func box(_ w: CGFloat, _ h: CGFloat, _ l: CGFloat) -> SCNBox { SCNBox(width: w, height: h, length: l, chamferRadius: 0.06) }
func cone(_ top: CGFloat, _ bottom: CGFloat, _ h: CGFloat) -> SCNCone {
    let c = SCNCone(topRadius: top, bottomRadius: bottom, height: h); c.radialSegmentCount = 7; return c
}
func ball(_ r: CGFloat) -> SCNSphere { let s = SCNSphere(radius: r); s.isGeodesic = true; s.segmentCount = 6; return s }

func hero(_ job: Job) -> SCNNode {
    let n = SCNNode(), skin = UIColor(red: 0.95, green: 0.77, blue: 0.62, alpha: 1), wood = UIColor.brown
    [part(cone(0.3, 0.5, 0.9), job.color, 0, 0.75, 0), part(ball(0.33), skin, 0, 1.5, 0),
     part(box(0.2, 0.35, 0.25), .darkGray, -0.2, 0.18, 0), part(box(0.2, 0.35, 0.25), .darkGray, 0.2, 0.18, 0)].forEach(n.addChildNode)
    switch job {
    case .sword:
        n.addChildNode(part(box(0.12, 0.1, 1.2), .lightGray, 0.55, 0.8, 0.5))
        n.addChildNode(part(box(0.12, 0.7, 0.55), .gray, -0.55, 0.8, 0.15))
        n.addChildNode(part(cone(0.05, 0.36, 0.35), .gray, 0, 1.8, 0))
    case .bow:
        n.addChildNode(part(box(0.08, 1.3, 0.1), wood, 0.55, 0.95, 0.3))
        n.addChildNode(part(cone(0, 0.4, 0.45), job.color, 0, 1.85, 0))
    case .mage:
        n.addChildNode(part(box(0.08, 1.5, 0.08), wood, 0.55, 0.9, 0.2))
        n.addChildNode(part(ball(0.16), .cyan, 0.55, 1.75, 0.2))
        n.addChildNode(part(cone(0, 0.48, 0.8), job.color, 0, 2.05, 0))
    case .priest:
        n.addChildNode(part(box(0.08, 1.4, 0.08), .systemYellow, 0.55, 0.9, 0.2))
        n.addChildNode(part(box(0.45, 0.1, 0.08), .systemYellow, 0.55, 1.45, 0.2))
        n.addChildNode(part(cone(0.15, 0.3, 0.5), job.color, 0, 1.9, 0))
    }
    return n
}

func monster(boss: Bool) -> SCNNode {
    let n = SCNNode(), c: UIColor = boss ? .systemIndigo : .systemTeal
    n.addChildNode(part(ball(0.6), c, 0, 0.65, 0))
    for x: Float in [-0.22, 0.22] {
        n.addChildNode(part(ball(0.1), .yellow, x, 0.8, 0.55))
        n.addChildNode(part(cone(0, 0.14, 0.45), .lightGray, x * 1.6, 1.3, 0))
    }
    if boss { n.simdScale = SIMD3(repeating: 2.4) }
    return n
}

@MainActor final class Game: NSObject, ObservableObject {
    enum Phase { case title, play, win, lose }
    @Published var phase = Phase.title
    @Published var hp: Float = 1
    @Published var message = ""
    @Published var skillWait: Int = 0
    @Published var weapon = UserDefaults.standard.integer(forKey: "weapon")
    @Published var armor = UserDefaults.standard.integer(forKey: "armor")
    let scene = SCNScene(), camera = SCNNode()
    var stick = CGSize.zero, attacking = false, job = Job.sword
    private var player = SCNNode(), foes: [Foe] = [], gates: [SCNNode] = []
    private var room = 0, wave = 0, cool: Float = 0, skillCool: Float = 0, last: CFTimeInterval = 0

    override init() {
        super.init()
        scene.background.contents = UIColor(white: 0.05, alpha: 1)
        CADisplayLink(target: self, selector: #selector(tick)).add(to: .main, forMode: .common)
    }

    func start(_ j: Job) {
        job = j; room = 0; wave = 0; cool = 0; skillCool = 0; hp = 1; stick = .zero; attacking = false; foes = []; gates = []
        scene.rootNode.childNodes.forEach { $0.removeFromParentNode() }
        let root = scene.rootNode
        camera.camera = SCNCamera(); camera.camera?.fieldOfView = 55
        camera.simdEulerAngles = SIMD3(-0.95, 0, 0); root.addChildNode(camera)
        let sun = SCNNode(); sun.light = SCNLight(); sun.light?.type = .directional
        sun.light?.castsShadow = true; sun.light?.shadowRadius = 3; sun.light?.intensity = 900
        sun.light?.shadowColor = UIColor(white: 0, alpha: 0.5)
        sun.simdEulerAngles = SIMD3(-1.1, 0.5, 0); root.addChildNode(sun)
        let amb = SCNNode(); amb.light = SCNLight(); amb.light?.type = .ambient; amb.light?.intensity = 350; root.addChildNode(amb)
        for r in 0..<4 {
            let z = Float(-r * 20)
            for ix in -3...3 { for iz in -5...4 {
                let shade = CGFloat((ix + iz) & 1 == 0 ? 0.30 : 0.26) + CGFloat.random(in: -0.015...0.015)
                root.addChildNode(part(box(1.98, 0.4, 1.98), UIColor(white: shade, alpha: 1), Float(ix * 2), -0.2, z + Float(iz * 2 + 1)))
            } }
            for side: Float in [-7.5, 7.5] {
                root.addChildNode(part(box(1, 1.6, 20), .darkGray, side, 0.8, z))
                for dz: Float in [-7, 0, 7] {
                    root.addChildNode(part(cone(0.3, 0.4, 2.4), .gray, side * 0.88, 1.2, z + dz))
                    root.addChildNode(part(ball(0.22), .orange, side * 0.88, 2.6, z + dz))
                }
            }
            let gate = part(box(14, 2, 0.6), .brown, 0, 1, z - 10); root.addChildNode(gate); gates.append(gate)
        }
        player = hero(j); player.simdPosition = SIMD3(0, 0, 6); root.addChildNode(player)
        phase = .play; spawn()
    }

    private func spawn() {
        let boss = room == 3
        let count = boss ? 1 : 3 + room + wave
        for i in 0..<count {
            let n = monster(boss: boss)
            n.simdPosition = SIMD3(boss ? 0 : Float(i % 4) * 3 - 4.5, 0, Float(-room * 20) - 3 - Float(i / 4) * 2)
            scene.rootNode.addChildNode(n)
            foes.append(Foe(n, boss ? 900 : 45 + Float(room) * 10, boss))
        }
        message = boss ? "ボス戦　赤い円の外へ逃げる" : "第\(room + 1)の間　\(wave + 1) / 2波"
    }

    private func ring(_ at: SIMD3<Float>, _ radius: Float, _ color: UIColor, _ time: Double) {
        let t = SCNTorus(ringRadius: CGFloat(radius), pipeRadius: 0.08)
        let n = part(t, color, at.x, 0.1, at.z); scene.rootNode.addChildNode(n)
        n.runAction(.sequence([.fadeOut(duration: time), .removeFromParentNode()]))
    }

    private func shot(_ to: SIMD3<Float>) {
        let n = part(ball(0.18), job == .mage ? .orange : .white, player.simdPosition.x, 1, player.simdPosition.z)
        scene.rootNode.addChildNode(n)
        n.runAction(.sequence([.move(to: SCNVector3(to.x, 0.8, to.z), duration: 0.12), .removeFromParentNode()]))
    }

    private func distance(_ f: Foe) -> Float { simd_distance(f.node.simdPosition, player.simdPosition) }
    private var power: Float { job.damage * (1 + Float(weapon) * 0.08) }

    func useSkill() {
        guard phase == .play, skillCool <= 0 else { return }
        skillCool = 8
        let p = player.simdPosition
        switch job {
        case .priest: hp = min(1, hp + 0.45); ring(p, 2, .green, 0.6)
        case .sword: ring(p, 4, .white, 0.4); foes.filter { distance($0) < 4.5 }.forEach { $0.hp -= power * 3 }
        case .bow: foes.sorted { distance($0) < distance($1) }.prefix(5).forEach { shot($0.node.simdPosition); $0.hp -= power * 3 }
        case .mage:
            if let t = foes.min(by: { distance($0) < distance($1) }) {
                let c = t.node.simdPosition; ring(c, 4, .orange, 0.6)
                foes.filter { simd_distance($0.node.simdPosition, c) < 4.5 }.forEach { $0.hp -= power * 4 }
            }
        }
    }

    @objc private func tick(_ link: CADisplayLink) {
        let dt = Float(min(link.timestamp - last, 0.05)); last = link.timestamp
        guard phase == .play else { return }
        cool -= dt; skillCool -= dt
        let wait = max(0, Int(skillCool.rounded(.up))); if wait != skillWait { skillWait = wait }

        var move = SIMD3<Float>(Float(stick.width), 0, Float(stick.height)) / 60
        if simd_length(move) > 1 { move = simd_normalize(move) }
        var p = player.simdPosition + move * 6 * dt
        p.x = min(6.3, max(-6.3, p.x)); p.z = min(9, max(Float(-room * 20) - 9, p.z))
        player.simdPosition = p
        if simd_length(move) > 0.1 { player.simdEulerAngles.y = atan2(move.x, move.z) }
        camera.simdPosition = p + SIMD3(0, 14, 10)

        if attacking, cool <= 0 {
            cool = job.interval
            if let t = foes.filter({ distance($0) < job.range + ($0.boss ? 1 : 0) }).min(by: { distance($0) < distance($1) }) {
                let d = t.node.simdPosition - p; player.simdEulerAngles.y = atan2(d.x, d.z)
                t.hp -= power
                if job == .bow || job == .mage { shot(t.node.simdPosition) } else { ring(t.node.simdPosition, 0.8, .white, 0.2) }
            } else { ring(p, 0.7, .gray, 0.2) }
        }

        let guardRate = 1 / (1 + Float(armor) * 0.08)
        for f in foes {
            let d = p - f.node.simdPosition, len = simd_length(d)
            f.cool -= dt
            f.node.simdEulerAngles.y = atan2(d.x, d.z)
            if len > (f.boss ? 2.5 : 1.1) { f.node.simdPosition += d / len * (f.boss ? 1.8 : 2.6) * dt }
            if f.boss, f.cool <= 0 {
                f.cool = 3.5
                let target = p
                ring(target, 3, .red, 1.2)
                f.node.runAction(.sequence([.wait(duration: 1.1), .run { [weak self] _ in
                    Task { @MainActor in
                        guard let self, self.phase == .play, f.hp > 0, simd_distance(self.player.simdPosition, target) < 3 else { return }
                        self.hp -= 35 * guardRate / self.job.hp
                    }
                }]))
            } else if !f.boss, len < 1.3, f.cool <= 0 {
                f.cool = 1.4; hp -= 8 * guardRate / job.hp
            }
        }

        for f in foes where f.hp <= 0 { ring(f.node.simdPosition, 1, .yellow, 0.4); f.node.removeFromParentNode() }
        foes.removeAll { $0.hp <= 0 }

        if hp <= 0 { phase = .lose; return }
        if foes.isEmpty { advance() }
    }

    private func advance() {
        if room < 3 && wave == 0 && gates[room].parent != nil { wave = 1; spawn(); return }
        if gates[room].parent != nil {
            gates[room].removeFromParentNode(); loot()
            if room == 3 { phase = .win }
        }
        if room < 3 && player.simdPosition.z <= Float(-room * 20) - 8.5 { room += 1; wave = 0; spawn() }
    }

    private func loot() {
        if Bool.random() { weapon += 1; message = "武器が +\(weapon) になった。奥の扉へ" }
        else { armor += 1; message = "防具が +\(armor) になった。奥の扉へ" }
        UserDefaults.standard.set(weapon, forKey: "weapon"); UserDefaults.standard.set(armor, forKey: "armor")
        hp = min(1, hp + 0.35)
    }
}

struct SceneHolder: UIViewRepresentable {
    let game: Game
    func makeUIView(context: Context) -> SCNView {
        let v = SCNView(); v.scene = game.scene; v.pointOfView = game.camera
        v.antialiasingMode = .multisampling4X; v.isPlaying = true; return v
    }
    func updateUIView(_ v: SCNView, context: Context) {}
}

struct RootView: View {
    @StateObject private var game = Game()
    @State private var knob = CGSize.zero

    var body: some View {
        ZStack {
            ink.ignoresSafeArea()
            if game.phase == .play { play } else { menu }
        }
    }

    private var menu: some View {
        VStack(spacing: 20) {
            Text(game.phase == .win ? "踏破" : game.phase == .lose ? "力尽きた" : "RELIC KEEP")
                .font(.system(size: 44, weight: .light, design: .serif)).tracking(6)
            Text("職業を選んで出発　武器 +\(game.weapon)　防具 +\(game.armor)").foregroundStyle(.secondary)
            ForEach(Job.allCases) { j in
                Button { knob = .zero; game.start(j) } label: {
                    Text(j.rawValue).frame(width: 240, height: 48).overlay(Rectangle().stroke(gold, lineWidth: 1))
                }.foregroundStyle(.white)
            }
        }
    }

    private var play: some View {
        ZStack {
            SceneHolder(game: game).ignoresSafeArea()
            VStack(alignment: .leading) {
                HStack {
                    ZStack(alignment: .leading) {
                        Rectangle().fill(.white.opacity(0.15))
                        Rectangle().fill(gold).frame(width: 220 * CGFloat(max(0, game.hp)))
                    }.frame(width: 220, height: 10)
                    Spacer()
                    Button("退出") { game.phase = .title }.foregroundStyle(.white).padding(8)
                }
                Text(game.message).font(.callout)
                Spacer()
                HStack(alignment: .bottom) {
                    Circle().stroke(.white.opacity(0.4)).frame(width: 130, height: 130)
                        .contentShape(Circle())
                        .overlay(Circle().fill(.white.opacity(0.35)).frame(width: 52).offset(knob))
                        .gesture(DragGesture(minimumDistance: 0).onChanged { v in
                            let x = v.location.x - 65, y = v.location.y - 65
                            let k = min(1, 60 / max(1, hypot(x, y)))
                            knob = CGSize(width: x * k, height: y * k); game.stick = knob
                        }.onEnded { _ in knob = .zero; game.stick = .zero })
                    Spacer()
                    Button { game.useSkill() } label: {
                        pad(game.skillWait > 0 ? "\(game.skillWait)" : game.job.skill, 84)
                    }.foregroundStyle(.white)
                    pad("攻撃", 110)
                        .gesture(DragGesture(minimumDistance: 0)
                            .onChanged { _ in game.attacking = true }
                            .onEnded { _ in game.attacking = false })
                }
            }.padding(24)
        }
    }

    private func pad(_ t: String, _ size: CGFloat) -> some View {
        Text(t).font(.callout.bold()).frame(width: size, height: size)
            .background(ink.opacity(0.7), in: Circle()).overlay(Circle().stroke(gold, lineWidth: 2))
    }
}
