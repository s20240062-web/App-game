import SwiftUI
#if canImport(UIKit)
import UIKit
import CoreImage
#endif

/// スキルツリー用アイコン30種（ドット絵、金＋ダーク地の円形枠、128x128、透明PNG埋め込み）
/// 1〜10 = 既存成長項目、11〜30 = ツリー分岐用追加。
/// 生成元: assets/skilltree/gen_skilltree.py（controlui の金枠と同世界観）
enum SkillBranch: String, CaseIterable {
    case core = "基礎"
    case weapon = "武器"
    case defense = "防御"
    case magic = "魔法"
    case element = "属性"
    case support = "支援"
    case fortune = "運"
}

enum SkillIconKind: Int, CaseIterable {

    case attack_up = 1  // 攻撃強化
    case vitality = 2  // 生命力
    case sharp_eye = 3  // 鋭い眼
    case crit_mastery = 4  // 会心の極み
    case element_mastery = 5  // 属性熟練
    case iron_wall = 6  // 鉄壁
    case multi_hit = 7  // 手数
    case swift_feet = 8  // 俊足
    case technique = 9  // 技の冴え
    case absorb = 10  // 吸収
    case sword_path = 11  // 剣の道
    case shield_path = 12  // 盾の道
    case bow_path = 13  // 弓の道
    case magic_path = 14  // 魔法の道
    case poison_path = 15  // 毒の道
    case flame_path = 16  // 炎の道
    case ice_path = 17  // 氷の道
    case lightning_path = 18  // 雷の道
    case heal_path = 19  // 回復の道
    case evasion = 20  // 回避
    case critical = 21  // クリティカル
    case vampirism = 22  // 吸血
    case fortune = 23  // 金運
    case material_luck = 24  // 素材運
    case potion_up = 25  // ポーション強化
    case artifact_cd = 26  // アーティファクトCD
    case movement = 27  // 移動
    case hp_regen = 28  // HP回復
    case armor_pierce = 29  // 防御貫通
    case boss_slayer = 30  // ボス特効
}

extension SkillIconKind {
    var displayName: String {
        switch self {
        case .attack_up: return "攻撃強化"
        case .vitality: return "生命力"
        case .sharp_eye: return "鋭い眼"
        case .crit_mastery: return "会心の極み"
        case .element_mastery: return "属性熟練"
        case .iron_wall: return "鉄壁"
        case .multi_hit: return "手数"
        case .swift_feet: return "俊足"
        case .technique: return "技の冴え"
        case .absorb: return "吸収"
        case .sword_path: return "剣の道"
        case .shield_path: return "盾の道"
        case .bow_path: return "弓の道"
        case .magic_path: return "魔法の道"
        case .poison_path: return "毒の道"
        case .flame_path: return "炎の道"
        case .ice_path: return "氷の道"
        case .lightning_path: return "雷の道"
        case .heal_path: return "回復の道"
        case .evasion: return "回避"
        case .critical: return "クリティカル"
        case .vampirism: return "吸血"
        case .fortune: return "金運"
        case .material_luck: return "素材運"
        case .potion_up: return "ポーション強化"
        case .artifact_cd: return "アーティファクトCD"
        case .movement: return "移動"
        case .hp_regen: return "HP回復"
        case .armor_pierce: return "防御貫通"
        case .boss_slayer: return "ボス特効"
        }
    }
    var branch: SkillBranch {
        switch self {
        case .attack_up: return .core
        case .vitality: return .core
        case .sharp_eye: return .core
        case .crit_mastery: return .core
        case .element_mastery: return .core
        case .iron_wall: return .core
        case .multi_hit: return .core
        case .swift_feet: return .core
        case .technique: return .core
        case .absorb: return .core
        case .sword_path: return .weapon
        case .shield_path: return .defense
        case .bow_path: return .weapon
        case .magic_path: return .magic
        case .poison_path: return .magic
        case .flame_path: return .element
        case .ice_path: return .element
        case .lightning_path: return .element
        case .heal_path: return .support
        case .evasion: return .defense
        case .critical: return .weapon
        case .vampirism: return .weapon
        case .fortune: return .fortune
        case .material_luck: return .fortune
        case .potion_up: return .support
        case .artifact_cd: return .support
        case .movement: return .support
        case .hp_regen: return .support
        case .armor_pierce: return .weapon
        case .boss_slayer: return .weapon
        }
    }
}

