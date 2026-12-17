# 操作UI装飾素材

ドット絵（自作、Python+PIL）・透明PNG・nearest-neighbor x2拡大。
金＋ダーク地で体力バーフレーム（assets/hpbars/）と同じ世界観。

| ファイル | サイズ | 内容 |
|---|---|---|
| btn_attack.png | 128x128 | 攻撃ボタン。金の二重リング＋斜めの剣 |
| btn_attack_pressed.png | 128x128 | 攻撃ボタン押下時（中心が暖色に光る明るい版） |
| btn_dodge.png | 128x128 | 回避ボタン。青緑の翼＋風の渦 |
| btn_skill.png | 128x128 | 技ボタン。紫の魔法陣＋四芒星 |
| btn_element.png | 128x128 | 属性技ボタン。赤系の炎（色替えは hue 回転で可） |
| btn_potion.png | 128x128 | ポーションボタン。赤い薬瓶＋右下に残数バッジ（空欄） |
| btn_pause.png | 64x64 | ポーズ/メニューボタン（小） |
| joystick_base.png | 192x192 | ジョイスティック台座。方向刻み（三角）＋中央ソケット |
| joystick_knob.png | 96x96 | ジョイスティックのつまみ。球体＋金の輪＋赤い宝石 |

- contact_sheet.png は見本（ジョイスティックは組み立て例つき）。

## Claude向け組み込み指示
- `ControlUI.swift` を Sources/ に追加する（base64埋め込み済み、画像ファイル同梱不要）。
- 使い方: `controlUIImageView(.attack)`（SwiftUI Image、補間なし設定済み）。
  UIKit が要る場合は `controlUIImage(.attack)`。
  ケース: `.attack` `.attackPressed` `.dodge` `.skill` `.element` `.potion` `.pause`
  `.joystickBase` `.joystickKnob`
- 既存の円形ボタン描画（半透明の丸＋文字）をこの画像に置き換える。
  文字ラベル（攻撃/回避など）は画像の下か中央下に小さく重ねるか、アイコンだけでも可。
  当たり判定は今まで通り（見た目より少し大きくてよい）。
- 攻撃ボタンは押下中に `.attackPressed` へ差し替え＋軽く縮小すると押した感が出る。
  他ボタンも押下時に縮小＋明るく（brightness）で統一。
- ポーション残数は右下バッジの中央に数字を重ねる。
  バッジ中心は画像128px換算でおよそ (98, 98)、直径約44px。
  表示サイズに比例させて換算すること。残数0のときは全体をグレー/半透明に。
- ジョイスティックは `.joystickBase` を下、`.joystickKnob` を上に重ね、
  ノブ中心を入力ベクトル分だけずらす。フローティング式（触れた位置が中心）でも同じ。
  ノブの移動半径はベース表示半径の約45%まで。
- 属性技ボタンは属性ごとに色替えしてよい（火=そのまま、氷=青系、雷=黄系へ hue 回転等）。
- 設定画面でボタン位置・大きさ・透明度を変えられるようにする場合は、
  この画像ごと移動・拡縮・透明化すること。
