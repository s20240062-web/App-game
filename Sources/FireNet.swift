import SwiftUI
import SceneKit

/// Firebase Realtime Database を REST だけで使う協力プレイ
@MainActor final class FireNet: ObservableObject {
    static let shared = FireNet()
    private let base = "https://app-game-9e136-default-rtdb.asia-southeast1.firebasedatabase.app/"
    static let maxPlayers = 4

    struct Entry: Identifiable { let id: String; let name: String; let host: String; let area: Int; let depth: Int; let count: Int }
    struct Member: Identifiable { let id: String; let name: String; let hp: Int; let mhp: Int }

    @Published var rooms: [Entry] = []
    @Published var roomID: String?
    @Published var members: [Member] = []
    @Published var chat: [String] = []
    @Published var error = ""
    @Published var busy = false
    var isHost = false
    var area = 0, depth = 0
    var seed = 0                // 全員共通（ダンジョン生成への適用は今後）
    var atk = 0
    private var fxSeq = 0
    private var fxList: [[Int]] = []
    private var seenFx: [String: Int] = [:]
    func broadcastHeal(_ v: Float, at p: SIMD3<Float>) {
        guard roomID != nil, fxList.count < 20 else { return }
        fxList.append([0, Int(v), Int(p.x * 10), Int(p.z * 10)])
    }
    private var evSeq = 0
    private var evList: [[Int]] = []
    private var seenEv: [String: Int] = [:]
    func queueDamage(_ nid: Int, _ d: Float) { if evList.count < 60 { evList.append([nid, Int(d)]) } }
    func envSeed(_ n: Int, _ t: String) -> UInt64? {
        guard roomID != nil else { return nil }
        var h = UInt64(truncatingIfNeeded: seed) &* 1_000_003 &+ UInt64(n)
        for u in t.utf8 { h = h &* 131 &+ UInt64(u) }
        return h
    }
    private static func rows(_ x: Any?) -> [[Any]] {
        if let a = x as? [Any] { return a.compactMap { $0 as? [Any] } }
        if let d = x as? [String: Any] { return d.keys.sorted { (Int($0) ?? 0) < (Int($1) ?? 0) }.compactMap { d[$0] as? [Any] } }
        return []
    }
    private let me = String(UUID().uuidString.prefix(8))
    private var message = "", messageID = 0
    private var offset = 0.0    // サーバー時刻との差(ms)
    private var loop: Task<Void, Never>?
    private var nodes: [String: SCNNode] = [:]
    private var seenAtk: [String: Int] = [:], seenMsg: [String: Int] = [:]
    private weak var game: Game?

    var hpScale: Float { roomID == nil ? 1 : 1 + 0.6 * Float(max(0, members.count - 1)) }
    var dmgScale: Float { roomID == nil ? 1 : 1 + 0.1 * Float(max(0, members.count - 1)) }
    var name: String { clean(UserDefaults.standard.string(forKey: "fire_name") ?? "", 10, "冒険者") }

    private func clean(_ s: String, _ n: Int, _ fallback: String = "") -> String {
        let t = String(s.replacingOccurrences(of: "\n", with: " ").trimmingCharacters(in: .whitespaces).prefix(n))
        return t.isEmpty ? fallback : t
    }
    private var now: Double { Date().timeIntervalSince1970 * 1000 + offset }
    private var stamp: [String: String] { [".sv": "timestamp"] }
    private func num(_ v: Any?) -> Double { (v as? NSNumber)?.doubleValue ?? 0 }
    private func int(_ v: Any?) -> Int { (v as? NSNumber)?.intValue ?? 0 }

    @discardableResult
    private func req(_ method: String, _ path: String, _ body: Any? = nil) async throws -> Any {
        var r = URLRequest(url: URL(string: base + path + ".json")!)
        r.httpMethod = method
        r.timeoutInterval = 6
        r.cachePolicy = .reloadIgnoringLocalCacheData
        if let b = body { r.httpBody = try JSONSerialization.data(withJSONObject: b) }
        let (data, res) = try await URLSession.shared.data(for: r)
        guard let h = res as? HTTPURLResponse, h.statusCode == 200 else { throw URLError(.badServerResponse) }
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "EEE, dd MMM yyyy HH:mm:ss zzz"
        if let s = h.value(forHTTPHeaderField: "Date"), let d = f.date(from: s) { offset = (d.timeIntervalSince1970 - Date().timeIntervalSince1970) * 1000 }
        return try JSONSerialization.jsonObject(with: data, options: .fragmentsAllowed)
    }

