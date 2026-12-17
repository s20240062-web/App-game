import SwiftUI
import SceneKit
import MultipeerConnectivity

// MARK: - テーマ

struct PanelStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(10)
            .background(LinearGradient(colors: [Color(white: 0.14), Color(white: 0.06)], startPoint: .top, endPoint: .bottom).opacity(0.93),
                        in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(gold.opacity(0.65), lineWidth: 1))
            .overlay(RoundedRectangle(cornerRadius: 9).stroke(gold.opacity(0.18), lineWidth: 1).padding(3))
    }
}

struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.93 : 1)
            .brightness(configuration.isPressed ? 0.15 : 0)
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
    }
}

extension View {
    func panel() -> some View { modifier(PanelStyle()) }
    func card(_ c: Color = Color.white.opacity(0.07)) -> some View {
        self.padding(8).background(c, in: RoundedRectangle(cornerRadius: 9))
    }
}

func head(_ t: String) -> some View {
    HStack(spacing: 6) {
        Text("✦").foregroundStyle(gold)
        Text(t).font(.system(size: 15, weight: .semibold, design: .serif)).foregroundStyle(gold)
        Rectangle().fill(gold.opacity(0.3)).frame(height: 1)
    }
}

func chip(_ t: String, _ c: Color = Color.white.opacity(0.15)) -> some View {
    Text(t).font(.caption2.bold()).padding(.horizontal, 6).padding(.vertical, 2).background(c, in: Capsule())
}

struct SceneHolder: UIViewRepresentable {
    let game: Game
    func makeUIView(context: Context) -> SCNView {
        let v = SCNView()
        v.scene = game.scene
        v.pointOfView = game.camera
        v.antialiasingMode = .multisampling4X
        v.isPlaying = true
        v.preferredFramesPerSecond = 60
        v.backgroundColor = UIColor.black
        return v
    }
    func updateUIView(_ v: SCNView, context: Context) {}
}

// MARK: - ルート

struct RootView: View {
    @StateObject var game = Game()
    @StateObject var net = Net()
    @Environment(\.scenePhase) var scenePhase

    var body: some View {
        ZStack {
            ink.ignoresSafeArea()
            if game.phase == .hub { HubView(game: game, net: net) } else { PlayView(game: game, net: net) }
        }
        .onAppear { game.attach(net) }
        .onChange(of: scenePhase) { _, s in if s != .active { game.pro.save() } }
        .alert("接続の招待", isPresented: Binding(get: { net.pending != nil }, set: { _ in })) {
            Button("承認") { net.respond(true) }
            Button("拒否", role: .cancel) { net.respond(false) }
        } message: {
            Text("\(net.pending?.displayName ?? "") が接続を求めています。許可しますか？")
        }
    }
}

struct Pad: View {
    let title: String
    let size: CGFloat
    var frac: Float = 0
    var tint: Color = gold
    var body: some View {
        ZStack {
            Circle().fill(ink.opacity(0.75))
            Circle().stroke(tint, lineWidth: 2)
            if frac > 0 {
                Circle().trim(from: 0, to: CGFloat(frac))
                    .stroke(Color.white.opacity(0.55), lineWidth: 6)
                    .rotationEffect(.degrees(-90)).padding(3)
            }
            Text(title).font(.caption.bold())
                .foregroundStyle(frac > 0 ? Color.gray : Color.white)
                .multilineTextAlignment(.center).minimumScaleFactor(0.6).padding(4)
        }.frame(width: size, height: size)
    }
}

// MARK: - プレイ画面

struct PlayView: View {
    @ObservedObject var game: Game
    @ObservedObject var net: Net
    @State var knob = CGSize.zero
    @State var quit = false
    @State var chatOpen = false

    var body: some View {
        ZStack {
            SceneHolder(game: game).ignoresSafeArea()
            hud
            Rectangle().fill(game.flashColor ?? Color.clear).ignoresSafeArea().allowsHitTesting(false)
                .animation(.easeOut(duration: 0.2), value: game.flashColor != nil)
            if let b = game.banner { bannerView(b) }
            if !game.choices.isEmpty { chooseOverlay }
            if game.altarOpen { altarOverlay }
            if game.shopOpen { shopOverlay }
            if game.phase == .win || game.phase == .lose { resultOverlay }
        }
        .confirmationDialog(game.pvp ? "対戦を中断しますか？（不戦敗になります）" : "探索を中断して拠点へ戻りますか？（入手済みの素材は保持されます）", isPresented: $quit, titleVisibility: .visible) {
            Button("拠点へ戻る", role: .destructive) {
                if game.pvp { net.send(Packet(t: "dead")); game.pro.pvpLosses += 1 }
                game.toHub()
            }
            Button("続ける", role: .cancel) {}
        }
        .onChange(of: quit) { _, v in if !game.pvp { game.holdUI = v } }
        .sheet(isPresented: $chatOpen) {
            ChatView(net: net).padding().presentationDetents([.medium, .large])
        }
    }

    func bannerView(_ b: String) -> some View {
        VStack(spacing: 4) {
            Text(b).font(.system(size: 34, weight: .heavy, design: .serif)).foregroundStyle(gold).shadow(color: .black, radius: 4)
            Text(game.bannerSub).font(.callout.bold()).foregroundStyle(.white).shadow(color: .black, radius: 3)
        }
        .padding(.horizontal, 30).padding(.vertical, 12)
        .background(Color.black.opacity(0.55), in: RoundedRectangle(cornerRadius: 10))
        .transition(.scale.combined(with: .opacity))
        .id(b)
        .allowsHitTesting(false)
        .animation(.spring(response: 0.35, dampingFraction: 0.7), value: game.banner)
    }