private let skillIconBase64: [SkillIconKind: String] = [
    .attack_up: (
        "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" 
    ),
    .vitality: (
        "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" 
    ),
    .sharp_eye: (
        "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" +
        "egAAAABJRU5ErkJggg==" 
    ),
    .crit_mastery: (
        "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" +
        "AAAAAElFTkSuQmCC" 
    ),
    .element_mastery: (
        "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" 
    ),
    .iron_wall: (
        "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" 
    ),
    .multi_hit: (
        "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" +
        "/P/HAAAAAElFTkSuQmCC" 
    ),
    .swift_feet: (
        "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" 
    ),
    .technique: (
        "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" +
        "RK5CYII=" 
    ),
    .absorb: (
        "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" 
    ),
    .sword_path: (
        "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" 
    ),
    .shield_path: (
        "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" 
    ),
    .bow_path: (
        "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" 
    ),
    .magic_path: (
        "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" +
        "AwAAAABJRU5ErkJggg==" 
    ),
    .poison_path: (
        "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" +
        "TkSuQmCC" 
    ),
    .flame_path: (
        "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" 
    ),
    .ice_path: (
        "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" 
    ),
    .lightning_path: (
        "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAYAAADDPmHLAAAILUlEQVR4nO2dT4iVVRjGn8IiKuouRFKm2sxCJETKRZqLwhYhLYKi" +
        "XIWERW0qSIJslpNBKFSbQoYhW2kUtIihhYILs41EtBAXs0lEY3IxRYVkYIuZx+t9575z/nznfPe7876/lXfm/pvP73ne57znnO8D" +
        "HMexy22j/gKleaB3942a7//b4j9r6pjdPuov4IyWsTubQwq/Mv9F1c/fOLlv1d+Pm0O4Axin82erVHxphf/96xkAwD0P72r0ejK5" +
        "e2bgcdcdwR3AOJ07O1MVLxUYQio99fWpdN0R3AGMM/KzMVbxTZV66MOvkp5/8L0XG32eRtccwR3AOK2ffaUVn6psjdmTfxZ5H8n8" +
        "qf2r/n7UjuAOYJzWzraQ8kOKDyn9g88/jfoeoU7egalPot4nxOHpt1b9vXSGUTmBO4Bxqp9lVH5qrZeKL12jSyk9FekMWkagI9R2" +
        "AncA41Q7uzTlh2q9rIWSXc+83Oh7Pb79sUavL4WWEbRsUMsJ3AGMU/ysSlW+pvimSiddUXwI6Qg8fjxutZzAHcA4xc4mqfwT2w8O" +
        "fd6z3+wBsFL5pRRPxkX5EukEH/c2AVh53Eo5gTuAcdY1fYPQOF8SUv5nR+M6erkcO3qs6vs3hf0J6QRcxzB/aunx5O6ZG0BzJ3AH" +
        "ME62A6Sm/bcXLw88Ll3z1yo8bhPHPwIAbNuxE0C/X9DUCdwBjJPsANq6fKn8ttL+WkXLAj//eBZA3wkI/19SncAdwDjZGSCU+uVs" +
        "niu/DrdkgazXuwMYJ9oBYlN/0zV6b7z2ZtbrxrXzF8vc6UsAgD1PTgDoZwH+/JWn7wMAzJ5EUhZwBzBOdgYIzetzjd6ssgZvrSu2" +
        "LegIdIJU3AGME3SA2F4/a3/s6lwnDal0PpakZgF3AOMkZ4DY1P/gI+/mfSMHQHhfgXSC3CzgDmAc1QFS5/lZ+zXln/n+SwDeEUxl" +
        "3V0bAAB7p68CAI5PxSk9Ngu4AxgnOgPkdvx4Bv93bQFA3wnGrQ+wH0cAAPfveRQAcGTuqSqfE6r9kqZZwB3AOCscoHTt37D+3+V/" +
        "9QAAly8tpn3DEUPlk7aUv2miBwBYuDr4PC0LaIoPZQF3AOM0XhVshRm808rnUPlt4Q5gnKADlJ7vJ6G0W7tfEBqFyNpfitSUXxt3" +
        "AONkZ4D49D9IqMZxlMB+gaSUM2hKvDD1EID+eP+PuZ+Kvj+JrfU8jgtX7xz4eWpnUMMdwDg3HSB1/F8LKqN37+DPz19YBKA7Q2mo" +
        "/M3TF5d/kle7t2zuAQAW/yrwpRqg9QPcAYwzNn0AKqkUdBQSqv2lP78ruAMYp3MOIGt/baTya8G/a9RZQOIOYJxoB4jtAGrj/64g" +
        "a79kZfrvBlo/oCnuAMbpXAaoRSj1a6zV9E/cAYwTdID+XbbKzAK2Tazyu1r7U5E7s95/ffXd1u4AxqmeAUJrANtaAZM63l/rtZ+4" +
        "AxgneUVQLlfOPjfweOPOb4u8r0ZovL9WCdV8iTuAcaplgFGt/08d72vpP9dBxi07uAMYJ9oBeC9dbU6Ae/8ui6VpFxd+BwBcX358" +
        "x/yrA7+XTtErpKDU1M/n51K7f1B6DoC4AxgnOwP8sHz1aolM+9eHPksfFXC+PHVdQG7Nzl0HkNo5jF0HEMpO3G1dCncA41TvBMqa" +
        "X5rcWb7SlE7/bfVN3AGMc9MBuE584+S+RvsDtDM19YxOzQJtKX9Utb8pvPeyXx/AGSA7A3AvGvem7Z0e/jz2BzRyZwPb7vVrys+t" +
        "/ZriQ30TeTznTl/L+nziDmAc1QG0WcBQR1AjN8WGsoDs4KXu5s3NDCHlx9b+pn2TprgDGKd6H6DUih/NCXJ78LG9/1qpX6N230Ti" +
        "DmAc9VryvF4A70olkRmAV6jklSskpXcM5c4VxPYLUlN/qvJD4/7Yms99/xra+J+4AxgnOwOkjgY4n13KCXJnDUPUVj7RslHIGb6e" +
        "3gIg/5pAEncA46gOwJrBu1NrWYCs7AwOzwKlkQrUri2Ui1R+W/v7tZofq/xQ7SfuAMbJzgC8c6V2ffrjU+sBrHSC0llAoik0d3Vw" +
        "W4rncZErfngcSanaT9wBjBN0gNgsEHtfO1LbCWLRlN/WnsXY1b6laz9xBzBOdgbYtmMngH4WkMSOCmo5Qe4Km64on7W/dM2XuAMY" +
        "J6pO3Io2RyCdQJ65obkCUsoJ6ACpVwSp7QC1lJ9a+4k7gHGyM8Dk7hkA4VHBE3uX7ifAfeujygRkXJTPa/2E9vtT+bm4Axgn2QFY" +
        "Y5gFiBwVXDq8CAA4cfggAGArlpr0c0gbHZBYR0hN/7WUHzu+l8rfem7pOJ3YPnjcftm+eksytfYTdwDjZJ01tyJHBbyuIM9gyUvn" +
        "DgHo17bY0QEJOYGW/tuq/bnKZ82PPW65qV/iDmCcxg5ApBN89/zc0OdNHOgB0PsEJHU9AZ1BOgAprfzUK3bEzuoxA0iYAUopn7gD" +
        "GKeYAxAtE2hXFCnlBHLPHB0gV/mlrsmTO58v+wCllU/cAYxT3AFI7JyBJNURNOUTOkDpa+tolF7BU0v5xB3AONUcgIR2GIXWE0ik" +
        "I7wwdR5AfyeNNt4v7QBS6aTU/H1t5RN3AONUdwAi5w7oCNxZFFpDqCkrNBvGnTSlKb1SR/4dtZVP3AGM05oDEOkE2u5WzRFqr5Fr" +
        "m1Epn7gDGKd1B5CkOkIpB0i9u1YpRq14iTuAcUZ+51CpgNmTGOoI41r7u6Z4iTuAcTp1Ng4jNiN0ha4rXuIOYJxOn53DkI4gqe0Q" +
        "oc5j1xUvcQcwzlidrTGEHKIp46bwEO4AjuM4Zvkfg05ElNNCSFkAAAAASUVORK5CYII=" 
    ),
    .heal_path: (
        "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" +
        "rkJggg==" 
    ),
    .evasion: (
        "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" 
    ),
    .critical: (
        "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" 
    ),
    .vampirism: (
        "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" 
    ),
    .fortune: (
        "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAYAAADDPmHLAAAIjklEQVR4nO2dT4hXVRTHT2EhFTELkyYmgxhCRMSFBI4tQltJC8Eo" +
        "lxIVrcKFBI3SQtQgXLUKlKGlRoELcTVJgRqEi4gQCQkaBo3RxSAVkkEtZr5O78w779x7373vvd+c89nI7/d7/9T3/dzz7r3vPSLH" +
        "cezySN8HkJtnx574t+T2f1/8a039mz3a9wE4/TJyZ7OW8Ns3vyi6//HJg42/j5oh3ADGGfzZyhOfO+F//naZiIiefOGVVuuDyT1n" +
        "Kp+HbgQ3gHEGd3bGJp4nUIMnPXb9WIZuBDeAcXo/G0MT3zapJz/5Mmr56Y/ebLU/iaEZwQ1gnM7PvtyJj012btqaom8juAGM09nZ" +
        "piVfS7yW9BOff5Z2YApXzn5a+/3Fb+cb1+Nm+PH7q5XP23dOVT73ZQI3gHGKn2VIfmxbLyVeSvrzWz9MOLp0zh7dUPu9ZIa9r07U" +
        "fs9NAGCE0iZwAxin2NklJT+2reeJ7zrpsXAzcCNIJgBSbVDKBG4A42Q/q2KT31XiN7/4eNTyN379O8t+U42w68DS3xv/bqVM4AYw" +
        "TraziSf/3I7p2uVe/3ovEeVPfmzC2xJriFATzJ9arF0f/265TeAGME7rs0hq87kBDi3eatzOuvUbg/bXddJjCTUDjAATwICSOd+6" +
        "dpKI8tcEbgDjJJ89WrV/Yf/FyvcwwO2r+yrfj0+dJyLdAENN/s/Xm8cEQnn7taeJiGjbtadqf584PEZE+fsJ3ADGWRe7gjQvn1/n" +
        "86o1llFLPBIcy8zsvcqfREt/wqx8NBKjitwE+H+JNYEbwDjRBgDS6J6U+LmFO0RE9GD582M33638/s/9BbZGc5951/Dkpyaew7cD" +
        "E+AOJPwu9Rje/OYdIko3rRvAOMHtRWgfP85EXu0/mDxd+cwNAHBVsHVLvwZIbetPHNsdtP0jH19q/H2lJqjy1fEtlc+8RxHrhdYC" +
        "bgDjJNcAsfP0pcQPnVyJ19bjRpBqAw5qA22OooQbwDiqAbQ5fYCP7qEt50g9gaUYq+9YE7n8Q3OSUhOvoRkBvHH0OhGtrgUAzDEz" +
        "S0H9Am4A40TXALzt58mHKfh4/urr/Cq5qv7YxAOefN4GByd/476w5RbON/6M/cEEK8leqgW4CVJrATeAcUQDhLb9AOPZ2kweqc2/" +
        "d6++ytXgiU/czEOSe/hCk8+XV0zA4SbQl2uuBdwAxgmuAbS2X2PTRJ6+c5Da1nN+utGcJLXtZ8k/8v4HzdvjdzYpJuC1AKdtLeAG" +
        "MM4qA+Ru+5/bcD/12GrJlXxOdNsf2+aHbi+wJuC1gJR4rRZwAxgneSyga0olX0Js+3MnX9o+M4FWC6TiBjCOaoC21X8oc/PN1fhc" +
        "4na3bc579cHRqn5t+VJPNgnFDWCc5BogtfrXks5HC1NBj6N0nV/aDKOCG8A4Dw0Qe/0fipT4XEmXkLavmWGtIvUHuAGMU6wfgCc/" +
        "OvGp19tKT1ruGUm8io8eC+gZN4BxshuAz/wJTn6uHja+nUAj8B42fF7VI4jtleoRFI43dw8gcAMYJ9gAsT2AavJL96lL+0kcd19F" +
        "bhNEzgzSZgSF4gYwzsiMBvaFWAsAZoLoKl9JvmYkzATyO4OcJFQDrLxlq983c3QF2tboGUKxNUFkmw+0tj+2X8INYJxiNUBw2wk6" +
        "vq7m8LaWm0D9+0TuL/V4QOhzFTXcAMaJnhEUS3JyCo0FcGJ72Pjyue4WDj0OLfmxM5TcAMYpVgNIbSjoqi3lSEmTqmv+Pb86SDVC" +
        "6jOCcuMGME6wAfAevNgxAamPXUpA120q9jcze77yPZ8ziBlEWj9B21E7nnzcU3nr7vpW25VwAxgnuQaQ3qgJ+Ghg6DNwSo17S8cB" +
        "cLzSDCEYgZsAtH1WMCf33dQSbgDj9DYaKI2axV7Hxm6/7dWFVhuk0lXiOW4A4zw0AOaJj08eLHJ/QChDmzWrod1htPhHRweiID1D" +
        "2A1gnOQaADNQzh5deibNgeN3K7+P+mjgUJCu//lbx1JxAxhHNIA0ChjbI7jWRgNBrnsL+6r+gRvAOD4auIx2HS8lPvUuZ/Q48nso" +
        "uzaCG8A44rPk8bwAvJWKw2sAPKEST64E0r13En2NBvIxAN73D0o914DvX5r5E1v9a+8QcgMYJ9kAACbgBtCS0td1t2aY0DedlEIz" +
        "gRvAyYr6brnYWgBnXOrdwX2PBvIEdpV87Tg42vyD0PcHugGMk9wPgLdYt31vHWcoo4HSW7m63v/L731X+X7Txmey7scNYBzVAGhD" +
        "JvecaawFYIKZ2aWrgFEdDew7+W3xdwc7USTXANt3ThHRSi0gMeqjgVcu/UJERLt2v5R2PJFgf7zt5+SalewGME5QO/F/pH4BmICP" +
        "BUhnZql38Gpoo4FaDVDKBA8mTyetx68KQtt+4AYwTrIBAEzAa4FQE3C6Hg2U5gGEXg2kGgFtPdDafAk3gNOKaAMArRaYP7VIRESH" +
        "Fm/Vrp/8jt6WaPfi8Rk6ffULwKBzC3cq30s9gbHJB24A4yQbAHAT4LmC53ZM1y4vGQHkMoM2x0+be9eXCXjtpBkgNfnADWCc1gYA" +
        "3AQX9l+sXW7i8BgRrR49LPVMnLazbLW3nKWagSc9lrbJB24A42QzAJBqAumJItwEGFUE/J7DVGLfYq49k4e/GSUVsad0eV4EZkjF" +
        "jvKF4gYwTnYDAK2fQKIrI5QCs3ZB25lSpZIP3ADGKWYAoM0qlowgJYcbAXRtBp50kGtuZOnkAzeAcYobAEijiPzOIgktWdr6ucmV" +
        "dMD7QUonH7gBjNOZAQA3gXQdLCU6d/L6pq/kAzeAcTo3ACfWCKXuQMp1T6JG34nnuAGM0/ubQ3kCZmap1gij2vYPLfEcN4BxBnU2" +
        "1hFaIwyFoSee4wYwzqDPzjq4ETilDaHNXBp64jluAOOM1NkagmaItoxawjXcAI7jOGb5D+Reb1V+aWF9AAAAAElFTkSuQmCC" 
    ),
    .material_luck: (
        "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" 
    ),
    .potion_up: (
        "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" 
    ),
    .artifact_cd: (
        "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" +
        "NdwBHMdxzPIfrLLNVg8sXQcAAAAASUVORK5CYII=" 
    ),
    .movement: (
        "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" 
    ),
    .hp_regen: (
        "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" 
    ),
    .armor_pierce: (
        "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" +
        "AK6yAAAAAElFTkSuQmCC" 
    ),
    .boss_slayer: (
        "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" +
        "QmCC" 
    ),
]