    private func alive(_ room: [String: Any]) -> Bool {
        guard let m = room["meta"] as? [String: Any] else { return false }
        return now - num(m["updatedAt"]) < 30_000
    }
    private func players(_ room: [String: Any]) -> [String: [String: Any]] {
        ((room["players"] as? [String: [String: Any]]) ?? [:]).filter { now - num($0.value["seen"]) < 15_000 }
    }

    func refresh() async {
        do {
            let all = try await req("GET", "rooms") as? [String: [String: Any]] ?? [:]
            var list: [Entry] = []
            for (id, room) in all {
                if !alive(room) { if id != roomID { try await req("DELETE", "rooms/\(id)") }; continue }
                let m = room["meta"] as? [String: Any] ?? [:]
                guard m["pub"] as? Bool == true else { continue }
                list.append(Entry(id: id, name: clean(m["name"] as? String ?? "", 16, "部屋"), host: clean(m["host"] as? String ?? "", 10),
                                  area: min(max(int(m["area"]), 0), Area.all.count - 1), depth: int(m["depth"]), count: players(room).count))
            }
            rooms = list.sorted { $0.name < $1.name }
            error = ""
        } catch { self.error = "サーバーに接続できません" }
    }

    private var myData: [String: Any] {
        var d: [String: Any] = ["n": name, "seen": stamp, "a": atk, "m": message, "mi": messageID]
        if let g = game {
            let p = g.player.simdPosition
            d["x"] = (Double(p.x) * 10).rounded() / 10
            d["z"] = (Double(p.z) * 10).rounded() / 10
            d["yaw"] = (Double(g.player.eulerAngles.y) * 10).rounded() / 10
            d["hp"] = Int(max(0, g.hp)); d["mhp"] = Int(g.maxHP)
            d["ev"] = ["s": evSeq, "l": evList]; d["fx"] = ["s": fxSeq, "l": fxList]; d["j"] = g.job.rawValue; d["play"] = g.phase == .play; d["r"] = g.roomNo
        }
        return d
    }

    func create(_ game: Game, title: String, pub: Bool, area: Int, depth: Int) async {
        let chars = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
        let id = String((0..<6).map { _ in chars.randomElement()! })
        busy = true; defer { busy = false }
        self.game = game
        do {
            let meta: [String: Any] = ["name": clean(title, 16, "\(name)の部屋"), "host": name, "pub": pub, "area": area, "depth": depth,
                                       "seed": Int.random(in: 1..<1_000_000), "updatedAt": stamp]
            try await req("PUT", "rooms/\(id)", ["meta": meta, "players": [me: myData]] as [String: Any])
            start(id, host: true, meta: meta)
        } catch { self.error = "部屋を作れませんでした" }
    }

    func join(_ game: Game, _ code: String) async {
        let id = code.uppercased().filter { $0.isASCII && ($0.isLetter || $0.isNumber) }
        guard id.count == 6 else { error = "コードは6文字です"; return }
        busy = true; defer { busy = false }
        self.game = game
        do {
            guard let room = try await req("GET", "rooms/\(id)") as? [String: Any], alive(room),
                  let meta = room["meta"] as? [String: Any] else { error = "部屋が見つかりません"; return }
            guard players(room).count < Self.maxPlayers else { error = "満員です"; return }
            try await req("PUT", "rooms/\(id)/players/\(me)", myData)
            start(id, host: false, meta: meta)
        } catch { self.error = "入室できませんでした" }
    }

    private func start(_ id: String, host: Bool, meta: [String: Any]) {
        roomID = id; isHost = host; error = ""; chat = []; seenAtk = [:]; seenMsg = [:]
        area = min(max(int(meta["area"]), 0), Area.all.count - 1); depth = int(meta["depth"]); seed = int(meta["seed"])
        loop?.cancel()
        loop = Task { await run(id) }
    }