    var hud: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .top) {
                topLeft
                Spacer()
                topRight
            }
            if !game.puzzleHint.isEmpty {
                Text(game.puzzleHint).font(.callout.bold()).padding(8)
                    .background(Color.black.opacity(0.6), in: Capsule())
                    .overlay(Capsule().stroke(gold, lineWidth: 1))
                    .frame(maxWidth: .infinity)
            }
            if game.bossFrac > 0 { bossBar }
            if game.pvp { oppBar }
            Text(game.message).font(.callout.bold()).shadow(radius: 3).frame(maxWidth: .infinity)
            Spacer()
            controls
        }.padding(.horizontal, 24).padding(.vertical, 12)
    }

    var topLeft: some View {
        VStack(alignment: .leading, spacing: 3) {
            ZStack(alignment: .leading) {
                Rectangle().fill(Color.white.opacity(0.15))
                Rectangle().fill(gold).frame(width: 220 * CGFloat(max(0, min(1, game.hp / max(1, game.maxHP)))))
                if game.shield > 0 {
                    Rectangle().fill(Color.cyan.opacity(0.7)).frame(width: 220 * CGFloat(max(0, min(1, game.shield / max(1, game.maxHP))))).frame(height: 4).offset(y: -5)
                }
                Text("HP \(Int(game.hp)) / \(Int(game.maxHP))").font(.system(size: 9, weight: .bold)).padding(.leading, 4)
            }.frame(width: 220, height: 14).animation(.easeOut(duration: 0.2), value: game.hp)
            ZStack(alignment: .leading) {
                Rectangle().fill(Color.white.opacity(0.12))
                Rectangle().fill(Color.cyan.opacity(0.8)).frame(width: 220 * CGFloat(max(0, min(1, Double(game.pro.xp) / Double(max(1, game.pro.xpNeed))))))
            }.frame(width: 220, height: 4)
            Text("Lv \(game.pro.level)　\(game.areaName)　部屋 \(game.roomNo + 1)/7　\(game.depth + 1)周目").font(.caption2)
            if game.streak >= 3 { Text("🔥 \(game.streak) COMBO").font(.caption.bold()).foregroundStyle(.orange) }
            if game.blessed { Text("✨ 謎解きの加護（与ダメ+15%）").font(.caption2).foregroundStyle(.green) }
            if game.shortcut { Text("🗝 近道の鍵：次の扉で1部屋スキップ").font(.caption2).foregroundStyle(.yellow) }
            VStack(alignment: .leading, spacing: 1) {
                ForEach(game.feed) { item in
                    Text(item.text).font(.caption2).foregroundStyle(item.color).shadow(radius: 2)
                }
            }
        }
    }

    var topRight: some View {
        VStack(alignment: .trailing, spacing: 4) {
            HStack {
                Button { game.usePotion() } label: {
                    Text("🧪 \(game.pro.potions)").font(.callout.bold()).padding(6).background(ink.opacity(0.7), in: Capsule())
                }.foregroundStyle(.white).buttonStyle(PressStyle())
                if game.pvp {
                    Button { chatOpen = true } label: {
                        Text("💬\(net.unread > 0 ? " \(net.unread)" : "")").font(.callout.bold()).padding(6).background(ink.opacity(0.7), in: Capsule())
                    }.foregroundStyle(.white).buttonStyle(PressStyle())
                }
                Button("退出") { quit = true }.foregroundStyle(.white).padding(6)
            }
            Text("DPS \(game.dps)").font(.callout.bold()).foregroundStyle(gold)
            Text("総ダメージ \(game.runDamage)").font(.caption2)
            radarView
        }
    }

    var radarView: some View {
        Canvas { ctx, size in
            ctx.fill(Path(roundedRect: CGRect(origin: .zero, size: size), cornerRadius: 6), with: .color(Color.black.opacity(0.45)))
            ctx.stroke(Path(roundedRect: CGRect(origin: .zero, size: size), cornerRadius: 6), with: .color(gold.opacity(0.6)), lineWidth: 1)
            for pt in game.radar {
                let x = CGFloat((pt.x + 9) / 18) * size.width
                let y = CGFloat((pt.y + 8) / 16) * size.height
                ctx.fill(Path(ellipseIn: CGRect(x: x - 2.5, y: y - 2.5, width: 5, height: 5)), with: .color(Color.red))
            }
            let mx = CGFloat((game.radarMe.x + 9) / 18) * size.width
            let my = CGFloat((game.radarMe.y + 8) / 16) * size.height
            ctx.fill(Path(ellipseIn: CGRect(x: mx - 3.5, y: my - 3.5, width: 7, height: 7)), with: .color(Color.green))
        }.frame(width: 96, height: 86)
    }

    var bossBar: some View {
        VStack(spacing: 3) {
            HStack(spacing: 6) {
                Text("\(game.bossName)　Lv\(game.bossLevel)").font(.caption.bold())
                Text("弱点 \(game.bossWeak.name)").font(.caption2.bold())
                    .padding(.horizontal, 6).background(game.bossWeak.ui.opacity(0.35), in: Capsule())
            }
            ZStack(alignment: .leading) {
                Rectangle().fill(Color.white.opacity(0.15))
                Rectangle().fill(Color.red).frame(width: 340 * CGFloat(max(0, min(1, game.bossFrac))))
                Text("\(Int(game.bossNow)) / \(Int(game.bossMax))").font(.system(size: 9, weight: .bold)).frame(maxWidth: .infinity)
            }.frame(width: 340, height: 14).animation(.easeOut(duration: 0.2), value: game.bossFrac)
        }.frame(maxWidth: .infinity)
    }

    var oppBar: some View {
        VStack(spacing: 3) {
            Text("⚔️ \(game.oppName)").font(.caption.bold())
            ZStack(alignment: .leading) {
                Rectangle().fill(Color.white.opacity(0.15))
                Rectangle().fill(Color.red).frame(width: 300 * CGFloat(max(0, min(1, game.oppHP / max(1, game.oppMax)))))
                Text("\(Int(game.oppHP)) / \(Int(game.oppMax))").font(.system(size: 9, weight: .bold)).frame(maxWidth: .infinity)
            }.frame(width: 300, height: 14)
        }.frame(maxWidth: .infinity)
    }

    var controls: some View {
        HStack(alignment: .bottom, spacing: 10) {
            Circle().stroke(Color.white.opacity(0.4)).frame(width: 130, height: 130)
                .contentShape(Circle())
                .overlay(Circle().fill(Color.white.opacity(0.35)).frame(width: 52).offset(knob))
                .gesture(DragGesture(minimumDistance: 0).onChanged { v in
                    let x = v.location.x - 65, y = v.location.y - 65
                    let k = min(1, 60 / max(1, hypot(x, y)))
                    knob = CGSize(width: x * k, height: y * k)
                    game.stick = knob
                }.onEnded { _ in knob = .zero; game.stick = .zero })
            Spacer()
            Button { game.roll() } label: { Pad(title: "回避", size: 62, frac: game.cdRoll) }.buttonStyle(PressStyle())
            Button { game.useArt() } label: {
                Pad(title: game.stats.element.art, size: 70, frac: game.cdArt, tint: game.stats.element.ui)
            }.buttonStyle(PressStyle())
            Button { game.useSkill() } label: { Pad(title: game.job.skill, size: 80, frac: game.cdSkill) }.buttonStyle(PressStyle())
            Pad(title: "攻撃", size: 110)
                .gesture(DragGesture(minimumDistance: 0)
                    .onChanged { _ in game.attacking = true }
                    .onEnded { _ in game.attacking = false })
        }.foregroundStyle(.white)
    }

    var chooseOverlay: some View {
        ZStack {
            Color.black.opacity(0.65).ignoresSafeArea()
            VStack(spacing: 14) {
                Text("進む扉を選べ　部屋 \(min(7, game.roomNo + (game.shortcut ? 3 : 2)))/7").font(.title3.bold()).foregroundStyle(gold)
                if game.shortcut { Text("🗝 近道の鍵を使用：1部屋スキップします").font(.caption).foregroundStyle(.yellow) }
                HStack(spacing: 12) {
                    ForEach(game.choices, id: \.self) { t in
                        Button { game.choose(t) } label: {
                            VStack(spacing: 6) {
                                Text(t.icon).font(.system(size: 40))
                                Text(t.name).font(.headline)
                                Text(t.desc).font(.caption2).foregroundStyle(.secondary).multilineTextAlignment(.center)
                            }.frame(width: 150, height: 130).panel()
                        }.foregroundStyle(.white).buttonStyle(PressStyle())
                    }
                }
                Text("HP \(Int(game.hp))/\(Int(game.maxHP))　🧪\(game.pro.potions)").font(.caption)
            }
        }
    }

    var altarOverlay: some View {
        ZStack {
            Color.black.opacity(0.65).ignoresSafeArea()
            VStack(spacing: 14) {
                Text("🩸 血の祭壇").font(.title2.bold()).foregroundStyle(.red)
                Text("HPの30%を捧げれば、希少以上の装備が手に入る。").font(.callout)
                HStack(spacing: 16) {
                    Button("血を捧げる") { game.altarChoose(true) }.buttonStyle(.borderedProminent).tint(.red)
                    Button("立ち去る") { game.altarChoose(false) }.buttonStyle(.bordered)
                }
            }.panel()
        }
    }

    var shopOverlay: some View {
        ZStack {
            Color.black.opacity(0.7).ignoresSafeArea()
            VStack(spacing: 6) {
                HStack {
                    Text("🛒 放浪商人").font(.headline).foregroundStyle(gold)
                    Spacer()
                    Text("🪙 \(game.pro.gold)").font(.callout.bold())
                    Button("閉じる") { game.closeShop() }.buttonStyle(.borderedProminent).tint(gold).foregroundStyle(.black)
                }
                ShopView(game: game)
            }.padding(10).panel().padding(16)
        }.foregroundStyle(.white)
    }

    var resultOverlay: some View {
        let win = game.phase == .win
        let secs = Int(game.time - game.runStart)
        return ZStack {
            Color.black.opacity(0.8).ignoresSafeArea()
            ScrollView {
                VStack(spacing: 8) {
                    if game.pvp {
                        Text(win ? "勝利！" : "敗北…").font(.system(size: 38, weight: .light, design: .serif)).tracking(6)
                            .foregroundStyle(win ? gold : Color.red)
                        Text("対戦相手：\(game.oppName)　総ダメージ \(game.runDamage)　最高DPS \(game.bestDPS)").font(.caption)
                        Text("戦績 \(game.pro.pvpWins)勝 \(game.pro.pvpLosses)敗").font(.caption2)
                        HStack(spacing: 14) {
                            Button("拠点へ戻る") { game.toHub() }.buttonStyle(.bordered)
                            Button("再戦") { game.challenge(norm: game.pvpNorm) }.buttonStyle(.borderedProminent).tint(gold).foregroundStyle(.black)
                        }.padding(.top, 6)
                    } else {
                        Text(win ? "踏破！" : "力尽きた…").font(.system(size: 38, weight: .light, design: .serif)).tracking(6)
                            .foregroundStyle(win ? gold : Color.red)
                        Text("討伐 \(game.kills)　総ダメージ \(game.runDamage)　最高DPS \(game.bestDPS)　被ダメージ \(Int(game.takenF))　時間 \(secs / 60):\(String(format: "%02d", secs % 60))").font(.caption)
                        Text("獲得　経験値 \(game.runXP)　🪙 \(game.runGold)　レベル +\(game.runLv)").font(.caption)
                        let mats = Mat.allCases.filter { (game.runMats[$0] ?? 0) > 0 }
                        if !mats.isEmpty {
                            Text(mats.map { "\($0.icon)\($0.name)×\(game.runMats[$0] ?? 0)" }.joined(separator: "　")).font(.caption2).multilineTextAlignment(.center)
                        }
                        ForEach(game.runGear) { g in
                            Text("\(g.slot.icon) \(g.name)【\(g.rarityName)】").font(.caption2).foregroundStyle(g.color)
                        }
                        HStack(spacing: 14) {
                            Button("拠点へ戻る") { game.toHub() }.buttonStyle(.bordered)
                            if win && game.areaIdx < Area.all.count - 1 {
                                Button("次のエリアへ") { game.nextArea() }.buttonStyle(.borderedProminent).tint(gold).foregroundStyle(.black)
                            }
                        }.padding(.top, 6)
                    }
                }.padding()
            }
        }.foregroundStyle(.white)
    }
}

