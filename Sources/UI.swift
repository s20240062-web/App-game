import SwiftUI
import SceneKit
import MultipeerConnectivity

// MARK: - テーマ

struct PanelStyle: ViewModifier {
    private var corner: some View { Rectangle().fill(gold).frame(width: 8, height: 8).rotationEffect(.degrees(45)) }
    func body(content: Content) -> some View {
        content.padding(10).pixelFrameBackground(.panel)
    }
}

struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.93 : 1)
            .brightness(configuration.isPressed ? 0.15 : 0)
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
            .onChange(of: configuration.isPressed) { _, p in if p { Sound.shared.play(.button) } }
    }
}

extension View {
    func panel() -> some View { modifier(PanelStyle()) }
    func card(_ c: Color = Color.white.opacity(0.07)) -> some View {
        self.padding(8).pixelFrameBackground(.listRow)
            .overlay(c.padding(5).allowsHitTesting(false))
    }
}

func head(_ t: String) -> some View {
    HStack(spacing: 6) {
        Rectangle().fill(gold).frame(width: 7, height: 7).rotationEffect(.degrees(45))
        RText(t).font(.system(size: 15, weight: .semibold, design: .serif)).foregroundStyle(gold)
        Rectangle().fill(gold.opacity(0.3)).frame(height: 1)
    }
}

func chip(_ t: String, _ c: Color = Color.white.opacity(0.15)) -> some View {
    RText(t).font(.caption2.bold()).padding(.horizontal, 6).padding(.vertical, 2).background(c, in: Capsule())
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
    @State private var titled = true

    var body: some View {
        ZStack {
            ink.ignoresSafeArea()
            if titled {
                TitleView(job: Job(rawValue: game.pro.job) ?? .sword, look: game.pro.look()) { titled = false }
            } else if game.phase == .hub { HubView(game: game, net: net) } else { PlayView(game: game, net: net) }
        }
        .onAppear { game.attach(net) }
        .onChange(of: scenePhase) { _, s in if s != .active { game.pro.save() } }
        .alert("接続の招待", isPresented: Binding(get: { net.pending != nil }, set: { _ in })) {
            Button("承認") { net.respond(true) }
            Button("拒否", role: .cancel) { net.respond(false) }
        } message: {
            RText("\(net.pending?.displayName ?? "") が接続を求めています。許可しますか？")
        }
    }
}

struct Pad: View {
    let title: String
    let size: CGFloat
    var frac: Float = 0
    var tint: Color = gold
    var art: ControlUIAsset = .skill
    @Environment(\.padDown) var down
    var body: some View {
        ZStack {
            controlUIImageView(art == .attack && down ? .attackPressed : art).resizable()
            if frac > 0 {
                Circle().trim(from: 0, to: CGFloat(frac)).fill(Color.black.opacity(0.62))
                    .rotationEffect(.degrees(-90)).padding(size * 0.08)
            }
            Circle().stroke(tint.opacity(0.7), lineWidth: 1.5).padding(size * 0.14)
            RText(title).font(.system(size: max(9, size * 0.13), weight: .black)).shadow(color: .black, radius: 1, x: 1, y: 1)
                .lineLimit(1).minimumScaleFactor(0.6).padding(.horizontal, 6).offset(y: size * 0.27)
        }.frame(width: size, height: size)
    }
}

private struct PadDownKey: EnvironmentKey { static let defaultValue = false }
extension EnvironmentValues {
    var padDown: Bool {
        get { self[PadDownKey.self] }
        set { self[PadDownKey.self] = newValue }
    }
}

struct TouchPad<Label: View>: View {
    let down: () -> Void
    var up: () -> Void = {}
    @ViewBuilder let label: () -> Label
    @GestureState private var pressed = false

    var body: some View {
        label().environment(\.padDown, pressed)
            .scaleEffect(pressed ? 0.88 : 1)
            .brightness(pressed ? 0.25 : 0)
            .padding(5)
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0).updating($pressed) { _, s, _ in s = true })
            .onChange(of: pressed) { _, p in p ? down() : up() }
            .onDisappear { up() }
    }
}

// MARK: - プレイ画面

struct PlayView: View {
    @ObservedObject var game: Game
    @ObservedObject var net: Net
    @State var quit = false
    @State var chatOpen = false
    @State var editCtl = false

