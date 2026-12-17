# Relic Keep ドット絵アイコン素材

Museが自作したドット絵アイコン64点。32x32で描画し透過PNG 128x128（最近傍拡大）にしたもの。絵文字アイコンを全部これに置き換えること。

## 対応表（ファイル名 用途）

### 素材 Mat (RPG.swift)
mat_ore 鉄鉱石 / mat_crystal 氷晶石 / mat_magma 溶岩石 / mat_bog 沼鉄 / mat_volt 雷晶 / mat_grave 呪骨 / mat_void 虚空片 / mat_slime 粘液 / mat_feather 矢羽根 / mat_fang 魔獣の牙 / mat_wing 蝙蝠の翼 / mat_plate 骸骨の鎧片 / mat_web 蜘蛛糸 / mat_powder 火薬 / mat_ecto 霊気 / mat_rune ルーン片 / mat_core 魔核 / mat_essence 守護者の精髄

### 部屋 RoomType
room_battle 戦闘 / room_elite 精鋭 / room_treasure 宝物庫 / room_mine 鉱脈 / room_spring 癒しの泉 / room_altar 血の祭壇 / room_shop 放浪商人 / room_puzzle 謎の間 / room_boss 守護者の間

### 装備スロット Slot
slot_weapon 武器 / slot_armor 防具 / slot_charm 護符

### 職業 Job
job_sword 剣士 / job_bow 弓使い / job_mage 魔法使い / job_priest 僧侶

### 属性 Element
elem_plain 無 / elem_fire 火 / elem_ice 氷 / elem_bolt 雷

### エリア Area (all順)
area_mine 古の坑道 / area_ice 氷結窟 / area_lava 溶岩洞 / area_swamp 毒の沼地 / area_tower 雷鳴の塔 / area_grave 亡者の墓所 / area_void 虚空の深淵

### メニュータブ
menu_sortie 出撃 / menu_equipment 装備 / menu_smith 鍛冶 / menu_shop 商人 / menu_growth 成長 / menu_book 図鑑 / menu_net 通信

### その他
gold ゴールド(🪙) / soul 魂片(👁) / potion 回復薬(🧪) / key 近道の鍵(🗝) / lock ロック(🔒) / unlock 解除(🔓) / chat チャット(💬) / gem 激レア入手(💎) / star レベルアップ(⭐) / heart HP(❤) / warning 警告(⚠) / blood 血(🩸)

