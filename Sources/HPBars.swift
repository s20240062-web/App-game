import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

// Pixel-art HP/MP bar frames (transparent groove; draw fill behind frame).
// Groove rects (x,y,w,h) in image pixels: player (48,16,256,16)/320x48, boss (72,24,496,16)/640x64, mp (20,8,280,8)/320x24.
enum HPBarAsset: String { case player, boss, mp
    var groove: CGRect { switch self { case .player: return CGRect(x:48,y:16,width:256,height:16); case .boss: return CGRect(x:72,y:24,width:496,height:16); case .mp: return CGRect(x:20,y:8,width:280,height:8) } }
    var imageSize: CGSize { switch self { case .player: return CGSize(width:320,height:48); case .boss: return CGSize(width:640,height:64); case .mp: return CGSize(width:320,height:24) } }
}

private let hpFramePlayerB64: String =
    "iVBORw0KGgoAAAANSUhEUgAAAUAAAAAwCAYAAABgxaPfAAAEKElEQVR4nO3dv2sUQRjG8VcJIhrE0iJoCv8AUYsoKYJaSAgiBCzE" +
    "SixSSEpBBQtB7SzEwkKushLs4mGRQBDRKzRYprCIkiJFCpFTxMJYbJ6Te28nM3s/PGS+nybc7t3OVuvjvDvvmA1Y88P8VvPD/Nag" +
    "xwGAqnYP+wYAYFh29etChw7ua0t5jYnjpd+baKy0fd74+qNv9wAAVZAAAWRrpNsf+sR39dwBMzO7dfOSmZlt3l7p/JGZfVq6ZmZm" +
    "9x88NzOz2qJtlZ0fPfGIZAigK6o7xJ4jJEAA2aqcspT8lPi86akxMzMbW9hben595qeZmdWX10vP1xa/mdnfJHj07NOqtwggU3pu" +
    "eHqO+JoDCRBAtqIJMDTXJ0p8IcdOnTYzs4/v3u74PZ8IlQRD4wKAqPawMFsvPT/zYtrMOucESYAAspVcBVYCiyW+J3e+uCP+c2Hu" +
    "7uG2z53XLRKhkqCe8PuPTCbcbafbc/Olx+89edTV9Rif8Rl/+ON///ym0vd9dZgECCBbwQToq72h5OcT39ruPUkD+9+FE2GRBFXF" +
    "+bSUdPlkVf8F6TfGZ3zG/3eYAwSAbR1V4NB7fj4Bdpv8vPHfv9o++yQYqw4DyNeZqaLnwOtG8ZxYfXmh9Hu8BwgATrQKnJr8np0c" +
    "bzt+5f1a6fWuj7avEHncLP4qCer6SoIaP7RyhG4yQNZ27DWqngMhJEAA2WolwNgaX88nvyNXL7edv7760MzMHjeLtb8++bW+t33c" +
    "J8EQ3R9zgQBCYivPhAQIIFsdc4BaceGfoJqbq1rtDSW/EF0/NBeotcW1RbrEAOgNCRBAtloJUHt4qJPzmBXJTf37QhqrG8XfGw8H" +
    "coOi/oKbC8X96X7HXw33TXYA/y8SIIBsjag7QmgPD825hbq6xKq8Mfp9iMZX8vNSe/8DgEcCBJCtESWntfOTpW9Up75PUzUJxpKf" +
    "H19zkh7JD0C3SIAAstWqAk80ijk27aqUmvy8WBJMTX6eqtGaE2S3OAC9IgECyFbHShDfPUErMLQiI3VFiE+CqclPa4FDfQHryzt3" +
    "dwAA/U8x9rwgAQLIVisBqq9ebdGSusIoqaUmwZhYFxjxXWAuXyyvXgOAehuEegeQAAFk67/dE0TVagCQhdl66fGZF9Nmxq5wANAS" +
    "XEUx6H2BY8lPlAB77QAdSoz/6n1Cxmd8xu//+P66sQQoSoIkQADZCu4K56vCZkUS80nQJzefCENCiU988kvdq6SqQV2X8Rmf8Qc/" +
    "vt5bVrU3hjlAANgW7aSiuUCJVYc9vZEdW1scqvYCQKrYXKPfR5wECCBblXvpxfYPViLUHh6eurr4xCdKfv5JDQCpUjvFkwABZCtY" +
    "BQ7prA4XlAhje3j4Lg1+ro/kB6BXqZ3iSYAAstW3tOWrxdq311PnaSHxARgWEiCAbP0BEKPZiUUB0L4AAAAASUVORK5CYII="