    private func run(_ id: String) async {
        var fails = 0, tick = 0, sentRoom = -1, hostRoom = -1
        while !Task.isCancelled, roomID == id {
            do {
                let raw = try await req("GET", "rooms/\(id)")
                if Task.isCancelled || roomID != id { return }
                guard let room = raw as? [String: Any], alive(room), let meta = room["meta"] as? [String: Any] else {
                    end("部屋がなくなりました"); return
                }
                let all = players(room)
                update(all)
                if let g = game {
                    if isHost {
                        let key = g.phase == .play ? g.roomNo : -1
                        if key != sentRoom || tick % 5 == 0 {
                            try await req("PATCH", "rooms/\(id)/meta", ["updatedAt": stamp, "n": key, "t": g.room.rawValue] as [String: Any])
                            sentRoom = key
                        }
                        if g.phase == .play {
                            try await req("PUT", "rooms/\(id)/foes", ["r": g.roomNo, "l": g.hostFoeRows()] as [String: Any])
                        }
                        for (pid, d) in all where pid != me {
                            guard let ev = d["ev"] as? [String: Any] else { continue }
                            let s = int(ev["s"])
                            if s > seenEv[pid] ?? -1 {
                                seenEv[pid] = s
                                for row in Self.rows(ev["l"]) where row.count >= 2 {
                                    let nid = int(row[0]), dmg = Float(int(row[1]))
                                    if let f = g.foes.first(where: { $0.nid == nid && $0.hp > 0 }) {
                                        g.popup("\(Int(dmg))", f.pos, UIColor.cyan, 1)
                                        g.dealt(f, dmg)
                                    }
                                }
                            }
                        }
                        if tick % 10 == 0 {
                            for (pid, d) in (room["players"] as? [String: [String: Any]]) ?? [:] where now - num(d["seen"]) > 20_000 {
                                try await req("DELETE", "rooms/\(id)/players/\(pid)")
                            }
                        }
                    } else if g.phase == .play, meta["n"] != nil {
                        // ホストの部屋に常に合わせる（ずれていたら毎回引き戻す）
                        let n = int(meta["n"])
                        if n >= 0, n != g.roomNo, let t = RoomType(rawValue: meta["t"] as? String ?? "") {
                            g.roomNo = n; g.enterRoom(t)
                        }
                        hostRoom = n
                        if let fo = room["foes"] as? [String: Any], int(fo["r"]) == g.roomNo {
                            g.applyHostFoes(Self.rows(fo["l"]))
                        }
                    }
                }
                if roomID != id { return }
                let sentEv = evList.count
                let sentFx = fxList.count
                try await req("PUT", "rooms/\(id)/players/\(me)", myData)
                fails = 0
                if sentFx > 0 { fxList.removeFirst(min(sentFx, fxList.count)); fxSeq += 1 }
                if sentEv > 0 { evList.removeFirst(min(sentEv, evList.count)); evSeq += 1 }
            } catch {
                fails += 1
                if fails >= 6 { end("通信が切れました"); return }
            }
            tick += 1
            try? await Task.sleep(nanoseconds: 400_000_000)
        }
    }