// MARK: - 拠点

struct HubView: View {
    @ObservedObject var game: Game
    @ObservedObject var net: Net
    @State var tab = 0
    let tabs: [(String, String)] = [("⚔️", "出撃"), ("🎒", "装備"), ("🔨", "鍛冶"), ("🛒", "商人"), ("✨", "成長"), ("📖", "図鑑"), ("📡", "通信")]

    var body: some View {
        ZStack {
            HubSceneView(job: Job(rawValue: game.pro.job) ?? .sword).ignoresSafeArea()
            Color.black.opacity(0.28).ignoresSafeArea()
            VStack(spacing: 6) {
                header
                HStack(alignment: .top, spacing: 8) {
                    nav
                    content.frame(maxWidth: .infinity, maxHeight: .infinity).panel()
                }
            }.padding(.horizontal, 10).padding(.vertical, 6)
        }.foregroundStyle(.white)
    }

    var nav: some View {
        VStack(spacing: 5) {
            ForEach(0..<tabs.count, id: \.self) { i in
                Button { withAnimation(.easeOut(duration: 0.15)) { tab = i } } label: {
                    VStack(spacing: 0) {
                        ZStack(alignment: .topTrailing) {
                            Text(tabs[i].0).font(.system(size: 20))
                            if i == 6 && net.unread > 0 { Circle().fill(Color.red).frame(width: 9, height: 9) }
                        }
                        Text(tabs[i].1).font(.system(size: 10, weight: .bold))
                    }.frame(width: 54, height: 42)
                        .background(tab == i ? gold.opacity(0.35) : Color.black.opacity(0.45), in: RoundedRectangle(cornerRadius: 8))
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(tab == i ? gold : Color.clear, lineWidth: 1))
                }.buttonStyle(PressStyle()).foregroundStyle(tab == i ? gold : Color.white)
            }
            Spacer()
        }
    }

    @ViewBuilder var content: some View {
        if tab == 0 { SortieView(game: game) }
        else if tab == 1 { InventoryView(game: game) }
        else if tab == 2 { ForgeView(game: game) }
        else if tab == 3 { ShopView(game: game) }
        else if tab == 4 { PerkView(game: game) }
        else if tab == 5 { DexView(game: game) }
        else { OnlineView(game: game, net: net) }
    }

    var header: some View {
        let p = game.pro
        let frac = max(0, min(1, Double(p.xp) / Double(max(1, p.xpNeed))))
        return HStack(spacing: 10) {
            Text("RELIC KEEP").font(.system(size: 15, weight: .light, design: .serif)).tracking(3).foregroundStyle(gold)
            Text("Lv \(p.level)").font(.callout.bold())
            ProgressView(value: frac).frame(width: 80).tint(.cyan)
            chip("🪙 \(p.gold)")
            chip("👁 \(p.souls)")
            chip("🧪 \(p.potions)")
            chip("PT \(p.points)", p.points > 0 ? Color.yellow.opacity(0.4) : Color.white.opacity(0.12))
            chip("\(p.depth + 1)周目まで解放")
            Spacer()
        }.padding(.horizontal, 10).padding(.vertical, 5)
            .background(Color.black.opacity(0.5), in: RoundedRectangle(cornerRadius: 10))
    }
}