    var body: some View {
        ZStack {
            SceneHolder(game: game).ignoresSafeArea()
            hud
        .overlay { GotStack(items: game.got).offset(y: -20) }
            if game.bossFrac > 0 {
                bossBar.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top).padding(.top, 50).allowsHitTesting(false)
                    .padding(.bottom, 2).allowsHitTesting(false)
            }
            if let info = game.nearDrop {
                DropCard(info: info)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                    .padding(.top, 8).padding(.trailing, 24 + 110 + 12).allowsHitTesting(false)
                    .transition(.opacity)
            }
            PlayControls(game: game)
            FireHUD()
            Rectangle().fill(game.flashColor ?? Color.clear).ignoresSafeArea().allowsHitTesting(false)
                .animation(.easeOut(duration: 0.2), value: game.flashColor != nil)
            if let b = game.banner { bannerView(b) }
            if !game.choices.isEmpty { chooseOverlay }
            if game.altarOpen { altarOverlay }
            if game.shopOpen { shopOverlay }
            if game.phase == .win || game.phase == .lose { resultOverlay }
            if editCtl {
                ControlEditorView(game: game) { editCtl = false; if !game.pvp { game.holdUI = false } }
            }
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
            RText(b).font(.system(size: 34, weight: .heavy, design: .serif)).foregroundStyle(gold).shadow(color: .black, radius: 4)
            RText(game.bannerSub).font(.callout.bold()).foregroundStyle(.white).shadow(color: .black, radius: 3)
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
                RText(game.puzzleHint).font(.callout.bold()).padding(8)
                    .background(Color.black.opacity(0.6), in: Capsule())
                    .overlay(Capsule().stroke(gold, lineWidth: 1))
                    .frame(maxWidth: .infinity)
            }
            if game.pvp { oppBar }
            RText(game.message).font(.callout.bold()).shadow(radius: 3).frame(maxWidth: .infinity)
            Spacer()
        }.padding(.horizontal, 24).padding(.vertical, 12)
    }

    var topLeft: some View {
        VStack(alignment: .leading, spacing: 3) {
            FrameBar(asset: .player, width: 270, frac: CGFloat(game.hp / max(1, game.maxHP)),
                     color: game.hp < game.maxHP * 0.3 ? .red : Color(red: 0.2, green: 0.75, blue: 0.3),
                     shield: CGFloat(game.shield / max(1, game.maxHP)), text: "\(Int(game.hp)) / \(Int(game.maxHP))")
            FrameBar(asset: .mp, width: 220, frac: CGFloat(max(0, min(1, Double(game.pro.xp) / Double(max(1, game.pro.xpNeed))))),
                     color: Color.cyan, text: "")
            RText("Lv \(game.pro.level)　\(game.areaName)　部屋 \(game.roomNo + 1)/7　\(game.depth + 1)周目").font(.caption2)
            if game.streak >= 3 { RText("🔥 \(game.streak) COMBO").font(.caption.bold()).foregroundStyle(.orange) }
            if game.blessed { RText("✨ 謎解きの加護（与ダメ+15%）").font(.caption2).foregroundStyle(.green) }
            if game.shortcut { RText("🗝 近道の鍵：次の扉で1部屋スキップ").font(.caption2).foregroundStyle(.yellow) }
            VStack(alignment: .leading, spacing: 1) {
                ForEach(game.feed) { item in
                    RText(item.text).font(.caption2).foregroundStyle(item.color).shadow(radius: 2)
                }
            }
        }
    }

    var topRight: some View {
        VStack(alignment: .trailing, spacing: 4) {
            HStack {
                if !game.pvp {
                    Button { editCtl = true; game.holdUI = true } label: {
                        VStack(spacing: 0) {
                            controlUIImageView(.pause).resizable().frame(width: 38, height: 38)
                            Text("操作設定").font(.system(size: 9, weight: .bold))
                        }
                    }.foregroundStyle(.white).buttonStyle(PressStyle())
                }
                if game.pvp {
                    Button { chatOpen = true } label: {
                        RText("💬\(net.unread > 0 ? " \(net.unread)" : "")").font(.callout.bold()).padding(6).background(ink.opacity(0.7), in: Capsule())
                    }.foregroundStyle(.white).buttonStyle(PressStyle())
                }
                Button("退出") { quit = true }.foregroundStyle(.white).padding(6)
            }
            RText("DPS \(game.dps)").font(.callout.bold()).foregroundStyle(gold)
            RText("総ダメージ \(game.runDamage)").font(.caption2)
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
        VStack(spacing: 1) {
            HStack(spacing: 8) {
                RText(game.bossName).font(.system(size: 16, weight: .black, design: .serif)).foregroundStyle(gold)
                RText("Lv\(game.bossLevel)").font(.caption.bold())
                RText("弱点 \(game.bossWeak.name)").font(.caption2.bold())
                    .padding(.horizontal, 6).background(game.bossWeak.ui.opacity(0.45), in: Capsule())
            }.shadow(color: .black, radius: 2)
            FrameBar(asset: .boss, width: 340, frac: CGFloat(game.bossFrac), color: Color(red: 0.85, green: 0.1, blue: 0.15),
                     text: "\(Int(game.bossNow)) / \(Int(game.bossMax))  \(Int((game.bossFrac * 100).rounded(.up)))%")
        }.frame(maxWidth: .infinity)
    }

    var oppBar: some View {
        VStack(spacing: 3) {
            RText("⚔️ \(game.oppName)").font(.caption.bold())
            ZStack(alignment: .leading) {
                Rectangle().fill(Color.white.opacity(0.15))
                Rectangle().fill(Color.red).frame(width: 300 * CGFloat(max(0, min(1, game.oppHP / max(1, game.oppMax)))))
                RText("\(Int(game.oppHP)) / \(Int(game.oppMax))").font(.system(size: 9, weight: .bold)).frame(maxWidth: .infinity)
            }.frame(width: 300, height: 14)
        }.frame(maxWidth: .infinity)
    }

    var chooseOverlay: some View {
        ZStack {
            Color.black.opacity(0.65).ignoresSafeArea()
            VStack(spacing: 14) {
                RText("進む扉を選べ　部屋 \(min(7, game.roomNo + (game.shortcut ? 3 : 2)))/7").font(.title3.bold()).foregroundStyle(gold)
                if game.shortcut { RText("🗝 近道の鍵を使用：1部屋スキップします").font(.caption).foregroundStyle(.yellow) }
                HStack(spacing: 12) {
                    ForEach(game.choices, id: \.self) { t in
                        Button { game.choose(t) } label: {
                            VStack(spacing: 6) {
                                RText(t.icon).font(.system(size: 40))
                                RText(t.name).font(.headline)
                                RText(t.desc).font(.caption2).foregroundStyle(.secondary).multilineTextAlignment(.center)
                            }.frame(width: 150, height: 130).panel()
                        }.foregroundStyle(.white).buttonStyle(PressStyle())
                    }
                }
                RText("HP \(Int(game.hp))/\(Int(game.maxHP))　🧪\(game.pro.potions)").font(.caption)
            }
        }
    }

    var altarOverlay: some View {
        ZStack {
            Color.black.opacity(0.65).ignoresSafeArea()
            VStack(spacing: 14) {
                RText("🩸 血の祭壇").font(.title2.bold()).foregroundStyle(.red)
                RText("HPの30%を捧げれば、希少以上の装備が手に入る。").font(.callout)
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
                    RText("🛒 放浪商人").font(.headline).foregroundStyle(gold)
                    Spacer()
                    RText("🪙 \(game.pro.gold)").font(.callout.bold())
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
                        RText(win ? "勝利！" : "敗北…").font(.system(size: 38, weight: .light, design: .serif)).tracking(6)
                            .foregroundStyle(win ? gold : Color.red)
                        RText("対戦相手：\(game.oppName)　総ダメージ \(game.runDamage)　最高DPS \(game.bestDPS)").font(.caption)
                        RText("戦績 \(game.pro.pvpWins)勝 \(game.pro.pvpLosses)敗").font(.caption2)
                        HStack(spacing: 14) {
                            Button("拠点へ戻る") { game.toHub() }.buttonStyle(.bordered)
                            Button("再戦") { game.challenge(norm: game.pvpNorm) }.buttonStyle(.borderedProminent).tint(gold).foregroundStyle(.black)
                        }.padding(.top, 6)
                    } else {
                        RText(win ? "踏破！" : "力尽きた…").font(.system(size: 38, weight: .light, design: .serif)).tracking(6)
                            .foregroundStyle(win ? gold : Color.red)
                        RText("討伐 \(game.kills)　総ダメージ \(game.runDamage)　最高DPS \(game.bestDPS)　被ダメージ \(Int(game.takenF))　時間 \(secs / 60):\(String(format: "%02d", secs % 60))").font(.caption)
                        RText("獲得　経験値 \(game.runXP)　🪙 \(game.runGold)　レベル +\(game.runLv)").font(.caption)
                        let mats = Mat.allCases.filter { (game.runMats[$0] ?? 0) > 0 }
                        if !mats.isEmpty {
                            RText(mats.map { "\($0.icon)\($0.name)×\(game.runMats[$0] ?? 0)" }.joined(separator: "　")).font(.caption2).multilineTextAlignment(.center)
                        }
                        ForEach(game.runGear) { g in
                            HStack { GearIconImage(gearIconName(uid: g.uid, slot: g.slot.rawValue, tier: g.tier, element: g.element.rawValue), 56).shadow(color: g.color, radius: 8)
                                RText("［\(g.slot.name)］\(g.name)【\(g.rarityName)】").font(.caption2).foregroundStyle(g.color) }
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
    @State var editCtl = false
    let tabs: [(String, String)] = [("menu_sortie", "出撃"), ("menu_equipment", "装備"), ("menu_smith", "鍛冶"), ("menu_shop", "商人"), ("menu_growth", "成長"), ("menu_book", "図鑑"), ("menu_net", "通信")]

    var body: some View {
        ZStack {
            HubSceneView(job: Job(rawValue: game.pro.job) ?? .sword, look: game.pro.look()).ignoresSafeArea()
                .onAppear { Sound.shared.bgm(-1) }
            Color.black.opacity(0.28).ignoresSafeArea()
            VStack(spacing: 6) {
                header
                HStack(alignment: .top, spacing: 8) {
                    nav
                    content.frame(maxWidth: .infinity, maxHeight: .infinity).panel()
                }
            }.padding(.horizontal, 10).padding(.vertical, 6)
        }.foregroundStyle(.white)
            .fullScreenCover(isPresented: $editCtl) { ControlEditorView(game: game) { editCtl = false } }
    }

    var nav: some View {
        VStack(spacing: 5) {
            ForEach(0..<tabs.count, id: \.self) { i in
                Button { withAnimation(.easeOut(duration: 0.15)) { tab = i } } label: {
                    VStack(spacing: 0) {
                        ZStack(alignment: .topTrailing) {
                            IconImage(tabs[i].0, 26)
                            if i == 6 && net.unread > 0 { Circle().fill(Color.red).frame(width: 9, height: 9) }
                        }
                        RText(tabs[i].1).font(.system(size: 10, weight: .bold))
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
        else if tab == 4 { SkillTreeView(game: game) }
        else if tab == 5 { DexView(game: game) }
        else { OnlineView(game: game, net: net) }
    }

    var header: some View {
        let p = game.pro
        let frac = max(0, min(1, Double(p.xp) / Double(max(1, p.xpNeed))))
        return HStack(spacing: 10) {
            RText("RELIC KEEP").font(.system(size: 15, weight: .light, design: .serif)).tracking(3).foregroundStyle(gold)
            RText("Lv \(p.level)").font(.callout.bold())
            ProgressView(value: frac).frame(width: 80).tint(.cyan)
            chip("🪙 \(p.gold)")
            chip("👁 \(p.souls)")
            chip("🧪 \(p.potions)")
            chip("PT \(p.points)", p.points > 0 ? Color.yellow.opacity(0.4) : Color.white.opacity(0.12))
            chip("\(p.depth + 1)周目まで解放")
            Spacer()
            Button { editCtl = true } label: {
                Text(verbatim: "操作設定").font(.caption.bold()).padding(.horizontal, 8).padding(.vertical, 3)
                    .overlay(RoundedRectangle(cornerRadius: 5).stroke(gold, lineWidth: 1))
            }.foregroundStyle(gold)
            SoundToggle()
            FireButton(game: game)
        }.padding(.horizontal, 10).padding(.vertical, 5)
            .background(Color.black.opacity(0.5), in: RoundedRectangle(cornerRadius: 10))
    }
}

struct SortieView: View {
    @ObservedObject var game: Game
    @State var area = 0
    @State var depth = 0
    static let areaIcons = ["area_mine", "area_ice", "area_lava", "area_swamp", "area_tower", "area_grave", "area_void"]

    var body: some View {
        let a = Area.all[area]
        let lo = a.recLv + depth * 12
        return HStack(alignment: .top, spacing: 10) {
            ScrollView {
                VStack(spacing: 6) {
                    ForEach(0..<Area.all.count, id: \.self) { i in areaRow(i) }
                }.padding(4)
            }.frame(width: 170)
            ScrollView {
                VStack(spacing: 8) {
                    HStack(spacing: 12) {
                        IconImage(Self.areaIcons[area], 52).shadow(color: Color(a.glow), radius: 12)
                        VStack(alignment: .leading, spacing: 3) {
                            RText(a.name).font(.system(size: 22, weight: .black, design: .serif)).foregroundStyle(gold)
                            RText("敵Lv \(lo)〜\(lo + 9)").font(.callout.bold())
                            RText("守護者 \(a.boss.name)").font(.caption.bold()).foregroundStyle(Color(a.glow))
                            Text(verbatim: "限定ドロップ：\(coreName(area))（所持\(game.pro.coreCount(area))）").font(.caption2.bold()).foregroundStyle(.pink)
                            RText("\(a.element == .plain ? "耐性なし" : "耐性 \(a.element.name)")　\(a.ore.icon)\(a.ore.name)").font(.caption2)
                        }
                    DungeonPreview(area: area).frame(minWidth: 150, maxWidth: .infinity).frame(height: 130)
                        .background(LinearGradient(colors: [Color(a.fog), .black], startPoint: .top, endPoint: .bottom))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(gold.opacity(0.6), lineWidth: 1.5))
                    }.card()
                    Text(verbatim: "武器種：" + (game.pro.equipped(.weapon)?.typeTag ?? "素手")).font(.caption.bold()).foregroundStyle(gold)
                    HStack(spacing: 10) {
                        Button("−") { depth = max(0, depth - 1) }.buttonStyle(.bordered)
                        RText("\(depth + 1)周目").font(.callout.bold())
                        Button("＋") { depth = min(game.pro.depth, depth + 1) }.buttonStyle(.bordered)
                        Spacer()
                        Button {
                            game.start(job: Job(rawValue: game.pro.job) ?? .sword, area: area, depth: min(depth, game.pro.depth))
                        } label: {
                            RText("出 撃").font(.system(size: 22, weight: .black, design: .serif)).foregroundStyle(.black)
                                .padding(.horizontal, 36).padding(.vertical, 10)
                                .background(LinearGradient(colors: [Color.yellow, gold, Color.orange], startPoint: .top, endPoint: .bottom), in: RoundedRectangle(cornerRadius: 6))
                                .overlay(RoundedRectangle(cornerRadius: 3).stroke(Color.black.opacity(0.5), lineWidth: 1).padding(3))
                                .shadow(color: gold.opacity(0.7), radius: 8)
                        }.buttonStyle(PressStyle())
                    }
                }.padding(4)
            }
        }
    }

    func jobTile(_ j: Job) -> some View {
        let on = game.pro.job == j.rawValue
        return Button { game.pro.job = j.rawValue } label: {
            VStack(spacing: 2) {
                IconImage("job_\(j)", 40)
                RText(j.name).font(.caption.bold())
                RText(j.skill).font(.system(size: 9)).foregroundStyle(gold).lineLimit(1)
            }.frame(maxWidth: .infinity).card(on ? gold.opacity(0.35) : Color.white.opacity(0.07))
                .scaleEffect(on ? 1.05 : 1).shadow(color: on ? gold : .clear, radius: 7)
        }.foregroundStyle(.white).buttonStyle(PressStyle())
    }

    func areaRow(_ i: Int) -> some View {
        let locked = i > game.pro.cleared
        let on = area == i
        return Button { if !locked { area = i } } label: {
            HStack(spacing: 6) {
                IconImage(locked ? "lock" : Self.areaIcons[i], 34)
                RText(locked ? "未踏の地" : Area.all[i].name).font(.caption.bold()).lineLimit(2)
                Spacer(minLength: 0)
            }.card(on ? Color(Area.all[i].glow).opacity(0.4) : Color.white.opacity(0.07))
                .scaleEffect(on ? 1.03 : 1).shadow(color: on ? Color(Area.all[i].glow) : .clear, radius: 6)
        }.foregroundStyle(locked ? Color.gray : Color.white).buttonStyle(PressStyle())
    }
}

// MARK: - 持ち物

func gearCellBase(_ g: Gear, selected: Bool, equipped: Bool) -> some View {
    ZStack {
        RoundedRectangle(cornerRadius: 8).fill(Color(g.uiColor).opacity(0.14))
        RoundedRectangle(cornerRadius: 8).stroke(selected ? Color.white : Color(g.uiColor), lineWidth: selected ? 2.5 : 1.5)
        GearIconImage(gearIconName(uid: g.uid, slot: g.slot.rawValue, tier: g.tier, element: g.element.rawValue), 46)
        VStack {
            HStack {
                if g.plus > 0 { RText("+\(g.plus)").font(.system(size: 9, weight: .bold)) }
                Spacer()
                if g.locked { RText("🔒").font(.system(size: 9)) }
            }
            Spacer()
            HStack {
                if equipped { RText("E").font(.system(size: 9, weight: .black)).foregroundStyle(.black).padding(.horizontal, 3).background(Color.yellow, in: Capsule()) }
                Spacer()
                if g.uid != nil { RText("★").font(.system(size: 10)).foregroundStyle(.pink) }
                else if !g.skills.isEmpty { RText("◆").font(.system(size: 9)).foregroundStyle(Color(g.uiColor)) }
            }
        }.padding(3)
    }.frame(width: 60, height: 60)
}

func gearCell(_ g: Gear, selected: Bool, equipped: Bool) -> some View {
    gearCellBase(g, selected: selected, equipped: equipped).overlay(alignment: .bottomTrailing) {
        Text(verbatim: g.ivRank).font(.system(size: 11, weight: .black)).foregroundStyle(g.ivValue >= 80 ? Color.yellow : Color.white)
            .shadow(color: .black, radius: 1).padding(3)
    }
}

func setText(_ t: Int, _ n: Int) -> String {
    let b = SetBonus.all[t]
    let two = "2部位 \(b.two.0.name)+\(Int(b.two.1))%"
    let four = "\(n >= 4 ? "✓" : "・")4部位 \(b.four.name)"
    let six = "\(n >= 6 ? "✓" : "・")6部位 \(b.six.0.name)+\(Int(b.six.1))%"
    return "\(b.name)シリーズ \(n)部位　✓\(two)　\(four)　\(six)"
}

struct InventoryView: View {
    @ObservedObject var game: Game
    @State var filter = 0
    @State var sel: UUID?
    @StateObject var dnd = DnD()
    @State var artSlot = 0
    @State var artOpen = false

    var body: some View { content.dndRoot(dnd).padding(8).pixelFrameBackground(.panel).sheet(isPresented: $artOpen) { ArtifactSheet(game: game, slot: artSlot) } }

    private func slotCell(_ sl: Slot) -> some View {
        let g = game.pro.equipped(sl)
        return Button { sel = g?.id; filter = sl.rawValue + 1 } label: {
            VStack(spacing: 1) {
                if let g = g {
                    GearIconImage(gearIconName(uid: g.uid, slot: g.slot.rawValue, tier: g.tier, element: g.element.rawValue), 38)
                } else if sl.rawValue < 3 {
                    IconImage("slot_" + sl.part, 38).opacity(0.5)
                } else {
                    GearIconImage(gearSlotIconName(part: sl.part), 38).opacity(0.5)
                }
                RText(g?.name ?? sl.name).font(.system(size: 8)).lineLimit(1).foregroundStyle(g?.color ?? Color.gray)
            }.frame(width: 54).card(filter == sl.rawValue + 1 ? gold.opacity(0.35) : Color.white.opacity(0.08))
        }.buttonStyle(PressStyle()).foregroundStyle(.white)
        .dropZone(dnd, id: "slot\(sl.rawValue)") { p in
            guard let g = game.pro.gear.first(where: { $0.id.uuidString == p }), g.slot == sl else { return false }
            game.pro.equip(g); sel = g.id; filter = sl.rawValue + 1
            return true
        }
        .dragSource(dnd, payload: g == nil ? "" : "slot:\(sl.rawValue)", axis: .horizontal) {
            if let g = g { GearIconImage(gearIconName(uid: g.uid, slot: g.slot.rawValue, tier: g.tier, element: g.element.rawValue), 52) }
        }
    }

    private var slotColumn: some View {
        HStack(alignment: .top, spacing: 4) {
            VStack(spacing: 3) { ForEach([Slot.head, .armor, .arms, .legs, .feet], id: \.self) { slotCell($0) } }
            VStack(spacing: 3) { slotCell(.weapon); slotCell(.charm) }
        }
    }

    private var artifactRow: some View {
        HStack(spacing: 6) {
            ForEach(0..<3, id: \.self) { i in
                Button { artSlot = i; artOpen = true } label: {
                    VStack(spacing: 0) {
                        if let a = game.pro.artifact(i) {
                            artifactIconImage(a.k, size: 34)
                            Text(verbatim: a.def.name).font(.system(size: 9, weight: .bold)).foregroundStyle(a.color).lineLimit(1)
                        } else {
                            Text(verbatim: "＋").font(.title3).foregroundStyle(.gray)
                            Text(verbatim: "アーティファクト").font(.system(size: 8)).foregroundStyle(.gray)
                        }
                    }.frame(maxWidth: .infinity, minHeight: 50).pixelFrameBackground(.listRow)
                }.buttonStyle(PressStyle())
            }
        }
    }

    private func unequip(_ p: String) -> Bool {
        guard p.hasPrefix("slot:"), let n = Int(p.dropFirst(5)), let s = Slot(rawValue: n) else { return false }
        game.pro[keyPath: Progress.eqPath(s)] = nil
        if s == .weapon { game.pro.job = 0 }
        sel = nil
        return true
    }

    var content: some View {
        let list = game.pro.gear.filter { filter == 0 || $0.slot.rawValue == filter - 1 }.sorted { $0.score > $1.score }
        let job = Job(rawValue: game.pro.job) ?? .sword
        let s = game.pro.stats()
        return HStack(alignment: .top, spacing: 8) {
            slotColumn
            VStack(alignment: .leading, spacing: 6) {
                RText("攻撃力 \(Int(game.pro.power(job, s)))　HP \(Int(game.pro.maxHP(job, s)))　会心 \(fmt(5 + s[.crit]))%　会心威力 +\(fmt(50 + s[.critDmg]))%　属性：\(s.element.name)")
                    .font(.caption2).foregroundStyle(gold)
                ForEach(game.pro.setCounts.filter { $0.value >= 2 }.keys.sorted(), id: \.self) { t in
                    RText(setText(t, game.pro.setCounts[t] ?? 0))
                        .font(.system(size: 10, weight: .bold)).foregroundStyle(gold)
                }
                HStack {
                    Text(verbatim: filter == 0 ? "左の部位を押すと一覧を絞れます" : "\(Slot(rawValue: filter - 1)?.name ?? "")の一覧　左の枠へドラッグで装備、枠から一覧へドラッグで外す").font(.caption2.bold()).foregroundStyle(gold)
                    if filter != 0 { Button("全部位") { filter = 0 }.font(.caption2) }
                }
                HStack {
                    RText("所持 \(game.pro.gear.count)/150").font(.caption2)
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
                                .dragSource(dnd, payload: g.id.uuidString, axis: .horizontal) { gearCell(g, selected: true, equipped: false) }
                        }
                    }
                }
                artifactRow
            }.frame(maxWidth: .infinity)
            .dropZone(dnd, id: "list") { unequip($0) }
            detail.frame(width: 250)
        }
    }

    @ViewBuilder var detail: some View {
        if let id = sel, let g = game.pro.gear.first(where: { $0.id == id }) {
            let eq = game.pro.equipped(g.slot)
            let diff = g.baseValue - (eq?.baseValue ?? 0)
            ScrollView {
                VStack(alignment: .leading, spacing: 5) {
                    GearShowcase(g: g)
                    HStack(spacing: 4) {
                        chip("【\(g.rarityName)】", Color(g.uiColor).opacity(0.35))
                        chip("Tier \(g.tier + 1)")
                        if g.element != .plain { chip("属性 \(g.element.name)", g.element.ui.opacity(0.35)) }
                        if g.uid != nil { chip("ダンジョン限定", Color.pink.opacity(0.4)) }
                    }
                    HStack {
                        RText(g.mainText).font(.caption.bold())
                        if eq != nil && eq?.id != g.id {
                            RText(diff >= 0 ? "▲ +\(Int(diff))" : "▼ \(Int(diff))").font(.caption.bold()).foregroundStyle(diff >= 0 ? Color.green : Color.red)
                        }
                    }
                    if !game.pro.isEquipped(g) { CompareView(game: game, g: g) }
                    ForEach(g.affixes.indices, id: \.self) { i in
                        RText("・\(g.affixes[i].stat.name) +\(fmt(g.affixes[i].value))%").font(.caption2)
                    }
                    ForEach(g.skillList, id: \.self) { sk in
                        VStack(alignment: .leading, spacing: 0) {
                            RText("◆ \(sk.name)").font(.caption.bold()).foregroundStyle(Color.orange)
                            RText(sk.desc).font(.caption2).foregroundStyle(.secondary)
                        }
                    }
                    if let d = g.def { RText("「\(d.flavor)」").font(.caption2).italic().foregroundStyle(.pink) }
                    HStack {
                        Button(game.pro.isEquipped(g) ? "装備中" : "装備") { game.pro.equip(g) }.disabled(game.pro.isEquipped(g))
                        Button(g.locked ? "🔓解除" : "🔒ロック") { game.pro.toggleLock(g.id) }
                    }.buttonStyle(.borderedProminent).tint(gold).foregroundStyle(.black).font(.caption)
                    HStack {
                        RButton("売却 🪙\(g.sellPrice)") { game.pro.sellGear(g.id); sel = nil }
                        RButton("分解 🪙\(g.scrapGold)+\(Area.of(g.tier).ore.icon)\(g.scrapOre)") { game.pro.dismantle(g.id); sel = nil }
                    }.buttonStyle(.bordered).font(.caption2).disabled(game.pro.isEquipped(g) || g.locked)
                }
            }.card(Color.black.opacity(0.35))
        } else {
            RText("装備をタップして詳細を表示").font(.caption).foregroundStyle(.secondary).frame(maxWidth: .infinity, maxHeight: .infinity)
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
    @State var made: Gear?
    @State var sel: UUID?

    var body: some View {
        VStack(spacing: 6) {
            Picker("", selection: $mode) { RText("制作").tag(0); RText("強化・錬成").tag(1) }.pickerStyle(.segmented)
            if mode == 0 { craft } else { tune }
            if mode == 1, let m = made { GearShowcase(g: m) }
                if mode == 1, !result.isEmpty { RText(result).font(.caption).foregroundStyle(gold) }
        }
    }

    var craft: some View { AnvilView(game: game) }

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
                    GearShowcase(g: g)
                    RText(g.mainText).font(.caption2)
                    RText(g.affixText).font(.caption2).foregroundStyle(.secondary)
                    RText(g.skillList.map { "◆" + $0.name }.joined(separator: " ")).font(.caption2).foregroundStyle(Color.orange)
                    Divider()
                    RButton(g.plus >= 10 ? "強化 最大" : "強化 +\(g.plus + 1)　\(ore.icon)\(ec.ore) 🪙\(ec.gold)") {
                        if game.pro.enhance(g.id) { result = "強化成功！" }
                    }.disabled(g.plus >= 10 || game.pro.gold < ec.gold || game.pro.count(ore) < ec.ore)
                    RButton("能力を再錬成　🪙\(ra.gold) 👁\(ra.souls)") {
                        if game.pro.rerollAffix(g.id) { result = "能力が再錬成された" }
                    }.disabled(g.rarity == 0 || g.uid != nil || game.pro.gold < ra.gold || game.pro.souls < ra.souls)
                    RButton("スキルを再抽選　🪙\(rs.gold) 👁\(rs.souls)") {
                        if game.pro.rerollSkill(g.id) { result = "スキルが変化した" }
                    }.disabled(Gear.skillCount(g.rarity) == 0 || g.uid != nil || game.pro.gold < rs.gold || game.pro.souls < rs.souls)
                    RButton("進化（レア度+1）　🪙\(asc.gold) 👁\(asc.souls) ✨\(asc.ess)") {
                        if game.pro.ascend(g.id) { result = "進化した！" }
                    }.disabled(g.rarity >= 4 || g.uid != nil || game.pro.gold < asc.gold || game.pro.souls < asc.souls || game.pro.count(.essence) < asc.ess)
                    RText("👁魂片は精鋭・守護者・同じ激レア装備の重複から入手。激レア装備は強化のみ可能。").font(.system(size: 9)).foregroundStyle(.secondary)
                }.buttonStyle(.bordered).font(.caption2)
            }.card(Color.black.opacity(0.35))
        } else {
            RText("強化・再錬成する装備を選択").font(.caption).foregroundStyle(.secondary).frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

// MARK: - 商人

struct ShopView: View {
    @ObservedObject var game: Game
    @State var mode = 0

    var body: some View {
        VStack(spacing: 6) {
            Picker("", selection: $mode) { RText("購入").tag(0); RText("素材を売る").tag(1); RText("装備を売る").tag(2) }.pickerStyle(.segmented)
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
                RText("🧪 回復薬（所持 \(game.pro.potions)）").font(.caption.bold())
                Spacer()
                RButton("買う 🪙\(game.pro.potionPrice)") { game.pro.buyPotion() }.buttonStyle(.bordered).disabled(game.pro.gold < game.pro.potionPrice)
            }.card()
            HStack {
                head("本日の品揃え")
                RButton("入れ替え 🪙150") {
                    if game.pro.gold >= 150 { game.pro.gold -= 150; game.pro.rollShop() }
                }.buttonStyle(.bordered).font(.caption2).disabled(game.pro.gold < 150)
            }
            ForEach(game.pro.shop) { g in
                HStack(alignment: .top) {
                    gearCell(g, selected: false, equipped: false)
                    VStack(alignment: .leading, spacing: 1) {
                        RText("\(g.name)【\(g.rarityName)】").font(.caption.bold()).foregroundStyle(g.color)
                        RText("\(g.mainText)　T\(g.tier + 1)").font(.caption2)
                        RText(g.affixText).font(.system(size: 9)).foregroundStyle(.secondary)
                        RText(g.skillList.map { "◆\($0.name)：\($0.desc)" }.joined(separator: "\n")).font(.system(size: 9)).foregroundStyle(Color.orange)
                    }
                    Spacer()
                    RButton("🪙\(g.buyPrice)") { game.pro.buyGear(g.id) }.buttonStyle(.borderedProminent).tint(gold).foregroundStyle(.black)
                        .font(.caption).disabled(game.pro.gold < g.buyPrice)
                }.card()
            }
            Text("素材は商人では買えません。ダンジョンで集めましょう").font(.caption).foregroundStyle(.secondary)
        }
    }

    var sellMats: some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach([1, 2], id: \.self) { q in
                ForEach(Mat.allCases.filter { game.pro.count($0, grade: q) > 0 }, id: \.self) { m in
                    HStack {
                        RText("\(m.icon) \(gradeName(q))\(m.name) ×\(game.pro.count(m, grade: q))　（1個 🪙\(m.value * (q == 2 ? 8 : 3))）").font(.caption).foregroundStyle(gradeColor(q))
                        Spacer()
                        Button("×1") { game.pro.sellMat(m, grade: q) }.buttonStyle(.bordered)
                    }
                }
            }
            ForEach(Mat.allCases, id: \.self) { m in
                let n = game.pro.count(m)
                HStack {
                    RText("\(m.icon) \(m.name) ×\(n)　（1個 🪙\(m.value)）").font(.caption)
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
            RText("装備中・ロック中のものは売れません").font(.caption2).foregroundStyle(.secondary)
            ForEach(list) { g in
                HStack {
                    gearCell(g, selected: false, equipped: false)
                    VStack(alignment: .leading, spacing: 0) {
                        RText("\(g.name)+\(g.plus)【\(g.rarityName)】").font(.caption).foregroundStyle(g.color)
                        RText(g.mainText).font(.caption2).foregroundStyle(.secondary)
                    }
                    Spacer()
                    RButton("売る 🪙\(g.sellPrice)") { game.pro.sellGear(g.id) }.buttonStyle(.bordered).font(.caption2)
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
                    RText("能力ポイント 残り \(game.pro.points)").font(.headline).foregroundStyle(gold)
                    Spacer()
                    RButton("リセット 🪙\(game.pro.resetCost)") { game.pro.resetPerks() }
                        .buttonStyle(.bordered).font(.caption).disabled(game.pro.gold < game.pro.resetCost)
                }
                ForEach(Perk.all) { p in
                    let l = game.pro.perkLevel(p.id)
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            RText("\(p.name)　Lv \(l)/\(p.max)").font(.callout.bold())
                            ProgressView(value: Double(l), total: Double(p.max)).tint(gold)
                            RText(p.desc).font(.caption2).foregroundStyle(.secondary)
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
            Picker("", selection: $mode) { RText("モンスター").tag(0); RText("激レア装備").tag(1); RText("記録").tag(2) }.pickerStyle(.segmented)
            ScrollView {
                VStack(alignment: .leading, spacing: 6) {
                    if mode == 0 { monsters } else if mode == 1 { uniques } else { records }
                }
            }
        }
    }

    var monsters: some View {
        VStack(alignment: .leading, spacing: 6) {
            RText("討伐数に応じて、その敵への与ダメージが +3% / 10・50・150体ごとに上昇する。").font(.caption2).foregroundStyle(.secondary)
            ForEach(Kind.listed, id: \.self) { k in
                let n = game.pro.kills[k.rawValue] ?? 0
                HStack(spacing: 8) {
                    codexIconView(n == 0 ? .unknownEnemy : (k.isBoss ? .boss : .enemy)).frame(width: 44, height: 44)
                VStack(alignment: .leading, spacing: 2) {
                    RText(n == 0 ? "???" : "\(k.name)　討伐 \(n)　最大到達Lv \(game.pro.maxLv[k.rawValue] ?? 0)　ランク \(game.pro.rank(k))/3（与ダメ+\(game.pro.rank(k) * 3)%）").font(.callout.bold())
                    if n > 0 {
                        RText("弱点：\(k.frail.name)（エリアにより変化）　ドロップ：\(k.drop.map { "\($0.icon)\($0.name)" } ?? "なし")").font(.caption2)
                        RText(k.info).font(.caption2).foregroundStyle(.secondary)
                    }
                }
                }.frame(maxWidth: .infinity, alignment: .leading).card()
            }
        }
    }

    var uniques: some View {
        VStack(alignment: .leading, spacing: 6) {
            RText("収集 \(game.pro.uniques.count)/\(UniqueDef.all.count)　守護者は10回外すと次で確定（現在 \(game.pro.pity)/9）。周回数が上がるほど出やすい（+50%/周）。").font(.caption2).foregroundStyle(.pink)
            ForEach(UniqueDef.all, id: \.id) { d in
                let have = game.pro.uniques.contains(d.id)
                HStack(spacing: 8) {
                    codexIconView(have ? .equipment : .unknownItem).frame(width: 44, height: 44)
                VStack(alignment: .leading, spacing: 2) {
                    RText(have ? "★ \(d.name)（\(d.slot.name)）" : "？？？（\(d.slot.name)）").font(.callout.bold()).foregroundStyle(have ? Color.pink : Color.gray)
                    RText("入手：\(d.sourceText)").font(.caption2)
                    if have {
                        RText(d.skills.map { "◆\($0.name)" }.joined(separator: " ") + "　" + d.affixes.map { "\($0.stat.name)+\(Int($0.value))%" }.joined(separator: " ")).font(.caption2).foregroundStyle(Color.orange)
                        RText("「\(d.flavor)」").font(.caption2).italic().foregroundStyle(.secondary)
                    }
                }
                }.frame(maxWidth: .infinity, alignment: .leading).card(have ? Color.pink.opacity(0.12) : Color.white.opacity(0.05))
            }
        }
    }

    var records: some View {
        let p = game.pro
        return VStack(alignment: .leading, spacing: 4) {
            RText("出撃回数 \(p.runs)　クリア回数 \(p.clears)　解放済み \(p.depth + 1)周目").font(.caption)
            RText("最高DPS \(p.bestDPS)　謎解き成功 \(p.puzzles)回").font(.caption)
            RText("対戦 \(p.pvpWins)勝 \(p.pvpLosses)敗").font(.caption)
            RText("総討伐数 \(p.kills.values.reduce(0, +))").font(.caption)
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
                    RText("あなたの名前：\(net.myName)").font(.caption2).foregroundStyle(.secondary)
                    RText(net.status).font(.caption2).foregroundStyle(gold)
                    HStack {
                        Button("部屋を作る") { net.host() }.disabled(net.hosting)
                        Button("部屋を探す") { net.search() }.disabled(net.browsing)
                        Button("切断") { net.stop() }
                    }.buttonStyle(.bordered).font(.caption)
                    if net.browsing {
                        ForEach(net.found, id: \.self) { p in
                            HStack {
                                RText("📡 \(p.displayName)").font(.caption)
                                Spacer()
                                Button("接続") { net.invite(p) }.buttonStyle(.borderedProminent).tint(gold).foregroundStyle(.black).font(.caption)
                            }.card()
                        }
                        if net.found.isEmpty { RText("探しています…相手が「部屋を作る」を押すと表示されます").font(.caption2).foregroundStyle(.secondary) }
                    }
                    ForEach(net.connected, id: \.self) { p in RText("🟢 接続中：\(p.displayName)").font(.caption.bold()) }
                    head("対戦")
                    Toggle("同条件で戦う（装備・レベル無視）", isOn: $norm).font(.caption)
                    Button("対戦を申し込む") { game.challenge(norm: norm) }
                        .buttonStyle(.borderedProminent).tint(gold).foregroundStyle(.black).disabled(net.connected.isEmpty)
                    RText("戦績 \(game.pro.pvpWins)勝 \(game.pro.pvpLosses)敗　勝利で🪙100。\nオフにすると装備・スキル込みの本気バトル。").font(.caption2).foregroundStyle(.secondary)
                    RText("※初回は「ローカルネットワーク」の許可ダイアログで「許可」を押してください。").font(.system(size: 9)).foregroundStyle(.secondary)
                }
            }.frame(width: 250)
            ChatView(net: net).frame(maxWidth: .infinity)
        }.onAppear { name = net.myName }
    }
}

struct ChatView: View {
    @ObservedObject var net: Net
    @State var text = ""
    let stamps = ["いいね", "笑", "熱い", "勝負", "守れ", "無念", "祝", "感謝", "好き", "ひえっ", "うーん", "GG"]

    var body: some View {
        VStack(spacing: 4) {
            HStack {
                RText("💬 チャット").font(.callout.bold()).foregroundStyle(gold)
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
            if let t = net.typingFrom { RText("\(t) が入力中…").font(.caption2).foregroundStyle(.secondary).frame(maxWidth: .infinity, alignment: .leading) }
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
            RText(m.text).font(.caption2).foregroundStyle(.secondary).frame(maxWidth: .infinity)
        } else {
            VStack(alignment: m.mine ? .trailing : .leading, spacing: 1) {
                HStack(spacing: 4) {
                    if !m.mine { RText(m.from).font(.system(size: 10, weight: .bold)).foregroundStyle(Color.cyan) }
                    RText(m.date.formatted(date: .omitted, time: .shortened)).font(.system(size: 9)).foregroundStyle(.secondary)
                }
                RText(m.text)
                    .font(m.kind == 1 ? .system(size: 34) : .callout)
                    .padding(m.kind == 1 ? 2 : 8)
                    .background(m.kind == 1 ? Color.clear : (m.mine ? gold.opacity(0.35) : Color.white.opacity(0.12)), in: RoundedRectangle(cornerRadius: 10))
                if !m.reactions.isEmpty {
                    HStack(spacing: 3) {
                        ForEach(m.reactions.sorted { $0.key < $1.key }, id: \.key) { r in
                            RText("\(r.key)\(r.value)").font(.caption2).padding(.horizontal, 4).background(Color.white.opacity(0.15), in: Capsule())
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: m.mine ? .trailing : .leading)
            .contextMenu {
                ForEach(["いいね", "好き", "笑", "熱い", "おお"], id: \.self) { e in
                    Button(e) { net.react(m.id, e) }
                }
                Button("コピー") { UIPasteboard.general.string = m.text }
            }
        }
    }
}

// MARK: - 文字中の記号をドット絵アイコンにする

private let iconMap: [Unicode.Scalar: String] = {
    var d: [Unicode.Scalar: String] = [:]
    let base = ["🔥": "elem_fire", "✨": "menu_growth", "🗝": "key", "🧪": "potion", "💬": "chat", "⚔": "menu_sortie", "🩸": "blood",
                "🛒": "menu_shop", "🪙": "gold", "🎒": "menu_equipment", "🔨": "menu_smith", "📖": "menu_book", "📡": "menu_net",
                "👁": "soul", "🔒": "lock", "🔓": "unlock", "★": "star", "⭐": "star", "💎": "gem", "💀": "area_grave", "⚠": "warning",
                "👹": "room_boss", "🎁": "room_treasure", "⛏": "room_mine", "⛲": "room_spring", "🧩": "room_puzzle", "💧": "mat_slime", "🟢": "mat_slime"]
    for (k, v) in base { if let c = k.unicodeScalars.first { d[c] = v } }
    for m in Mat.allCases { if let c = m.icon.unicodeScalars.first { d[c] = m == .voidShard ? "mat_void" : "mat_\(m)" } }
    return d
}()

func RText(_ s: String) -> Text {
    var out = Text(verbatim: "")
    var buf = ""
    for ch in s {
        if let c = ch.unicodeScalars.first, let name = iconMap[c], let src = IconUIImage(name) {
            let img = UIGraphicsImageRenderer(size: CGSize(width: 16, height: 16)).image { r in
                r.cgContext.interpolationQuality = .none
                src.draw(in: CGRect(x: 0, y: 0, width: 16, height: 16))
            }
            out = out + Text(verbatim: buf) + Text(Image(uiImage: img)).baselineOffset(-3)
            buf = ""
        } else { buf.append(ch) }
    }
    return out + Text(verbatim: buf)
}

func RButton(_ s: String, action: @escaping () -> Void) -> Button<Text> {
    Button(action: action) { RText(s) }
}

struct GearShowcase: View {
    let g: Gear
    var body: some View {
        HStack(spacing: 10) {
            GearIconImage(gearIconName(uid: g.uid, slot: g.slot.rawValue, tier: g.tier, element: g.element.rawValue), 96)
                .padding(8)
                .background(RadialGradient(colors: [g.color.opacity(0.65), Color.black.opacity(0.6)], center: .center, startRadius: 4, endRadius: 75), in: RoundedRectangle(cornerRadius: 8))
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(g.color, lineWidth: 2))
                .shadow(color: g.color.opacity(0.8), radius: g.rarity >= 3 ? 14 : 4)
            VStack(alignment: .leading, spacing: 3) {
                Text(verbatim: g.name + (g.plus > 0 ? " +\(g.plus)" : "")).font(.system(size: 17, weight: .black, design: .serif)).foregroundStyle(g.color)
                Text(verbatim: "\(g.rarityName)　\(g.slot.name)" + (g.slot == .weapon ? "［\(g.typeTag)］" : "")).font(.caption.bold())
                Text(verbatim: g.ivText).font(.caption.bold()).foregroundStyle(g.ivValue >= 80 ? Color.yellow : Color.white)
                if g.uid != nil { Text(verbatim: "ダンジョン限定").font(.caption2.bold()).foregroundStyle(.pink) }
            }
        }
    }
}

struct SoundToggle: View {
    @State var muted = Sound.shared.muted
    var body: some View {
        Button { muted.toggle(); Sound.shared.muted = muted } label: {
            Text(verbatim: muted ? "音 OFF" : "音 ON").font(.caption.bold()).padding(.horizontal, 8).padding(.vertical, 3)
                .overlay(RoundedRectangle(cornerRadius: 5).stroke(gold, lineWidth: 1))
        }.foregroundStyle(gold)
    }
}

// MARK: - 装飾フレームの体力バー（減った分は白く残ってから縮む）

struct FrameBar: View {
    let asset: HPBarAsset
    let width: CGFloat
    let frac: CGFloat
    let color: Color
    var shield: CGFloat = 0
    let text: String
    @State private var ghost: CGFloat = 1

    private func clamp(_ v: CGFloat) -> CGFloat { max(0, min(1, v)) }

    var body: some View {
        let k = width / asset.imageSize.width
        let g = asset.groove
        let w = g.width * k, h = g.height * k
        ZStack(alignment: .topLeading) {
            ZStack(alignment: .leading) {
                Color.black.opacity(0.75)
                Color.white.frame(width: w * clamp(ghost))
                LinearGradient(colors: [color.opacity(0.75), color, color.opacity(0.55)], startPoint: .top, endPoint: .bottom)
                    .frame(width: w * clamp(frac)).animation(.easeOut(duration: 0.12), value: frac)
                Color.cyan.frame(width: w * clamp(shield), height: h * 0.3).offset(y: -h * 0.35)
            }.frame(width: w, height: h).offset(x: g.minX * k, y: g.minY * k)
            hpBarImage(asset).resizable().frame(width: width, height: asset.imageSize.height * k)
            Text(verbatim: text).font(.system(size: 12, weight: .black)).shadow(color: .black, radius: 1, x: 1, y: 1)
                .shadow(color: .black, radius: 1).frame(width: w, height: h).offset(x: g.minX * k, y: g.minY * k)
        }
        .frame(width: width, height: asset.imageSize.height * k, alignment: .topLeading)
        .onAppear { ghost = frac }
        .onChange(of: frac) { _, v in
            if v < ghost { withAnimation(.easeIn(duration: 0.45).delay(0.35)) { ghost = v } } else { ghost = v }
        }
    }
}

// MARK: - ドロップ情報カード

struct DropCard: View {
    let info: DropInfo
    var body: some View {
        HStack(spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 6).fill(Color.black.opacity(0.55))
                RoundedRectangle(cornerRadius: 6).stroke(info.color, lineWidth: 2)
                if info.iconSet == 0 { GearIconImage(info.icon, 44) } else if info.iconSet == 2, let k = ArtifactKind(rawValue: Int(info.icon) ?? 0) { artifactIconImage(k, size: 44) } else { IconImage(info.icon, 44) }
            }.frame(width: 52, height: 52)
            VStack(alignment: .leading, spacing: 1) {
                RText(info.name).font(.system(size: 13, weight: .black)).foregroundStyle(info.color).lineLimit(1).minimumScaleFactor(0.7)
                RText(info.sub).font(.system(size: 10, weight: .bold)).foregroundStyle(.white.opacity(0.9))
                if !info.detail.isEmpty {
                    RText(info.detail).font(.system(size: 9, weight: .semibold)).foregroundStyle(.white.opacity(0.75)).lineLimit(1).minimumScaleFactor(0.7)
                }
                if info.pickable {
                    RText("「拾う」ボタンで入手").font(.system(size: 10, weight: .black)).foregroundStyle(Color.yellow)
                } else {
                    RText("もっと近づこう").font(.system(size: 9, weight: .bold)).foregroundStyle(.white.opacity(0.55))
                }
            }
        }
        .padding(6)
        .frame(width: 250, alignment: .leading)
        .background(Color.black.opacity(0.62), in: RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(info.color.opacity(0.8), lineWidth: 1.5))
        .foregroundStyle(.white)
    }
}

// MARK: - タイトル画面

struct TitleView: View {
    let job: Job
    let look: HeroLook
    let start: () -> Void
    private let hasSave = UserDefaults.standard.object(forKey: Progress.key) != nil
    @State private var glow = false

    var body: some View {
        ZStack {
            HubSceneView(job: job, look: look).ignoresSafeArea()
            LinearGradient(colors: [.black.opacity(0.85), .clear, .black.opacity(0.9)], startPoint: .top, endPoint: .bottom).ignoresSafeArea()
            VStack(spacing: 6) {
                Text(verbatim: "RELIC KEEP").font(.system(size: 56, weight: .black, design: .serif)).kerning(6)
                    .foregroundStyle(LinearGradient(colors: [.white, .yellow, gold, .orange], startPoint: .top, endPoint: .bottom))
                    .shadow(color: .black, radius: 0, x: 3, y: 4).shadow(color: gold.opacity(glow ? 0.9 : 0.3), radius: glow ? 22 : 8)
                Text("遺宝の砦").font(.system(size: 16, weight: .bold, design: .serif)).foregroundStyle(gold)
                Spacer()
                Text(hasSave ? "つづきから" : "はじめる").font(.system(size: 22, weight: .black, design: .serif))
                    .padding(.horizontal, 48).padding(.vertical, 10)
                    .background(Color.black.opacity(0.6), in: RoundedRectangle(cornerRadius: 6))
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(gold, lineWidth: 2))
                Text("画面をタップ").font(.caption).opacity(glow ? 1 : 0.3)
            }.padding(.vertical, 24).foregroundStyle(.white)
        }
        .contentShape(Rectangle())
        .onTapGesture { Sound.shared.play(.button); start() }
        .onAppear {
            Sound.shared.bgm(-1)
            withAnimation(.easeInOut(duration: 1.2).repeatForever()) { glow = true }
        }
    }
}

// MARK: - 装備の性能比較

struct CompareView: View {
    @ObservedObject var game: Game
    let g: Gear
    var body: some View {
        let job = Job(rawValue: game.pro.job) ?? .sword
        var p = game.pro
        p.equip(g)
        let a = game.pro.stats(), b = p.stats()
        let rows: [(String, Float, Float)] = [
            ("攻撃力", game.pro.power(job, a), p.power(job, b)), ("HP", game.pro.maxHP(job, a), p.maxHP(job, b)),
            ("防御", a.flatDef, b.flatDef), ("会心", a[.crit], b[.crit]), ("会心威力", a[.critDmg], b[.critDmg])]
        return VStack(alignment: .leading, spacing: 2) {
            Text("装備すると").font(.caption2.bold()).foregroundStyle(gold)
            ForEach(rows.indices, id: \.self) { i in
                let r = rows[i]
                let d = Int(r.2) - Int(r.1)
                HStack {
                    Text(verbatim: r.0).frame(width: 60, alignment: .leading)
                    Text(verbatim: "\(Int(r.1)) → \(Int(r.2))")
                    Spacer()
                    Text(verbatim: d > 0 ? "▲\(d)" : d < 0 ? "▼\(-d)" : "―")
                        .foregroundStyle(d > 0 ? Color.green : d < 0 ? Color.red : Color.gray)
                }.font(.caption2.bold())
            }
        }.card()
    }
}

// MARK: - 鍛冶台

func matIcon(_ m: Mat) -> String { m == .voidShard ? "mat_void" : "mat_\(m)" }

struct AnvilView: View {
    @ObservedObject var game: Game
    @State private var sl = Slot.weapon
    @State private var tier = 0
    @State private var element = 0
    @State private var fine = false
    @State private var grade = 0
    @State private var useCore = false
    @State private var wt = 0
    @State private var placed: Set<Int> = []
    @State private var swing = false
    @State private var forging = false
    @State private var made: Gear?

    private var el: Element { sl == .weapon ? (Element(rawValue: element) ?? .plain) : .plain }
    private var recipe: Recipe { Progress.recipe(sl, min(tier, game.pro.tierMax), el, fine: fine) }

    @StateObject private var dnd = DnD()
    var body: some View { content.dndRoot(dnd).padding(8).pixelFrameBackground(.panel) }

    private var content: some View {
        let r = recipe
        let ready = placed.count == r.mats.count && game.pro.canCraft(r, tier: min(tier, game.pro.tierMax), grade: grade, core: useCore)
        return ZStack {
            HStack(alignment: .top, spacing: 8) {
                ScrollView {
                    VStack(spacing: 4) {
                        ForEach(Slot.allCases, id: \.self) { s in recipeRow(s) }
                    }
                }.frame(width: 190)
                VStack(spacing: 6) {
                    HStack {
                        Picker("", selection: $tier) {
                            ForEach(0...game.pro.tierMax, id: \.self) { i in Text(verbatim: "T\(i + 1)").tag(i) }
                        }.pickerStyle(.segmented)
                        if sl == .weapon {
                            Picker("属性", selection: $element) { ForEach(Element.allCases, id: \.self) { e in Text(verbatim: e.name).tag(e.rawValue) } }
                        }
                        Toggle("上質", isOn: $fine).toggleStyle(.button).font(.caption)
                    }
                    if sl == .weapon { Picker("武器種", selection: $wt) { ForEach(0..<4, id: \.self) { Text(verbatim: ["剣", "弓", "杖", "聖具"][$0]).tag($0) } }.pickerStyle(.segmented) }
                    HStack {
                        Picker("", selection: $grade) { ForEach(0..<3, id: \.self) { q in Text(verbatim: ["標準素材", "上質素材", "極上素材"][q]).tag(q) } }.pickerStyle(.segmented)
                        Toggle("王核×\(game.pro.coreCount(min(tier, game.pro.tierMax)))", isOn: $useCore).toggleStyle(.button).font(.caption).tint(.pink)
                    }
                    Text(verbatim: useCore ? "\(coreName(min(tier, game.pro.tierMax)))：伝説級確定・性能1.2倍・個体値70以上" : ["個体値0〜100", "レア度+1・個体値30以上", "レア度+2・個体値60以上"][grade])
                        .font(.caption2.bold()).foregroundStyle(useCore ? Color.pink : gradeColor(grade))
                    bench(r)
                    HStack {
                        RText("🪙 \(r.gold)（所持 \(game.pro.gold)）").font(.caption.bold())
                            .foregroundStyle(game.pro.gold >= r.gold ? Color.green : Color.red)
                        Spacer()
                        Button("決定：打つ") { forge() }.buttonStyle(.borderedProminent).tint(gold).foregroundStyle(.black).disabled(!ready || forging)
                    }
                    Text("素材（長押しで鍛冶台へドラッグ。タップでも置けます）").font(.caption2).foregroundStyle(.secondary)
                    tray(r)
                    HStack {
                        RText("💧粘液×2 + 🪙20 → 🧪1個（所持 \(game.pro.potions)）").font(.caption2)
                        Button("調合") { game.pro.brew() }.buttonStyle(.bordered).disabled(game.pro.gold < 20 || game.pro.count(.slime) < 2)
                    }
                }
            }
            if let g = made {
                Color.black.opacity(0.8)
                VStack(spacing: 10) {
                    Text("完 成").font(.system(size: 30, weight: .black, design: .serif)).foregroundStyle(gold)
                    GearShowcase(g: g)
                    RText("\(g.mainText)　\(g.affixText)").font(.callout.bold())
                    RText(g.skillList.map { "◆" + $0.name }.joined(separator: " ")).font(.caption).foregroundStyle(.orange)
                    Button("受け取る") { made = nil }.buttonStyle(.borderedProminent).tint(gold).foregroundStyle(.black)
                }.transition(.scale)
            }
        }
        .onChange(of: tier) { _, _ in placed = [] }
        .onChange(of: element) { _, _ in placed = [] }
        .onChange(of: fine) { _, _ in placed = [] }
        .onChange(of: grade) { _, _ in placed = [] }
    }

    private func recipeRow(_ s: Slot) -> some View {
        let t = min(tier, game.pro.tierMax)
        let e = s == .weapon ? (Element(rawValue: element) ?? .plain) : .plain
        let r = Progress.recipe(s, t, e, fine: fine)
        let ok = game.pro.canCraft(r, tier: t, grade: grade, core: useCore)
        return Button { sl = s; placed = [] } label: {
            HStack(spacing: 6) {
                GearIconImage(gearIconName(uid: nil, slot: s.rawValue, tier: t, element: e.rawValue), 34)
                VStack(alignment: .leading, spacing: 0) {
                    Text(verbatim: Gear.bases[s.rawValue][t]).font(.caption.bold()).lineLimit(1)
                    Text(ok ? "制作できる" : "素材不足").font(.system(size: 9, weight: .bold)).foregroundStyle(ok ? Color.green : Color.gray)
                }
                Spacer(minLength: 0)
            }.card(sl == s ? gold.opacity(0.35) : Color.white.opacity(0.07))
        }.buttonStyle(PressStyle()).foregroundStyle(.white)
    }

    private func bench(_ r: Recipe) -> some View {
        ZStack(alignment: .topTrailing) {
            HStack(spacing: 8) {
                ForEach(r.mats.indices, id: \.self) { i in
                    let m = r.mats[i]
                    let have = game.pro.count(m.0, grade: grade)
                    VStack(spacing: 2) {
                        IconImage(matIcon(m.0), 40).saturation(placed.contains(i) ? 1 : 0).opacity(placed.contains(i) ? 1 : 0.35)
                        Text(verbatim: m.0.name).font(.system(size: 9)).lineLimit(1)
                        Text(verbatim: have >= m.1 ? "\(have)/\(m.1)" : "あと\(m.1 - have)").font(.caption2.bold())
                            .foregroundStyle(have >= m.1 ? Color.green : Color.red)
                    }.frame(minWidth: 52).padding(4)
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(placed.contains(i) ? gold : Color.gray, style: StrokeStyle(lineWidth: 2, dash: placed.contains(i) ? [] : [4])))
                }
            }.frame(maxWidth: .infinity, minHeight: 96)
            IconImage("menu_smith", 46)
                .rotationEffect(.degrees(swing ? 45 : -50), anchor: .bottomLeading)
                .opacity(forging ? 1 : 0.4)
        }
        .padding(10)
        .background(alignment: .bottom) { IconImage("menu_smith", 70).opacity(0.18).offset(y: 6) }
        .pixelFrameBackground(.panel)
        .overlay(alignment: .bottom) {
            Rectangle().fill(LinearGradient(colors: [.clear, (forging ? Color.orange : Color.red).opacity(forging && swing ? 0.8 : 0.35)], startPoint: .top, endPoint: .bottom))
                .frame(height: 16).padding(.horizontal, 8).allowsHitTesting(false)
        }
        .dropZone(dnd, id: "bench") { place($0) }
    }

    private func tray(_ r: Recipe) -> some View {
        ScrollView(.horizontal) {
            HStack(spacing: 6) {
                ForEach(Mat.allCases.filter { game.pro.count($0, grade: grade) > 0 }, id: \.self) { m in
                    let need = r.mats.contains { $0.0 == m }
                    VStack(spacing: 1) {
                        IconImage(matIcon(m), 34)
                        Text(verbatim: "×\(game.pro.count(m, grade: grade))").foregroundStyle(gradeColor(grade)).font(.caption2.bold())
                    }
                    .card(need ? gold.opacity(0.3) : Color.white.opacity(0.05))
                    .opacity(need ? 1 : 0.45)
                    .dragSource(dnd, payload: "\(m)", axis: .vertical) { IconImage(matIcon(m), 48) }
                    .onTapGesture { _ = place("\(m)") }
                }
            }
        }
    }

    private func place(_ id: String) -> Bool {
        let r = recipe
        guard !forging, let i = r.mats.firstIndex(where: { "\($0.0)" == id }), game.pro.count(r.mats[i].0, grade: grade) >= r.mats[i].1 else { return false }
        placed.insert(i)
        Sound.shared.play(.button)
        return true
    }

    private func forge() {
        forging = true
        Task { @MainActor in
            for _ in 0..<3 {
                withAnimation(.easeIn(duration: 0.14)) { swing = true }
                try? await Task.sleep(nanoseconds: 150_000_000)
                Sound.shared.play(.hit)
                try? await Task.sleep(nanoseconds: 100_000_000)
                withAnimation(.easeOut(duration: 0.22)) { swing = false }
                try? await Task.sleep(nanoseconds: 250_000_000)
            }
            let g = game.pro.craft(sl, min(tier, game.pro.tierMax), el, fine: fine, grade: grade, core: useCore, wtype: wt)
            forging = false
            placed = []
            if g != nil { Sound.shared.play(.level) }
            withAnimation(.spring()) { made = g }
        }
    }
}

// MARK: - 入手表示

struct GotStack: View {
    let items: [GotItem]
    var body: some View {
        VStack(spacing: 6) {
            ForEach(items.suffix(3)) { g in
                HStack(spacing: 10) {
                    if g.gear { GearIconImage(g.icon, g.rare ? 64 : 48) } else { IconImage(g.icon, 40) }
                    VStack(alignment: .leading, spacing: 0) {
                        Text(verbatim: g.sub + " を入手").font(.caption2.bold()).foregroundStyle(gold)
                        Text(verbatim: g.name + (g.n > 1 ? " ×\(g.n)" : "")).font(.system(size: g.rare ? 22 : 18, weight: .black)).foregroundStyle(g.color)
                    }
                }
                .padding(.horizontal, 14).padding(.vertical, 6)
                .background(Color.black.opacity(0.8), in: RoundedRectangle(cornerRadius: 8))
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(g.color, lineWidth: g.rare ? 3 : 1))
                .shadow(color: g.color, radius: g.rare ? 14 : 0)
                .transition(.scale.combined(with: .opacity))
            }
        }
        .animation(.spring(duration: 0.3), value: items.map { "\($0.id)\($0.n)" })
        .allowsHitTesting(false)
    }
}

// MARK: - 長押し不要のドラッグ&ドロップ

@MainActor final class DnD: ObservableObject {
    @Published var icon: AnyView?
    @Published var loc = CGPoint.zero
    var payload: String?
    var frames: [String: CGRect] = [:]
    var handlers: [String: (String) -> Bool] = [:]
    func begin(_ p: String, _ v: AnyView) { guard !p.isEmpty else { return }; payload = p; icon = v }
    func end() {
        defer { payload = nil; icon = nil }
        guard let p = payload else { return }
        for (id, r) in frames where r.contains(loc) { if handlers[id]?(p) == true { Sound.shared.play(.button); return } }
    }
}

struct DropFrames: PreferenceKey {
    static let defaultValue: [String: CGRect] = [:]
    static func reduce(value: inout [String: CGRect], nextValue: () -> [String: CGRect]) { value.merge(nextValue()) { $1 } }
}

/// 最初の動きが axis の向きならドラッグ開始。直交方向ならスクロールに任せる
struct DragSource<P: View>: ViewModifier {
    @ObservedObject var dnd: DnD
    let payload: String
    let axis: Axis
    let preview: () -> P
    @State private var mode = 0
    func body(content: Content) -> some View {
        content.simultaneousGesture(DragGesture(minimumDistance: 8, coordinateSpace: .global)
            .onChanged { v in
                if mode == 0 {
                    let horizontal = abs(v.translation.width) > abs(v.translation.height)
                    mode = horizontal == (axis == .horizontal) ? 1 : 2
                    if mode == 1 { dnd.begin(payload, AnyView(preview())) }
                }
                if mode == 1 { dnd.loc = v.location }
            }
            .onEnded { _ in if mode == 1 { dnd.end() }; mode = 0 })
    }
}

extension View {
    func dragSource<P: View>(_ dnd: DnD, payload: String, axis: Axis, @ViewBuilder preview: @escaping () -> P) -> some View {
        modifier(DragSource(dnd: dnd, payload: payload, axis: axis, preview: preview))
    }
    func dropZone(_ dnd: DnD, id: String, _ handler: @escaping (String) -> Bool) -> some View {
        background(GeometryReader { g in Color.clear.preference(key: DropFrames.self, value: [id: g.frame(in: .global)]) })
            .onAppear { dnd.handlers[id] = handler }
    }
    func dndRoot(_ dnd: DnD) -> some View {
        onPreferenceChange(DropFrames.self) { dnd.frames = $0 }
            .overlay {
                GeometryReader { g in
                    if let ic = dnd.icon {
                        ic.frame(width: 56, height: 56).opacity(0.9).allowsHitTesting(false)
                            .position(x: dnd.loc.x - g.frame(in: .global).minX, y: dnd.loc.y - g.frame(in: .global).minY)
                    }
                }
            }
    }
}