    private func update(_ all: [String: [String: Any]]) {
        members = all.sorted { $0.key < $1.key }.map { Member(id: $0.key, name: clean($0.value["n"] as? String ?? "", 10, "?"), hp: int($0.value["hp"]), mhp: int($0.value["mhp"])) }
        var shown: Set<String> = []
        for (pid, d) in all {
            let who = clean(d["n"] as? String ?? "", 10, "?")
            let mi = int(d["mi"])
            if let old = seenMsg[pid], mi > old { say("\(who)：\(clean(d["m"] as? String ?? "", 40))") }
            seenMsg[pid] = mi
            let a = int(d["a"])
            if pid != me, let g = game, let fxd = d["fx"] as? [String: Any], int(fxd["s"]) > seenFx[pid] ?? -1 {
                seenFx[pid] = int(fxd["s"])
                for r in Self.rows(fxd["l"]) where r.count >= 4 && int(r[0]) == 0 {   // 回復の泉：周囲の仲間も回復
                    let dx = Float(int(r[2])) / 10 - g.player.simdPosition.x, dz = Float(int(r[3])) / 10 - g.player.simdPosition.z
                    if sqrt(dx * dx + dz * dz) < 6 { g.hp = min(g.maxHP, g.hp + Float(int(r[1]))); g.popup("+\(int(r[1]))", g.player.simdPosition, UIColor.green, 1.2) }
                }
            }
            let attacked = a > (seenAtk[pid] ?? a)
            seenAtk[pid] = a
            guard pid != me, let g = game, g.phase == .play, d["play"] as? Bool == true, int(d["r"]) == g.roomNo else { continue }
            shown.insert(pid)
            let target = SCNVector3(Float(num(d["x"])), 0, Float(num(d["z"])))
            let n = nodes[pid] ?? avatar(who, Job(rawValue: int(d["j"])) ?? .sword)
            if n.parent == nil { n.position = target; g.scene.rootNode.addChildNode(n) }
            nodes[pid] = n
            n.runAction(.move(to: target, duration: 0.42), forKey: "move")
            n.eulerAngles.y = Float(num(d["yaw"]))
            if attacked { slash(n) }
        }
        for (pid, n) in nodes where !shown.contains(pid) { n.removeFromParentNode(); nodes[pid] = nil }
    }

    private func avatar(_ who: String, _ job: Job) -> SCNNode {
        let n = hero(job)
        let t = SCNText(string: who, extrusionDepth: 0)
        t.font = UIFont.boldSystemFont(ofSize: 10)
        t.firstMaterial?.diffuse.contents = UIColor.cyan
        t.firstMaterial?.lightingModel = .constant
        let label = SCNNode(geometry: t)
        label.scale = SCNVector3(0.05, 0.05, 0.05)
        let (lo, hi) = t.boundingBox
        label.pivot = SCNMatrix4MakeTranslation((lo.x + hi.x) / 2, 0, 0)
        label.position = SCNVector3(0, 2.6, 0)
        label.constraints = [SCNBillboardConstraint()]
        n.addChildNode(label)
        return n
    }

    private func slash(_ n: SCNNode) {
        let ring = SCNTorus(ringRadius: 1.2, pipeRadius: 0.08)
        ring.firstMaterial?.diffuse.contents = UIColor.cyan
        ring.firstMaterial?.lightingModel = .constant
        let e = SCNNode(geometry: ring)
        e.position = SCNVector3(0, 0.9, 0)
        n.addChildNode(e)
        e.runAction(.sequence([.group([.scale(to: 1.6, duration: 0.22), .fadeOut(duration: 0.22)]), .removeFromParentNode()]))
    }

    private func say(_ line: String) {
        chat.append(line)
        if chat.count > 5 { chat.removeFirst() }
    }
    func send(_ text: String) {
        let t = clean(text, 40)
        guard !t.isEmpty, roomID != nil else { return }
        message = t; messageID = Int(Date().timeIntervalSince1970)
        say("\(name)：\(t)")
        seenMsg[me] = messageID
    }

    private func end(_ reason: String) {
        loop?.cancel(); loop = nil
        roomID = nil; members = []
        nodes.values.forEach { $0.removeFromParentNode() }
        nodes = [:]
        error = reason
    }

    func leave() {
        guard let id = roomID else { return }
        let path = isHost ? "rooms/\(id)" : "rooms/\(id)/players/\(me)"
        end("")
        Task { _ = try? await req("DELETE", path) }
    }
}

struct FireButton: View {
    let game: Game
    @State private var open = false
    var body: some View {
        Button("ネット協力") { open = true }.font(.caption.bold()).foregroundStyle(gold)
            .fullScreenCover(isPresented: $open) { FireLobby(game: game) }
    }
}