#if canImport(UIKit)
private var skillIconCache: [String: UIImage] = [:]

/// ロック状態用のグレースケール＋減光版をその場で生成する（素材の二重持ち不要）。
func skillTreeGrayscale(_ image: UIImage) -> UIImage {
    guard let ci = CIImage(image: image) else { return image }
    let filter = CIFilter(name: "CIColorControls")
    filter?.setValue(ci, forKey: kCIInputImageKey)
    filter?.setValue(0.0, forKey: kCIInputSaturationKey)   // 完全グレースケール
    filter?.setValue(-0.08, forKey: kCIInputBrightnessKey)  // 少し暗く
    filter?.setValue(0.92, forKey: kCIInputContrastKey)
    guard let out = filter?.outputImage,
          let cg = CIContext().createCGImage(out, from: out.extent) else { return image }
    return UIImage(cgImage: cg, scale: image.scale, orientation: image.imageOrientation)
}

/// locked: true でグレー版（未解放ノード用）。結果はキャッシュされる。
func skillTreeUIImage(_ kind: SkillIconKind, locked: Bool = false) -> UIImage? {
    let cacheKey = "\(kind.rawValue)-\(locked)"
    if let hit = skillIconCache[cacheKey] { return hit }
    guard let b64 = skillIconBase64[kind],
          let data = Data(base64Encoded: b64),
          let img = UIImage(data: data) else { return nil }
    let result = locked ? skillTreeGrayscale(img) : img
    skillIconCache[cacheKey] = result
    return result
}
#endif