struct SortieView: View {
    @ObservedObject var game: Game
    @State var area = 0
    @State var depth = 0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                head("職業")
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Job.allCases) { j in jobCard(j) }
                    }
                }
                head("エリア")
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(0..<Area.all.count, id: \.self) { i in areaCard(i) }
                    }
                }
                HStack(spacing: 10) {
                    Text("周回 \(depth + 1)周目").font(.callout.bold())
                    Button("−") { depth = max(0, depth - 1) }.buttonStyle(.bordered)
                    Button("＋") { depth = min(game.pro.depth, depth + 1) }.buttonStyle(.bordered)
                    Text("敵Lv+\(depth * 12)・報酬アップ・変異体/最終形態が出現").font(.caption2).foregroundStyle(.secondary)
                    Spacer()
                    Button("出撃") {
                        game.start(job: Job(rawValue: game.pro.job) ?? .sword, area: area, depth: min(depth, game.pro.depth))
                    }.buttonStyle(.borderedProminent).tint(gold).foregroundStyle(.black)
                }
                Text("遊び方：扉を選んで7部屋進み、守護者を倒せ。敵の頭上のLvと弱点色を見よう。謎の間を解くと宝箱・近道・加護が貰える。守護者や精鋭、謎の間の宝箱からは、そのダンジョン限定の激レア装備が低確率で出る（図鑑で確認）。").font(.caption2).foregroundStyle(.secondary)
            }
        }
    }

    func jobCard(_ j: Job) -> some View {
        Button { game.pro.job = j.rawValue } label: {
            VStack(alignment: .leading, spacing: 2) {
                Text(j.name).font(.callout.bold())
                Text("HP \(Int(j.hp))　攻 \(Int(j.damage))").font(.caption2)
                Text(j.blurb).font(.caption2).foregroundStyle(.secondary).lineLimit(2)
                Text("技：\(j.skill)").font(.caption2).foregroundStyle(gold)
            }.frame(width: 140, alignment: .leading).card(game.pro.job == j.rawValue ? gold.opacity(0.3) : Color.white.opacity(0.07))
        }.foregroundStyle(.white).buttonStyle(PressStyle())
    }

    func areaCard(_ i: Int) -> some View {
        let a = Area.all[i]
        let locked = i > game.pro.cleared
        let lo = a.recLv + depth * 12
        return Button { if !locked { area = i } } label: {
            VStack(alignment: .leading, spacing: 2) {
                Text(locked ? "🔒 ???" : a.name).font(.callout.bold())
                Text(locked ? "前のエリアの守護者を倒せ" : a.sub).font(.caption2).foregroundStyle(.secondary).lineLimit(2)
                Text("敵Lv \(lo)〜\(lo + 9)　推奨 Lv\(a.recLv)").font(.caption2)
                Text("\(a.element == .plain ? "属性なし" : "耐性：\(a.element.name)")　\(a.ore.icon)\(a.ore.name)").font(.caption2)
                Text(locked ? "" : "守護者：\(a.boss.name)").font(.caption2).foregroundStyle(gold)
            }.frame(width: 190, alignment: .leading)
                .card(area == i ? Color(a.glow).opacity(0.3) : Color.white.opacity(0.07))
                .overlay(RoundedRectangle(cornerRadius: 9).stroke(area == i ? Color(a.glow) : Color.clear, lineWidth: 1))
        }.foregroundStyle(locked ? Color.gray : Color.white).buttonStyle(PressStyle())
    }
}

// MARK: - 持ち物

func gearCell(_ g: Gear, selected: Bool, equipped: Bool) -> some View {
    ZStack {
        RoundedRectangle(cornerRadius: 8).fill(Color(g.uiColor).opacity(0.14))
        RoundedRectangle(cornerRadius: 8).stroke(selected ? Color.white : Color(g.uiColor), lineWidth: selected ? 2.5 : 1.5)
        Text(g.slot.icon).font(.system(size: 26))
        VStack {
            HStack {
                if g.plus > 0 { Text("+\(g.plus)").font(.system(size: 9, weight: .bold)) }
                Spacer()
                if g.locked { Text("🔒").font(.system(size: 9)) }
            }
            Spacer()
            HStack {
                if equipped { Text("E").font(.system(size: 9, weight: .black)).foregroundStyle(.black).padding(.horizontal, 3).background(Color.yellow, in: Capsule()) }
                Spacer()
                if g.uid != nil { Text("★").font(.system(size: 10)).foregroundStyle(.pink) }
                else if !g.skills.isEmpty { Text("◆").font(.system(size: 9)).foregroundStyle(Color(g.uiColor)) }
            }
        }.padding(3)
    }.frame(width: 60, height: 60)
}