struct FireLobby: View {
    let game: Game
    @ObservedObject private var net = FireNet.shared
    @Environment(\.dismiss) private var dismiss
    @AppStorage("fire_name") private var name = ""
    @State private var title = ""
    @State private var code = ""
    @State private var secret = false
    @State private var area = 0
    @State private var depth = 0

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Text("ネット協力プレイ").font(.headline).foregroundStyle(gold)
                Spacer()
                Button("閉じる") { dismiss() }
            }
            if !net.error.isEmpty { Text(net.error).font(.caption.bold()).foregroundStyle(.red) }
            if let id = net.roomID { inRoom(id) } else { lobby }
        }
        .padding(16).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color(white: 0.08).ignoresSafeArea()).foregroundStyle(.white)
        .textFieldStyle(.roundedBorder).environment(\.colorScheme, .dark)
        .task {
            while !Task.isCancelled {
                if net.roomID == nil { await net.refresh() }
                try? await Task.sleep(nanoseconds: 8_000_000_000)
            }
        }
    }

    private var lobby: some View {
        HStack(alignment: .top, spacing: 16) {
            ScrollView {
                VStack(alignment: .leading, spacing: 6) {
                    TextField("名前（10文字まで）", text: $name)
                    TextField("部屋名（16文字まで）", text: $title)
                    Picker("エリア", selection: $area) { ForEach(0...min(game.pro.cleared, Area.all.count - 1), id: \.self) { i in Text(Area.all[i].name).tag(i) } }
                    Stepper("\(depth + 1)周目", value: $depth, in: 0...max(0, game.pro.depth))
                    Toggle("プライベート（コード入室）", isOn: $secret)
                    Button("部屋を作る") { Task { await net.create(game, title: title, pub: !secret, area: area, depth: depth) } }.buttonStyle(.borderedProminent)
                    HStack {
                        TextField("ルームコード", text: $code).autocorrectionDisabled()
                        Button("入室") { Task { await net.join(game, code) } }.buttonStyle(.bordered)
                    }
                }
            }.frame(width: 260)
            VStack {
                HStack { Text("募集中の部屋").bold(); Spacer(); Button("更新") { Task { await net.refresh() } } }
                ScrollView {
                    if net.rooms.isEmpty { Text("募集なし").foregroundStyle(.secondary).padding() }
                    ForEach(net.rooms) { r in
                        Button { Task { await net.join(game, r.id) } } label: {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(r.name).bold()
                                    Text("\(Area.all[r.area].name)　\(r.depth + 1)周目　ホスト \(r.host)").font(.caption2)
                                }
                                Spacer()
                                Text("\(r.count)/\(FireNet.maxPlayers)").bold()
                            }.padding(8).background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
                        }.disabled(r.count >= FireNet.maxPlayers)
                    }
                }
            }
        }.disabled(net.busy)
    }

    private func inRoom(_ id: String) -> some View {
        VStack(spacing: 10) {
            Text(verbatim: "ルームコード \(id)").font(.title2.bold().monospaced())
            ForEach(net.members) { m in Text(m.name) }
            Button("この部屋の仲間と出撃") {
                game.start(job: Job(rawValue: game.pro.job) ?? .sword, area: net.area, depth: net.depth)
                dismiss()
            }.buttonStyle(.borderedProminent)
            Text("ホストが部屋を進むと全員が付いていきます。敵は各端末で別々に出ます").font(.caption).foregroundStyle(.secondary)
            Button("退出", role: .destructive) { net.leave() }
        }
    }
}

/// プレイ中の仲間一覧とチャット
struct FireHUD: View {
    @ObservedObject private var net = FireNet.shared
    @State private var typing = false
    @State private var text = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            if net.roomID != nil {
                ForEach(net.members) { m in Text(verbatim: "\(m.name) \(m.hp)/\(m.mhp)").foregroundStyle(.cyan) }
                ForEach(net.chat.indices, id: \.self) { i in Text(verbatim: net.chat[i]) }
                HStack {
                    Button("チャット") { typing = true }
                    Button("退出") { net.leave() }
                }.buttonStyle(.bordered)
            } else if !net.error.isEmpty {
                Button(net.error + "（閉じる）") { net.error = "" }.foregroundStyle(.red)
            }
        }
        .font(.caption2.bold()).foregroundStyle(.white).shadow(color: .black, radius: 1)
        .padding(.leading, 12).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .alert("チャット", isPresented: $typing) {
            TextField("40文字まで", text: $text)
            Button("送信") { net.send(text); text = "" }
            Button("やめる", role: .cancel) {}
        }
    }
}