/// SwiftUI表示。locked: true でグレー＋半透明（未解放）。
/// level / maxLevel を渡すと右下に "Lv.3/5" バッジを重ねる（0なら非表示）。
func skillTreeIconImage(_ kind: SkillIconKind, size: CGFloat = 64,
                        locked: Bool = false,
                        level: Int = 0, maxLevel: Int = 0) -> some View {
    ZStack(alignment: .bottomTrailing) {
        Group {
            #if canImport(UIKit)
            if let ui = skillTreeUIImage(kind, locked: locked) {
                Image(uiImage: ui).resizable().interpolation(.none)
            } else { Color.clear }
            #else
            Color.clear
            #endif
        }
        .frame(width: size, height: size)
        .opacity(locked ? 0.75 : 1.0)
        if level > 0 {
            Text(maxLevel > 0 ? "Lv.\(level)/\(maxLevel)" : "Lv.\(level)")
                .font(.system(size: max(9, size * 0.2), weight: .bold, design: .rounded))
                .foregroundColor(.white)
                .padding(.horizontal, 4).padding(.vertical, 1)
                .background(Color.black.opacity(0.72))
                .overlay(RoundedRectangle(cornerRadius: 4)
                    .stroke(Color(red: 0.85, green: 0.68, blue: 0.28), lineWidth: 1))
                .cornerRadius(4)
                .offset(x: 2, y: 2)
        }
    }
    .frame(width: size, height: size)
}