struct InventoryView: View {
    @ObservedObject var game: Game
    @State var filter = 0
    @State var sel: UUID?

    var body: some View {
        let list = game.pro.gear.filter { filter == 0 || $0.slot.rawValue == filter - 1 }.sorted { $0.score > $1.score }
        let job = Job(rawValue: game.pro.job) ?? .sword
        let s = game.pro.stats()
        return HStack(alignment: .top, spacing: 8) {
            VStack(alignment: .leading, spacing: 6) {
                Text("攻撃力 \(Int(game.pro.power(job, s)))　HP \(Int(game.pro.maxHP(job, s)))　会心 \(fmt(5 + s[.crit]))%　会心威力 +\(fmt(50 + s[.critDmg]))%　属性：\(s.element.name)")
                    .font(.caption2).foregroundStyle(gold)
                HStack(spacing: 6) {
                    ForEach(Slot.allCases, id: \.self) { sl in
                        let g = game.pro.equipped(sl)
                        Button { sel = g?.id } label: {
                            VStack(spacing: 1) {
                                Text(sl.icon)
                                Text(g?.name ?? "なし").font(.system(size: 8)).lineLimit(1).foregroundStyle(g?.color ?? Color.gray)
                            }.frame(maxWidth: .infinity).card(Color.white.opacity(0.08))
                        }.buttonStyle(PressStyle()).foregroundStyle(.white)
                    }
                }
                Picker("", selection: $filter) {
                    Text("全て").tag(0); Text("武器").tag(1); Text("防具").tag(2); Text("護符").tag(3)
                }.pickerStyle(.segmented)
                HStack {
                    Text("所持 \(game.pro.gear.count)/150").font(.caption2)
                    Spacer()
                    Button("並・良を一括売却") {
                        let ids = game.pro.gear.filter { $0.rarity <= 1 && !game.pro.isEquipped($0) && !$0.locked }.map { $0.id }
                        for id in ids { game.pro.sellGear(id) }
                    }.font(.caption2).buttonStyle(.bordered)
                }
                ScrollView {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 62), spacing: 6)], spacing: 6) {
                        ForEach(list) { g in
                            Button { sel = g.id } label: { gearCell(g, selected: sel == g.id, equipped: game.pro.isEquipped(g)) }
                                .buttonStyle(PressStyle())
                        }
                    }
                }
            }.frame(maxWidth: .infinity)
            detail.frame(width: 250)
        }
    }

    @ViewBuilder var detail: some View {
        if let id = sel, let g = game.pro.gear.first(where: { $0.id == id }) {
            let eq = game.pro.equipped(g.slot)
            let diff = g.baseValue - (eq?.baseValue ?? 0)
            ScrollView {
                VStack(alignment: .leading, spacing: 5) {
                    Text("\(g.slot.icon) \(g.name) +\(g.plus)").font(.callout.bold()).foregroundStyle(g.color)
                    HStack(spacing: 4) {
                        chip("【\(g.rarityName)】", Color(g.uiColor).opacity(0.35))
                        chip("Tier \(g.tier + 1)")
                        if g.element != .plain { chip("属性 \(g.element.name)", g.element.ui.opacity(0.35)) }
                        if g.uid != nil { chip("ダンジョン限定", Color.pink.opacity(0.4)) }
                    }
                    HStack {
                        Text(g.mainText).font(.caption.bold())
                        if eq != nil && eq?.id != g.id {
                            Text(diff >= 0 ? "▲ +\(Int(diff))" : "▼ \(Int(diff))").font(.caption.bold()).foregroundStyle(diff >= 0 ? Color.green : Color.red)
                        }
                    }
                    ForEach(g.affixes.indices, id: \.self) { i in
                        Text("・\(g.affixes[i].stat.name) +\(fmt(g.affixes[i].value))%").font(.caption2)
                    }
                    ForEach(g.skillList, id: \.self) { sk in
                        VStack(alignment: .leading, spacing: 0) {
                            Text("◆ \(sk.name)").font(.caption.bold()).foregroundStyle(Color.orange)
                            Text(sk.desc).font(.caption2).foregroundStyle(.secondary)
                        }
                    }
                    if let d = g.def { Text("「\(d.flavor)」").font(.caption2).italic().foregroundStyle(.pink) }
                    HStack {
                        Button(game.pro.isEquipped(g) ? "装備中" : "装備") { game.pro.equip(g) }.disabled(game.pro.isEquipped(g))
                        Button(g.locked ? "🔓解除" : "🔒ロック") { game.pro.toggleLock(g.id) }
                    }.buttonStyle(.borderedProminent).tint(gold).foregroundStyle(.black).font(.caption)
                    HStack {
                        Button("売却 🪙\(g.sellPrice)") { game.pro.sellGear(g.id); sel = nil }
                        Button("分解 🪙\(g.scrapGold)+\(Area.of(g.tier).ore.icon)\(g.scrapOre)") { game.pro.dismantle(g.id); sel = nil }
                    }.buttonStyle(.bordered).font(.caption2).disabled(game.pro.isEquipped(g) || g.locked)
                }
            }.card(Color.black.opacity(0.35))
        } else {
            Text("装備をタップして詳細を表示").font(.caption).foregroundStyle(.secondary).frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

// MARK: - 鍛冶

struct ForgeView: View {
    @ObservedObject var game: Game
    @State var mode = 0
    @State var slot = 0
    @State var tier = 0
    @State var element = 0
    @State var fine = false
    @State var result = ""
    @State var sel: UUID?

    var body: some View {
        VStack(spacing: 6) {
            Picker("", selection: $mode) { Text("制作").tag(0); Text("強化・錬成").tag(1) }.pickerStyle(.segmented)
            if mode == 0 { craft } else { tune }
            if !result.isEmpty { Text(result).font(.caption).foregroundStyle(gold) }
        }
    }

    var craft: some View {
        let sl = Slot(rawValue: slot) ?? .weapon
        let el = sl == .weapon ? (Element(rawValue: element) ?? .plain) : Element.plain
        let t = min(tier, game.pro.tierMax)
        let r = Progress.recipe(sl, t, el, fine: fine)
        return ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                head("装備制作")
                Picker("", selection: $slot) { ForEach(Slot.allCases, id: \.self) { s in Text(s.name).tag(s.rawValue) } }.pickerStyle(.segmented)
                Picker("", selection: $tier) {
                    ForEach(0..<Area.all.count, id: \.self) { i in Text(i <= game.pro.tierMax ? "T\(i + 1)" : "🔒").tag(i) }
                }.pickerStyle(.segmented)
                Text("素材ランク：\(Area.all[t].name)（\(Area.all[t].ore.icon)\(Area.all[t].ore.name)）").font(.caption2).foregroundStyle(.secondary)
                if sl == .weapon {
                    Picker("", selection: $element) { ForEach(Element.allCases, id: \.self) { e in Text("属性 \(e.name)").tag(e.rawValue) } }.pickerStyle(.segmented)
                }
                Toggle("上質な制作（希少以上が出やすい・精髄と魔核を追加消費）", isOn: $fine).font(.caption)
                HStack(spacing: 8) {
                    ForEach(r.mats.indices, id: \.self) { i in
                        let m = r.mats[i]
                        Text("\(m.0.icon)\(m.0.name) \(game.pro.count(m.0))/\(m.1)")
                            .font(.caption2).foregroundStyle(game.pro.count(m.0) >= m.1 ? Color.green : Color.red)
                    }
                    Text("🪙 \(game.pro.gold)/\(r.gold)").font(.caption2).foregroundStyle(game.pro.gold >= r.gold ? Color.green : Color.red)
                }
                Button("制作する") {
                    if let g = game.pro.craft(sl, t, el, fine: fine) {
                        result = "\(g.slot.icon) \(g.name)【\(g.rarityName)】を制作！ \(g.mainText)　\(g.affixText)　\(g.skillList.map { "◆" + $0.name }.joined(separator: " "))"
                    }
                }.buttonStyle(.borderedProminent).tint(gold).foregroundStyle(.black).disabled(!game.pro.canPay(r))
                head("回復薬")
                HStack {
                    Text("💧粘液×2 + 🪙20 → 🧪1個（所持 \(game.pro.potions)）").font(.caption2)
                    Button("調合") { game.pro.brew() }.buttonStyle(.bordered).disabled(game.pro.gold < 20 || game.pro.count(.slime) < 2)
                }
            }
        }
    }

    var tune: some View {
        let list = game.pro.gear.sorted { $0.score > $1.score }
        return HStack(alignment: .top, spacing: 8) {
            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 62), spacing: 6)], spacing: 6) {
                    ForEach(list) { g in
                        Button { sel = g.id } label: { gearCell(g, selected: sel == g.id, equipped: game.pro.isEquipped(g)) }.buttonStyle(PressStyle())
                    }
                }
            }.frame(maxWidth: .infinity)
            tuneDetail.frame(width: 260)
        }
    }

    @ViewBuilder var tuneDetail: some View {
        if let id = sel, let g = game.pro.gear.first(where: { $0.id == id }) {
            let ec = game.pro.enhanceCost(g)
            let ore = Area.of(g.tier).ore
            let ra = game.pro.rerollAffixCost(g)
            let rs = game.pro.rerollSkillCost(g)
            let asc = game.pro.ascendCost(g)
            ScrollView {
                VStack(alignment: .leading, spacing: 5) {
                    Text("\(g.slot.icon) \(g.name) +\(g.plus)【\(g.rarityName)】").font(.caption.bold()).foregroundStyle(g.color)
                    Text(g.mainText).font(.caption2)
                    Text(g.affixText).font(.caption2).foregroundStyle(.secondary)
                    Text(g.skillList.map { "◆" + $0.name }.joined(separator: " ")).font(.caption2).foregroundStyle(Color.orange)
                    Divider()
                    Button(g.plus >= 10 ? "強化 最大" : "強化 +\(g.plus + 1)　\(ore.icon)\(ec.ore) 🪙\(ec.gold)") {
                        if game.pro.enhance(g.id) { result = "強化成功！" }
                    }.disabled(g.plus >= 10 || game.pro.gold < ec.gold || game.pro.count(ore) < ec.ore)
                    Button("能力を再錬成　🪙\(ra.gold) 👁\(ra.souls)") {
                        if game.pro.rerollAffix(g.id) { result = "能力が再錬成された" }
                    }.disabled(g.rarity == 0 || g.uid != nil || game.pro.gold < ra.gold || game.pro.souls < ra.souls)
                    Button("スキルを再抽選　🪙\(rs.gold) 👁\(rs.souls)") {
                        if game.pro.rerollSkill(g.id) { result = "スキルが変化した" }
                    }.disabled(Gear.skillCount(g.rarity) == 0 || g.uid != nil || game.pro.gold < rs.gold || game.pro.souls < rs.souls)
                    Button("進化（レア度+1）　🪙\(asc.gold) 👁\(asc.souls) ✨\(asc.ess)") {
                        if game.pro.ascend(g.id) { result = "進化した！" }
                    }.disabled(g.rarity >= 4 || g.uid != nil || game.pro.gold < asc.gold || game.pro.souls < asc.souls || game.pro.count(.essence) < asc.ess)
                    Text("👁魂片は精鋭・守護者・同じ激レア装備の重複から入手。激レア装備は強化のみ可能。").font(.system(size: 9)).foregroundStyle(.secondary)
                }.buttonStyle(.bordered).font(.caption2)
            }.card(Color.black.opacity(0.35))
        } else {
            Text("強化・再錬成する装備を選択").font(.caption).foregroundStyle(.secondary).frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

// MARK: - 商人

struct ShopView: View {
    @ObservedObject var game: Game
    @State var mode = 0

    var body: some View {
        VStack(spacing: 6) {
            Picker("", selection: $mode) { Text("購入").tag(0); Text("素材を売る").tag(1); Text("装備を売る").tag(2) }.pickerStyle(.segmented)
            ScrollView {
                VStack(alignment: .leading, spacing: 6) {
                    if mode == 0 { buy } else if mode == 1 { sellMats } else { sellGear }
                }
            }
        }
    }

    var buy: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("🧪 回復薬（所持 \(game.pro.potions)）").font(.caption.bold())
                Spacer()
                Button("買う 🪙\(game.pro.potionPrice)") { game.pro.buyPotion() }.buttonStyle(.bordered).disabled(game.pro.gold < game.pro.potionPrice)
            }.card()
            HStack {
                head("本日の品揃え")
                Button("入れ替え 🪙150") {
                    if game.pro.gold >= 150 { game.pro.gold -= 150; game.pro.rollShop() }
                }.buttonStyle(.bordered).font(.caption2).disabled(game.pro.gold < 150)
            }
            ForEach(game.pro.shop) { g in
                HStack(alignment: .top) {
                    gearCell(g, selected: false, equipped: false)
                    VStack(alignment: .leading, spacing: 1) {
                        Text("\(g.name)【\(g.rarityName)】").font(.caption.bold()).foregroundStyle(g.color)
                        Text("\(g.mainText)　T\(g.tier + 1)").font(.caption2)
                        Text(g.affixText).font(.system(size: 9)).foregroundStyle(.secondary)
                        Text(g.skillList.map { "◆\($0.name)：\($0.desc)" }.joined(separator: "\n")).font(.system(size: 9)).foregroundStyle(Color.orange)
                    }
                    Spacer()
                    Button("🪙\(g.buyPrice)") { game.pro.buyGear(g.id) }.buttonStyle(.borderedProminent).tint(gold).foregroundStyle(.black)
                        .font(.caption).disabled(game.pro.gold < g.buyPrice)
                }.card()
            }
            head("素材の購入（売値の3倍）")
            ForEach(Mat.allCases, id: \.self) { m in
                HStack {
                    Text("\(m.icon) \(m.name)（所持 \(game.pro.count(m))）").font(.caption)
                    Spacer()
                    Button("×1 🪙\(m.value * 3)") { game.pro.buyMat(m, 1) }.disabled(game.pro.gold < m.value * 3)
                    Button("×10") { game.pro.buyMat(m, 10) }.disabled(game.pro.gold < m.value * 30)
                }.buttonStyle(.bordered).font(.caption2)
            }
        }
    }

    var sellMats: some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach(Mat.allCases, id: \.self) { m in
                let n = game.pro.count(m)
                HStack {
                    Text("\(m.icon) \(m.name) ×\(n)　（1個 🪙\(m.value)）").font(.caption)
                    Spacer()
                    Button("×1") { game.pro.sellMat(m, 1) }.disabled(n < 1)
                    Button("×10") { game.pro.sellMat(m, 10) }.disabled(n < 10)
                    Button("全部") { game.pro.sellMat(m, n) }.disabled(n < 1)
                }.buttonStyle(.bordered).font(.caption2)
            }
        }
    }

    var sellGear: some View {
        let list = game.pro.gear.filter { !game.pro.isEquipped($0) && !$0.locked }.sorted { $0.score < $1.score }
        return VStack(alignment: .leading, spacing: 4) {
            Text("装備中・ロック中のものは売れません").font(.caption2).foregroundStyle(.secondary)
            ForEach(list) { g in
                HStack {
                    gearCell(g, selected: false, equipped: false).scaleEffect(0.7).frame(width: 44, height: 44)
                    VStack(alignment: .leading, spacing: 0) {
                        Text("\(g.name)+\(g.plus)【\(g.rarityName)】").font(.caption).foregroundStyle(g.color)
                        Text(g.mainText).font(.caption2).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button("売る 🪙\(g.sellPrice)") { game.pro.sellGear(g.id) }.buttonStyle(.bordered).font(.caption2)
                }.card()
            }
        }
    }
}

