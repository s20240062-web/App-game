# ExtraUI 素材（持ち物/拾うボタン・宝箱・弓矢）

金+ダーク地、controlui/hpbarsと統一。透明PNG、ドット絵（補間なしで拡大すること）。

| ファイル | サイズ | 用途 |
|---|---|---|
| btn_inventory.png | 128x128 | 持ち物ボタン（リュック） |
| btn_pickup.png | 128x128 | 拾うボタン（手＋宝石）。ドロップ/宝箱の近くでのみ表示 |
| chest_wood / chest_wood_open | 128x128 | 宝箱レア度0 木（閉/開） |
| chest_iron / chest_iron_open | 128x128 | 宝箱レア度1 鉄 |
| chest_gold / chest_gold_open | 128x128 | 宝箱レア度2 金 |
| chest_royal / chest_royal_open | 128x128 | 宝箱レア度3 宝石付き豪華版（王冠） |
| icon_arrows.png | 64x64 | 矢束アイコン（残数表示用） |

## Claude向け組み込み指示
- ExtraUI.swift を Sources/ に追加。`extraUIImageView(.inventory)` / `.pickup` / `.arrows`、`chestAsset(rarity:opened:)` で宝箱取得。補間なし設定済み。
- 持ち物ボタン: ダンジョン攻略中も表示し、押すと装備・武器を変更できる画面を開く（操作設定の配置対象にも含める）。
- 拾うボタン: ドロップ/宝箱の近くにいる時だけ表示し、押したら拾う/開ける（近づくだけでは拾わない）。
- 宝箱: レア度で見た目切替。開封時は閉→開の差し替え＋光/粒子エフェクト、レア度が高いほど派手に。中身はレア度相応に。
- 矢束: 弓の残弾表示の横に小さく表示（開始時10本、敵/宝箱から補給）。