private let hpFrameBossB64: String =
    "iVBORw0KGgoAAAANSUhEUgAAAoAAAABACAYAAACKusa+AAAF70lEQVR4nO3dMahVdRwH8F8iEiXi4OAQ0iARDRIvCRMhUQeRBiFp" +
    "cGgQB4d4RFvqqLZFiIODNDQ4hEFDiIOKgdgjVEIiJBxKghwcIiRCxNcgf+z+Oefde9+99/zPeefz2e49557ze+/Bfd//7/8/50QA" +
    "AAAAACvXC9M60KNb84tV76996/TUzgEwTel7y/cU0FazylerJvkwAADdM/MOYM5IGyjNjAXQVk3lKR1AAICeWd30Ca+f2TqQbHd8" +
    "dNOIG2jEsJG1NYFA0/Jc1BQdQACAnplaB/DUZ19Xvn/00w+W/NykHcF8xG4ED+Tyzt/Lf84NbP/9zLmIiNhwcm5gf98jwLRzxrgd" +
    "v7p8NSkdQACAnpnZ6PbogY2VCXffzlfGOk5dR/C3vTsqj59G8Mnm3efGOl/T7l05HBHtr7OO+stS/2jHzw3rAObq6vP7L0v9ZXW9" +
    "/mHy74+Hx25X7vfqpetLZqlxO34Xr/1R+f6pCw+mmtl0AAEAeqax9S2TdgQPHP8lIp4n8roknkbwaUSS9p/VHPpybbm5tvL9O1sf" +
    "NVzJ8qi/LPWPJ1+LPOz7I6n73vD7L0v9ZXW9/mHS90WeI0bNHRdOvDHW+Zrq+OV0AAEAeqbYFW7DOoKp45fbs+rZyOPE269Vbj/+" +
    "468REXH5afVIZNxkPm1vvrM9IiK+e/9i5fb3vtkXERE//XCjsZrGof6y1D+d8w9Td/7S9U9K/WWpv92ayh2lOn45HUAAgJ5p/Ekg" +
    "SZ50U0cwT+ApeSc3nj6NiIhdC3cjIuLOlYMREbFl9/klP5eSeb6WsK1G7VS0lfrLUn/Z85euf1LqL0v9zcqvYp5V7ji0Z93A9qY7" +
    "fjkdQACAnmnNXe43rn9pMaI+eU9q+6rBrJuS+eMna6Zy/OW6//2HERGx6d2vitaxXOovS/1lz1+6/kmpvyz1l7Vm9eOIaD53PPjr" +
    "n1ZkLx1AAICeKZ5CZ935y7W1EwgAzN6sO3+5tnYCdQABAHqm2FXAqfOXq0vgN25/u6zzbJ/bX3n8PJGnEUHqBKbXAED37Nr57Akd" +
    "ly7/HBH1/9dL5Y6Ug0p1AnUAAQB6plgHMElz8NNO4Pnn6xJ5On/dHbxLz9EDAMtSOdPY9tzRFB1AAICeabwDWLf2LzdpAq87Xp7I" +
    "c9b+AcDKMer/9VK5o9RaQB1AAICeKbYGcNgc/ML1awOvj8yfGnh99vTRys+Nul/Stjl5AGD65I5BOoAAAD0jAAIA9IwACADQM43f" +
    "4y5/9u+wZ+99fvrjJbenufdhc+6fzH+x5PZ0h+58Lt59AAGgew7u37EYEXH12u2IaH/ucBUwAAAzVfxJIMOkBJ0Sef561P0BAIbp" +
    "S+7QAQQA6JnWdwBzeQLP5+CHzd0DAIxqpeYOHUAAgJ4pdhVwMupVObNSd/Vv4ipgAOie/CrgpK25w1XAAADMVONrAFPCzTuBbfH4" +
    "yZqIiFiz+nFEPB9BAADdk/9fb5tSM406gAAAPVNsfVvptYB1c/BppAAArBx5B7AtuUMHEACARhS7D2DdWsCUkGeVyNPxc6U6f0f2" +
    "vhgREWcv/Vvk/JNSf1nqL0v9Zam/rK7VX7cWsFTuKH2XER1AAICeac097lInMM3JJ8MS+Z0rByMiYsvu80vulyfwNAd/aM+68Qqd" +
    "kvtXq3+uTbu6kcnVX5b6y1J/Weovq+v1J19e/jsims8dpTt/Sbf+WgAATKw1zwJOifjy+qi8OjhJyfzqttcjIuLhsdsDr3ct3I2I" +
    "+uSdSyOApozacWy6rlGpvyz1l6X+stRfVtfrr5Png1nljrZ0/hIdQACAnmlVGv2/uieF3LtyOCKeJ/DchpNzERGxefe5yu2l1vzl" +
    "ur6GQv1lqb8s9Zel/rK6Xn+dus7lpLmjbZ2/pNt/LQAAxtbKVFol7wgubJur3G/bQnVCb6vUkezamolE/WWpvyz1l6X+srpe/7hG" +
    "zR1t7fjldAABAOiWR7fmFx/dml+sew0AsFwrNWfoAAIAAAAAAAAAAAAAAAAAAAAAAAAAAADMyH9c+ZsWXeJQ1gAAAABJRU5ErkJg" +
    "gg=="