// MARK: - 成長・図鑑

struct PerkView: View {
    @ObservedObject var game: Game
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("能力ポイント 残り \(game.pro.points)").font(.headline).foregroundStyle(gold)
                    Spacer()
                    Button("リセット 🪙\(game.pro.resetCost)") { game.pro.resetPerks() }
                        .buttonStyle(.bordered).font(.caption).disabled(game.pro.gold < game.pro.resetCost)
                }
                ForEach(Perk.all) { p in
                    let l = game.pro.perkLevel(p.id)
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(p.name)　Lv \(l)/\(p.max)").font(.callout.bold())
                            ProgressView(value: Double(l), total: Double(p.max)).tint(gold)
                            Text(p.desc).font(.caption2).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button(l >= p.max ? "最大" : "＋ (\(Perk.cost(l))pt)") { game.pro.buyPerk(p) }
                            .buttonStyle(.bordered).disabled(l >= p.max || game.pro.points < Perk.cost(l))
                    }.card()
                }
            }
        }
    }
}

struct DexView: View {
    @ObservedObject var game: Game
    @State var mode = 0
    var body: some View {
        VStack(spacing: 6) {
            Picker("", selection: $mode) { Text("モンスター").tag(0); Text("激レア装備").tag(1); Text("記録").tag(2) }.pickerStyle(.segmented)
            ScrollView {
                VStack(alignment: .leading, spacing: 6) {
                    if mode == 0 { monsters } else if mode == 1 { uniques } else { records }
                }
            }
        }
    }

