import SwiftUI
import MultipeerConnectivity

struct Packet: Codable {
    var t: String
    var s = ""
    var e = ""
    var m = ""
    var a: Float = 0
    var b: Float = 0
    var c: Float = 0
    var d: Float = 0
    var i = 0
    var v = 1
    var n = 0
    enum CodingKeys: String, CodingKey { case t, s, e, m, a, b, c, d, i, v, n }
}

extension Packet {
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        t = try c.decode(String.self, forKey: .t)
        s = c.get(.s, ""); e = c.get(.e, ""); m = c.get(.m, "")
        a = c.get(.a, Float(0)); b = c.get(.b, Float(0)); self.c = c.get(.c, Float(0)); d = c.get(.d, Float(0))
        i = c.get(.i, 0); v = c.get(.v, 0); n = c.get(.n, 0)
    }
}

struct ChatMessage: Identifiable, Codable {
    var id = UUID()
    var from: String
    var text: String
    var date = Date()
    var mine: Bool
    var kind = 0          // 0 文字 / 1 スタンプ / 2 システム
    var reactions: [String: Int] = [:]
    enum CodingKeys: String, CodingKey { case id, from, text, date, mine, kind, reactions }
}

extension ChatMessage {
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = c.get(.id, UUID())
        from = c.get(.from, "")
        text = c.get(.text, "")
        date = c.get(.date, Date())
        mine = c.get(.mine, false)
        kind = c.get(.kind, 0)
        reactions = c.get(.reactions, [String: Int]())
    }
}

/// 同じWi-Fi上の端末同士で接続（MultipeerConnectivity）。チャットと対戦の通信を担当。
final class Net: NSObject, ObservableObject, MCSessionDelegate, MCNearbyServiceAdvertiserDelegate, MCNearbyServiceBrowserDelegate {
    @Published var myName: String
    @Published var found: [MCPeerID] = []
    @Published var connected: [MCPeerID] = []
    @Published var messages: [ChatMessage] = []
    @Published var status = "未接続"
    @Published var hosting = false
    @Published var browsing = false
    @Published var typingFrom: String?
    @Published var unread = 0
    @Published var pending: MCPeerID?
    var busy = false
    var chatOpen = false
    var onPacket: ((Packet) -> Void)?
    var peerID: MCPeerID
    var session: MCSession
    var advertiser: MCNearbyServiceAdvertiser?
    var browser: MCNearbyServiceBrowser?
    var pendingHandler: ((Bool, MCSession?) -> Void)?
    var known = Set<MCPeerID>()
    let service = "relickeep"
    var typingToken = 0
    var lastTypingSent = Date.distantPast
    var seq = 0

    static func truncName(_ s: String) -> String {
        var t = String(s.trimmingCharacters(in: .whitespacesAndNewlines).prefix(20))
        while t.utf8.count > 60 && !t.isEmpty { t.removeLast() }   // MCPeerIDは63バイトまで
        return t
    }
    static func makeSession(_ p: MCPeerID) -> MCSession {
        MCSession(peer: p, securityIdentity: nil, encryptionPreference: .required)
    }

    override init() {
        var saved = Net.truncName(UserDefaults.standard.string(forKey: "relic.name") ?? "")
        if saved.isEmpty {
            saved = "冒険者\(Int.random(in: 100...999))"
            UserDefaults.standard.set(saved, forKey: "relic.name")
        }
        myName = saved
        peerID = MCPeerID(displayName: saved)
        session = Net.makeSession(peerID)
        super.init()
        session.delegate = self
        if let d = UserDefaults.standard.data(forKey: "relic.chat"), let m = try? JSONDecoder().decode([ChatMessage].self, from: d) {
            messages = m
        }
    }

    func rename(_ n: String) {
        let t = Net.truncName(n)
        guard !t.isEmpty, t != myName else { return }
        let wasHost = hosting, wasSearch = browsing
        stop()
        myName = t
        UserDefaults.standard.set(t, forKey: "relic.name")
        peerID = MCPeerID(displayName: t)
        session = Net.makeSession(peerID)
        session.delegate = self
        if wasHost { host() } else if wasSearch { search() }
    }