private let mpFrameB64: String =
    "iVBORw0KGgoAAAANSUhEUgAAAUAAAAAYCAYAAACLOiSEAAABZUlEQVR4nO3cIU5DQRAG4IGgwCA5AlQSRAWCVBEEaRCICg6A4ARI" +
    "ztADIBCoBkFQGBAINFwBiaoFNaKvfX0FXhvgfZ9rd8Woyd/p7kYAANAsS2ULG+urH4ssBGBe3t6HE3vd8qILAfgtVqo2HJ9eRERE" +
    "93A/IiIGN3fzrQjgm4p96rp/PnW/BAg0VuUM8OrueeL643Br5HP/aK3OugDGdPa2IyJi8+xh5Pvd1deJ+3v7OxFhBggwpnQGmMmv" +
    "mPRSdtzielmnBajByOmUsj6Uso912q2J6xIg0FhjCfD+6eVL5/+yA/drKgigStnMr0z2tU67NfILVQIEGmssAWaHnDUJnnQP6q4J" +
    "YKrsO5eD25n2F5NfkgCBxqr9HKB/gYF56XV3PyKcAwT4scq7wHmnLu/YZUctkx0aYF6KN8/yFEr+Yp31zQIJEGisyhlgvgYD8Nfk" +
    "azBmgAAFXoQG/j0JEAAAgIb7BMncZSeVecNFAAAAAElFTkSuQmCC"

#if canImport(UIKit)
func hpBarUIImage(_ asset: HPBarAsset) -> UIImage? {
    let s: String = { switch asset { case .player: return hpFramePlayerB64; case .boss: return hpFrameBossB64; case .mp: return mpFrameB64 } }()
    guard let data = Data(base64Encoded: s) else { return nil }
    return UIImage(data: data)
}
#endif
func hpBarImage(_ asset: HPBarAsset) -> Image {
#if canImport(UIKit)
    if let ui = hpBarUIImage(asset) { return Image(uiImage: ui).interpolation(.none) }
#endif
    return Image(systemName: "heart")
}