    var monsters: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("討伐数に応じて、その敵への与ダメージが +3% / 10・50・150体ごとに上昇する。").font(.caption2).foregroundStyle(.secondary)
            ForEach(Kind.listed, id: \.self) { k in
                let n = game.pro.kills[k.rawValue] ?? 0
                VStack(alignment: .leading, spacing: 2) {
                    Text(n == 0 ? "???" : "\(k.name)　討伐 \(n)　最大到達Lv \(game.pro.maxLv[k.rawValue] ?? 0)　ランク \(game.pro.rank(k))/3（与ダメ+\(game.pro.rank(k) * 3)%）").font(.callout.bold())
                    if n > 0 {
                        Text("弱点：\(k.frail.name)（エリアにより変化）　ドロップ：\(k.drop.map { "\($0.icon)\($0.name)" } ?? "なし")").font(.caption2)
                        Text(k.info).font(.caption2).foregroundStyle(.secondary)
                    }
                }.frame(maxWidth: .infinity, alignment: .leading).card()
            }
        }
    }

    var uniques: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("収集 \(game.pro.uniques.count)/\(UniqueDef.all.count)　守護者は10回外すと次で確定（現在 \(game.pro.pity)/9）。周回数が上がるほど出やすい（+50%/周）。").font(.caption2).foregroundStyle(.pink)
            ForEach(UniqueDef.all, id: \.id) { d in
                let have = game.pro.uniques.contains(d.id)
                VStack(alignment: .leading, spacing: 2) {
                    Text(have ? "★ \(d.name)（\(d.slot.name)）" : "？？？（\(d.slot.name)）").font(.callout.bold()).foregroundStyle(have ? Color.pink : Color.gray)
                    Text("入手：\(d.sourceText)").font(.caption2)
                    if have {
                        Text(d.skills.map { "◆\($0.name)" }.joined(separator: " ") + "　" + d.affixes.map { "\($0.stat.name)+\(Int($0.value))%" }.joined(separator: " ")).font(.caption2).foregroundStyle(Color.orange)
                        Text("「\(d.flavor)」").font(.caption2).italic().foregroundStyle(.secondary)
                    }
                }.frame(maxWidth: .infinity, alignment: .leading).card(have ? Color.pink.opacity(0.12) : Color.white.opacity(0.05))
            }
        }
    }

    var records: some View {
        let p = game.pro
        return VStack(alignment: .leading, spacing: 4) {
            Text("出撃回数 \(p.runs)　クリア回数 \(p.clears)　解放済み \(p.depth + 1)周目").font(.caption)
            Text("最高DPS \(p.bestDPS)　謎解き成功 \(p.puzzles)回").font(.caption)
            Text("対戦 \(p.pvpWins)勝 \(p.pvpLosses)敗").font(.caption)
            Text("総討伐数 \(p.kills.values.reduce(0, +))").font(.caption)
        }.card()
    }
}