    func host() {
        stopSearch()
        stopHost()
        let a = MCNearbyServiceAdvertiser(peer: peerID, discoveryInfo: nil, serviceType: service)
        a.delegate = self
        a.startAdvertisingPeer()
        advertiser = a
        hosting = true
        status = "部屋を公開中…（相手が探すと接続できます）"
    }

    func search() {
        stopHost()
        stopSearch()
        found = []
        let b = MCNearbyServiceBrowser(peer: peerID, serviceType: service)
        b.delegate = self
        b.startBrowsingForPeers()
        browser = b
        browsing = true
        status = "近くの部屋を探しています…"
    }

    func stopHost() { advertiser?.stopAdvertisingPeer(); advertiser = nil; hosting = false }
    func stopSearch() { browser?.stopBrowsingForPeers(); browser = nil; browsing = false }

    /// 完全切断。古いセッションは破棄し、以降そのコールバックは無視される
    func stop() {
        stopHost(); stopSearch()
        let old = session
        session = Net.makeSession(peerID)
        session.delegate = self
        old.disconnect()
        found = []; connected = []; known = []
        pending = nil; pendingHandler?(false, nil); pendingHandler = nil
        status = "未接続"
    }

    func invite(_ p: MCPeerID) {
        browser?.invitePeer(p, to: session, withContext: nil, timeout: 20)
        status = "\(p.displayName) に接続中…"
    }

    func respond(_ ok: Bool) {
        pendingHandler?(ok, ok ? session : nil)
        pendingHandler = nil
        pending = nil
    }

    @discardableResult
    func send(_ p: Packet, reliable: Bool = true) -> Bool {
        guard !session.connectedPeers.isEmpty else { return false }
        var q = p
        q.v = 1
        seq += 1
        q.n = seq
        guard let d = try? JSONEncoder().encode(q) else { return false }
        do {
            try session.send(d, toPeers: session.connectedPeers, with: reliable ? .reliable : .unreliable)
            return true
        } catch {
            return false
        }
    }

    // MARK: チャット

    func sys(_ t: String) { add(ChatMessage(from: "", text: t, mine: false, kind: 2)) }
    func add(_ m: ChatMessage) {
        messages.append(m)
        if messages.count > 200 { messages.removeFirst(messages.count - 200) }
        if let d = try? JSONEncoder().encode(messages) { UserDefaults.standard.set(d, forKey: "relic.chat") }
    }
    func say(_ text: String, stamp: Bool = false) {
        let t = String(text.trimmingCharacters(in: .whitespacesAndNewlines).prefix(300))
        guard !t.isEmpty else { return }
        guard !session.connectedPeers.isEmpty else {
            sys("接続している相手がいないため送信できません")
            return
        }
        let m = ChatMessage(from: myName, text: t, mine: true, kind: stamp ? 1 : 0)
        if send(Packet(t: "chat", s: t, e: "", m: m.id.uuidString, i: stamp ? 1 : 0)) {
            add(m)
        } else {
            sys("送信に失敗しました")
        }
    }
    func react(_ id: UUID, _ emoji: String) {
        guard let i = messages.firstIndex(where: { $0.id == id }), emoji.count <= 4 else { return }
        messages[i].reactions[emoji, default: 0] += 1
        send(Packet(t: "react", s: emoji, m: id.uuidString))
    }
    func typing() {
        if Date().timeIntervalSince(lastTypingSent) < 2 { return }
        lastTypingSent = Date()
        send(Packet(t: "typing"), reliable: false)
    }
    func clearChat() {
        messages = []
        UserDefaults.standard.removeObject(forKey: "relic.chat")
    }

    // MARK: MCSessionDelegate

