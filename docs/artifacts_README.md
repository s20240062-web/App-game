# アーティファクトアイコン素材

ドット絵23種、各128x128、透明PNG、金+ダーク地の円形枠（controluiと同世界観）。
生成: `gen_artifacts.py`（64x64描画→2倍nearest拡大）

## 一覧
| 番号 | ファイル | 名前 | ArtifactKind |
|---|---|---|---|
| 1 | artifact_01_spin_slash.png | 回転斬り | .spin_slash |
| 2 | artifact_02_ice_storm.png | 氷嵐 | .ice_storm |
| 3 | artifact_03_flame_pillar.png | 炎の柱 | .flame_pillar |
| 4 | artifact_04_lightning.png | 雷落とし | .lightning |
| 5 | artifact_05_healing_spring.png | 回復の泉 | .healing_spring |
| 6 | artifact_06_shield.png | シールド | .shield |
| 7 | artifact_07_vampire_fang.png | 吸血の牙 | .vampire_fang |
| 8 | artifact_08_shadow_clone.png | 影分身 | .shadow_clone |
| 10 | artifact_10_gravity_well.png | 重力井戸 | .gravity_well |
| 11 | artifact_11_poison_fog.png | 毒霧 | .poison_fog |
| 13 | artifact_13_meteor.png | 隕石 | .meteor |
| 14 | artifact_14_tornado.png | 竜巻 | .tornado |
| 16 | artifact_16_swift_boots.png | 加速ブーツ | .swift_boots |
| 18 | artifact_18_ice_wall.png | 氷の壁 | .ice_wall |
| 20 | artifact_20_berserker.png | 狂戦士 | .berserker |
| 21 | artifact_21_guardian_spirit.png | 守護精霊 | .guardian_spirit |
| 23 | artifact_23_mist_hide.png | 霧隠れ | .mist_hide |
| 25 | artifact_25_life_seed.png | 生命の種 | .life_seed |
| 26 | artifact_26_fortune.png | 金運のお守り | .fortune |
| 28 | artifact_28_giant.png | 巨大化 | .giant |
| 30 | artifact_30_warp.png | ワープ | .warp |
| 31 | artifact_31_ghost_mantle.png | 幽霊のマント | .ghost_mantle |
| 32 | artifact_32_guardian_talisman.png | 守護神のお札 | .guardian_talisman |

番号はユーザーの採用リスト番号（欠番は不採用）。

## Claude向け組み込み指示
- `ArtifactIcons.swift` を Sources/ に入れる（base64埋め込み、外部ファイル不要）。
- 表示: `artifactIconImage(.spin_slash, size: 64)`（SwiftUI）/ `artifactUIImage(.spin_slash)`（UIKit）。
- アーティファクト枠は3枠。既存の回転斬り・氷嵐ボタンはこのアイコンに差し替え、+1枠追加。
- クールダウン中はアイコンを暗く＋残り秒数の円形ゲージを重ねること。
- 個体値ランクで枠の光り方を変えると良い（高個体値ほど金色に発光）。
- 仕様詳細は feedback/artifacts_20261217.md 参照。