// MARK: - 通信（同じWi-Fi）とチャット

struct OnlineView: View {
    @ObservedObject var game: Game
    @ObservedObject var net: Net
    @State var name = ""
    @State var norm = true

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            ScrollView {
                VStack(alignment: .leading, spacing: 6) {
                    head("同じWi-Fiで通信")
                    HStack {
                        TextField("名前", text: $name).textFieldStyle(.roundedBorder).font(.caption)
                        Button("変更") { net.rename(name) }.buttonStyle(.bordered).font(.caption)
                    }
                    Text("あなたの名前：\(net.myName)").font(.caption2).foregroundStyle(.secondary)
                    Text(net.status).font(.caption2).foregroundStyle(gold)
                    HStack {
                        Button("部屋を作る") { net.host() }.disabled(net.hosting)
                        Button("部屋を探す") { net.search() }.disabled(net.browsing)
                        Button("切断") { net.stop() }
                    }.buttonStyle(.bordered).font(.caption)
                    if net.browsing {
                        ForEach(net.found, id: \.self) { p in
                            HStack {
                                Text("📡 \(p.displayName)").font(.caption)
                                Spacer()
                                Button("接続") { net.invite(p) }.buttonStyle(.borderedProminent).tint(gold).foregroundStyle(.black).font(.caption)
                            }.card()
                        }
                        if net.found.isEmpty { Text("探しています…相手が「部屋を作る」を押すと表示されます").font(.caption2).foregroundStyle(.secondary) }
                    }
                    ForEach(net.connected, id: \.self) { p in Text("🟢 接続中：\(p.displayName)").font(.caption.bold()) }
                    head("対戦")
                    Toggle("同条件で戦う（装備・レベル無視）", isOn: $norm).font(.caption)
                    Button("対戦を申し込む") { game.challenge(norm: norm) }
                        .buttonStyle(.borderedProminent).tint(gold).foregroundStyle(.black).disabled(net.connected.isEmpty)
                    Text("戦績 \(game.pro.pvpWins)勝 \(game.pro.pvpLosses)敗　勝利で🪙100。\nオフにすると装備・スキル込みの本気バトル。").font(.caption2).foregroundStyle(.secondary)
                    Text("※初回は「ローカルネットワーク」の許可ダイアログで「許可」を押してください。").font(.system(size: 9)).foregroundStyle(.secondary)
                }
            }.frame(width: 250)
            ChatView(net: net).frame(maxWidth: .infinity)
        }.onAppear { name = net.myName }
    }
}

struct ChatView: View {
    @ObservedObject var net: Net
    @State var text = ""
    let stamps = ["👍", "😂", "🔥", "⚔️", "🛡️", "💀", "🎉", "🙏", "❤️", "😱", "🤔", "GG"]

    var body: some View {
        VStack(spacing: 4) {
            HStack {
                Text("💬 チャット").font(.callout.bold()).foregroundStyle(gold)
                Spacer()
                Button("履歴消去") { net.clearChat() }.font(.caption2).buttonStyle(.bordered)
            }
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 6) {
                        ForEach(net.messages) { m in bubble(m).id(m.id) }
                    }
                }
                .onChange(of: net.messages.count) { _, _ in
                    if let l = net.messages.last { withAnimation { proxy.scrollTo(l.id, anchor: .bottom) } }
                }
                .onAppear { if let l = net.messages.last { proxy.scrollTo(l.id, anchor: .bottom) } }
            }
            if let t = net.typingFrom { Text("\(t) が入力中…").font(.caption2).foregroundStyle(.secondary).frame(maxWidth: .infinity, alignment: .leading) }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    ForEach(stamps, id: \.self) { s in
                        Button(s) { net.say(s, stamp: true) }.font(.title3).buttonStyle(PressStyle())
                    }
                }
            }
            HStack {
                TextField("メッセージを入力", text: $text).textFieldStyle(.roundedBorder).font(.caption)
                    .onChange(of: text) { _, _ in net.typing() }
                    .onSubmit { send() }
                Button("送信") { send() }.buttonStyle(.borderedProminent).tint(gold).foregroundStyle(.black)
            }
        }
        .onAppear { net.chatOpen = true; net.unread = 0 }
        .onDisappear { net.chatOpen = false }
    }

    func send() {
        net.say(text)
        text = ""
    }

    @ViewBuilder func bubble(_ m: ChatMessage) -> some View {
        if m.kind == 2 {
            Text(m.text).font(.caption2).foregroundStyle(.secondary).frame(maxWidth: .infinity)
        } else {
            VStack(alignment: m.mine ? .trailing : .leading, spacing: 1) {
                HStack(spacing: 4) {
                    if !m.mine { Text(m.from).font(.system(size: 10, weight: .bold)).foregroundStyle(Color.cyan) }
                    Text(m.date.formatted(date: .omitted, time: .shortened)).font(.system(size: 9)).foregroundStyle(.secondary)
                }
                Text(m.text)
                    .font(m.kind == 1 ? .system(size: 34) : .callout)
                    .padding(m.kind == 1 ? 2 : 8)
                    .background(m.kind == 1 ? Color.clear : (m.mine ? gold.opacity(0.35) : Color.white.opacity(0.12)), in: RoundedRectangle(cornerRadius: 10))
                if !m.reactions.isEmpty {
                    HStack(spacing: 3) {
                        ForEach(m.reactions.sorted { $0.key < $1.key }, id: \.key) { r in
                            Text("\(r.key)\(r.value)").font(.caption2).padding(.horizontal, 4).background(Color.white.opacity(0.15), in: Capsule())
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: m.mine ? .trailing : .leading)
            .contextMenu {
                ForEach(["👍", "❤️", "😂", "🔥", "😮"], id: \.self) { e in
                    Button(e) { net.react(m.id, e) }
                }
                Button("コピー") { UIPasteboard.general.string = m.text }
            }
        }
    }
}