    func session(_ session: MCSession, peer peerID: MCPeerID, didChange state: MCSessionState) {
        DispatchQueue.main.async {
            guard session === self.session else { return }     // 破棄済みセッションは無視
            self.connected = session.connectedPeers
            switch state {
            case .connected:
                self.known.insert(peerID)
                self.status = "接続中：" + self.connected.map { $0.displayName }.joined(separator: "、")
                self.sys("\(peerID.displayName) が参加しました")
            case .connecting:
                self.status = "\(peerID.displayName) と接続しています…"
            case .notConnected:
                if self.known.remove(peerID) != nil {          // 実際に接続していた相手の退出のみ通知
                    self.sys("\(peerID.displayName) が退出しました")
                    self.onPacket?(Packet(t: "lost"))
                }
                if self.connected.isEmpty { self.status = self.hosting ? "部屋を公開中…" : "未接続" }
            @unknown default: break
            }
        }
    }

    func session(_ session: MCSession, didReceive data: Data, fromPeer peerID: MCPeerID) {
        guard let p = try? JSONDecoder().decode(Packet.self, from: data), p.v == 1 else { return }
        let sender = peerID.displayName      // 名前はパケット内ではなく接続元の値を使う（なりすまし防止）
        DispatchQueue.main.async {
            guard session === self.session else { return }
            switch p.t {
            case "chat":
                let text = String(p.s.prefix(300))
                guard !text.isEmpty else { return }
                var m = ChatMessage(from: sender, text: text, mine: false, kind: p.i == 1 ? 1 : 0)   // システム種別は受け付けない
                if let u = UUID(uuidString: p.m), !self.messages.contains(where: { $0.id == u }) { m.id = u }
                self.add(m)
                if !self.chatOpen { self.unread += 1 }
                self.typingFrom = nil
            case "react":
                if p.s.count <= 4, let u = UUID(uuidString: p.m), let i = self.messages.firstIndex(where: { $0.id == u }), self.messages[i].reactions.count < 12 {
                    self.messages[i].reactions[p.s, default: 0] += 1
                }
            case "typing":
                self.typingFrom = sender
                self.typingToken += 1
                let tk = self.typingToken
                DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                    if tk == self.typingToken { self.typingFrom = nil }
                }
            default:
                self.onPacket?(p)
            }
        }
    }

    func session(_ session: MCSession, didReceive stream: InputStream, withName streamName: String, fromPeer peerID: MCPeerID) {}
    func session(_ session: MCSession, didStartReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, with progress: Foundation.Progress) {}
    func session(_ session: MCSession, didFinishReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, at localURL: URL?, withError error: Error?) {}

    // MARK: Advertiser / Browser

    func advertiser(_ advertiser: MCNearbyServiceAdvertiser, didReceiveInvitationFromPeer peerID: MCPeerID, withContext context: Data?, invitationHandler: @escaping (Bool, MCSession?) -> Void) {
        DispatchQueue.main.async {
            // 対戦中・満員・別の確認待ち中は自動で断る。それ以外は本人の承認を待つ
            if self.busy || self.connected.count >= 3 || self.pending != nil {
                invitationHandler(false, nil)
                return
            }
            self.pending = peerID
            self.pendingHandler = invitationHandler
        }
    }
    func advertiser(_ advertiser: MCNearbyServiceAdvertiser, didNotStartAdvertisingPeer error: Error) {
        DispatchQueue.main.async { self.status = "公開に失敗：設定のローカルネットワークを許可してください" }
    }
    func browser(_ browser: MCNearbyServiceBrowser, foundPeer peerID: MCPeerID, withDiscoveryInfo info: [String: String]?) {
        DispatchQueue.main.async {
            if peerID != self.peerID && !self.found.contains(peerID) { self.found.append(peerID) }
        }
    }
    func browser(_ browser: MCNearbyServiceBrowser, lostPeer peerID: MCPeerID) {
        DispatchQueue.main.async { self.found.removeAll { $0 == peerID } }
    }
    func browser(_ browser: MCNearbyServiceBrowser, didNotStartBrowsingForPeers error: Error) {
        DispatchQueue.main.async { self.status = "検索に失敗：設定のローカルネットワークを許可してください" }
    }
}