## Swiftへの組み込み方法（必須）
- PNGファイル合計 44,664 bytes（約43KB）。ビルドはGitHub ActionsでSources/*.swiftのみpushする運用のため、画像ファイルは置けない。
- 同梱の `Icons.swift` に全アイコンがbase64文字列として埋め込み済み。これをSources/に追加し、絵文字Text表示を全部置き換えること。
- 使い方: `IconImage("mat_ore")` → SwiftUI Image（.interpolation(.none) でドット感を保つ）。`IconUIImage("mat_ore")` → UIImage（SceneKitのスプライト等用）。
- Mat.icon / RoomType.icon / Slot.icon は絵文字Stringを返す現行実装を、アイコン名String（例: "mat_ore"）を返す形に変え、表示側でIconImageを使うこと。文字列に埋め込まれている絵文字（🪙👁🧪等）も、TextとIconImageを並べる形に分解すること。
- アイコンは暗い背景前提（輪郭線あり）。明るい背景でも輪郭で判別可能。
- チャットのスタンプ絵文字（👍😂等）はユーザーが送る文字なので置き換え不要。

## 武器・装備アイコン（追加57点、合計121点）

ユーザーの要望「もっとかっこいい装備や武器が欲しいというモチベにつながるので、名前に応じた見た目でしっかり作ってほしい」に対応。装備一覧・詳細・ドロップ演出・図鑑では、スロット共通アイコンではなく必ずこの装備個別アイコンを使うこと。激レアは発光・粒子付きで特に派手に描いてある。

### 激レア15種（UniqueDef.id そのままがファイル名）
u_pick 坑夫の黄金つるはし / u_warden 巨像の砕拳剣（石の大剣・核の発光） / u_sage 賢者の古環（紫玉の指輪） / u_queen 氷女王の涙刃（涙型の氷刃） / u_frost 凍土の外套（氷の外套） / u_lord 溶岩公の炎刃（溶岩の亀裂＋炎） / u_hearth 竈の守護鎧（竈色の鎧・炎の紋章） / u_brood 女王蜘蛛の毒牙（毒の滴る牙刀） / u_storm 雷帝の戦剣（雷の脈） / u_volt 雷晶の護符 / u_lich 死霊王の大鎌（髑髏付き） / u_shroud 亡者の外套（魂の燐光） / u_void 虚空の神剣（紫黒の宇宙柄） / u_compass 虚空の羅針盤 / u_crown 深淵王の宝冠

### 通常装備（Gear.bases のティア0〜6に対応、名前通りの見た目）
- 武器: `gear_weapon_{plain|fire|ice|bolt}_{tier}`（28点）。ティアで刃の形が変わる（0鉄の古刃=欠けた鈍い刃 / 1蒼晶の刃 / 2熔岩の大刃 / 3毒蛇の牙刀 / 4雷帝の戦剣 / 5亡者の鎌刃 / 6虚空の神剣）。属性接頭辞（烈火の/氷結の/雷鳴の）付きは属性色の粒子・発光が乗る版を使うこと。
- 防具: `gear_armor_{tier}`（7点。0鉄の鎧 / 1氷晶の鎧 / 2熔鋼の鎧 / 3毒沼の外套 / 4雷鳴の鎧 / 5墓守の甲冑 / 6虚空の纏い）
- 護符: `gear_charm_{tier}`（7点。0古びた護符 / 1霜の護符 / 2炎の護符 / 3蜘蛛糸の護符 / 4雷晶の護符 / 5呪骨の護符 / 6虚空の護符）
- レアリティ（並〜神話）はアイコンの後ろにレアリティ色の枠・発光を付けて表現すること（アイコン自体はティアで決まる）。

### 組み込み方法
- 同梱の `GearIcons.swift`（base64埋め込み、PNG合計55,813 bytes）をSources/に追加する。
- `GearIconImage(gearIconName(uid: gear.uid, slot: gear.slot.rawValue, tier: gear.tier, element: gear.element.rawValue), 48)` で表示。`GearIconUIImage(name)` はSceneKit用。
- 装備詳細では大きめ（64〜96px）に表示し、激レアは背景に放射光や粒子アニメを付けて「欲しい」と思わせる演出にすること。

## 新部位アイコン（追加32点、合計153点）

装備枠を頭から足まで（頭・胴・腕/手・脚・足＋武器＋護符）に増やすための追加分。胴 `gear_armor_{tier}` と同じティア系統（0鉄 / 1氷晶 / 2熔鋼 / 3毒沼 / 4雷鳴 / 5墓守 / 6虚空）の色・モチーフで揃えてあるので、同じティアで一式を揃えると見た目も一式になる。セットボーナス表示ではこの一式感を活かすこと。

- 頭: `gear_head_{tier}`（7点。鉄兜 / 氷晶の兜 / 熔鋼の角兜 / 毒沼のフード / 雷鳴の兜 / 髑髏兜 / 虚空の角冠兜）
- 腕: `gear_arms_{tier}`（7点。籠手一対。ティアで氷の鰭・溶岩の亀裂・毒の滴り・金の翼・骨の爪・虚空の鰭が付く）
- 脚: `gear_legs_{tier}`（7点。脚鎧一対、膝当てに系統の紋章）
- 足: `gear_feet_{tier}`（7点。ブーツ一対、ティアで翼・爪・鰭が付く）
- 空枠用シルエット: `slot_head` / `slot_arms` / `slot_legs` / `slot_feet`（単色。装備が無い枠に表示）

### 組み込み方法
- `GearIcons.swift` に追加分もbase64埋め込み済み（再生成スクリプト: `gen_parts_icons.py`）。
- 表示: `GearIconImage(gearPartIconName(part: "head", tier: gear.tier), 48)`。空枠は `GearIconImage(gearSlotIconName(part: "head"), 48)`。
- 装備画面では頭・胴・腕・脚・足・武器・護符の7枠を人体配置（頭が上、足が下）で並べ、空枠はシルエット表示にすること。
