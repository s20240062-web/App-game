import SwiftUI
import UIKit

/// Pixel-art 9-slice UI frames (gold + dark, matches ControlUI / HPBars).
/// Base64 embedded; no image files needed. Use `pixelFrameImage(_:)` as a
/// background: it is already `.resizable(capInsets:)` + nearest-neighbor,
/// so corners/gems/rivets keep their size and only the straight gold
/// double-lines and flat fill stretch.
enum PixelFrameAsset: String, CaseIterable {
    case panel
    case buttonNormal
    case buttonPressed
    case buttonDisabled
    case tabSelected
    case tabUnselected
    case listRow
    case listRowSelected
    case tooltip
    case tooltipTail

    /// 9-slice cap insets in points (= pixels of the embedded PNG, scale 1).
    /// The frame border keeps this thickness at any display size.
    /// Minimum display size is roughly (left+right+4) x (top+bottom+4) pt;
    /// smaller than that and the corners get crushed.
    var capInsets: EdgeInsets {
        switch self {
        case .panel: return EdgeInsets(top: 24, leading: 24, bottom: 24, trailing: 24)
        case .buttonNormal: return EdgeInsets(top: 16, leading: 24, bottom: 16, trailing: 24)
        case .buttonPressed: return EdgeInsets(top: 16, leading: 24, bottom: 16, trailing: 24)
        case .buttonDisabled: return EdgeInsets(top: 16, leading: 24, bottom: 16, trailing: 24)
        case .tabSelected: return EdgeInsets(top: 16, leading: 24, bottom: 16, trailing: 24)
        case .tabUnselected: return EdgeInsets(top: 16, leading: 24, bottom: 16, trailing: 24)
        case .listRow: return EdgeInsets(top: 16, leading: 24, bottom: 16, trailing: 24)
        case .listRowSelected: return EdgeInsets(top: 16, leading: 24, bottom: 16, trailing: 24)
        case .tooltip: return EdgeInsets(top: 20, leading: 20, bottom: 20, trailing: 20)
        case .tooltipTail: return EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0)
        }
    }

    /// Native pixel size of the embedded PNG.
    var pixelSize: CGSize {
        switch self {
        case .panel: return CGSize(width: 96, height: 96)
        case .buttonNormal: return CGSize(width: 96, height: 48)
        case .buttonPressed: return CGSize(width: 96, height: 48)
        case .buttonDisabled: return CGSize(width: 96, height: 48)
        case .tabSelected: return CGSize(width: 112, height: 56)
        case .tabUnselected: return CGSize(width: 112, height: 56)
        case .listRow: return CGSize(width: 128, height: 48)
        case .listRowSelected: return CGSize(width: 128, height: 48)
        case .tooltip: return CGSize(width: 96, height: 72)
        case .tooltipTail: return CGSize(width: 24, height: 16)
        }
    }

    var base64: String {
        switch self {
        case .panel: return "iVBORw0KGgoAAAANSUhEUgAAAGAAAABgCAYAAADimHc4AAADb0lEQVR42u2dP0iWURTGHy1KPkIcIhREGhyiIRoaqklICKQxqjGk" +
            "IRrcP2ss3RvCIaSxpLFFMHCqhoZoiAaREEERBxGTz6A/g53iPb73e99PBe99v9+zff+Ee373Oee8Vzi3Qy2qt6f2Wyio1Y3tjla+" +
            "30nIjlbH9/vDhbf3Mq8nJmckSU+mnkqSHt4fkySN128lHaCy6xq89nxffx8HxO6Aopz/6f277I6oDUiSRob6M5+nqqJ1XbxytWm8" +
            "imoCDkitBqwsvJAk9Q3elSS9fnw+kyvH67vfu/noSyUCNDq8nLsuW7flfh8XakAi6iib843wq0vjkqTbHydyifvuqGry3U7ZuIRq" +
            "Ag6IvQbsITw9kXkdyn39Qy8rFajl+TuHEhdqQGw1oGzON10+1ytJ+vB1NfO+z32Nn6d2ndB3Nu2dv/JNktR1bOtQ4oIDYnWA7158" +
            "f+uJF+38f7WgIg4wFTkhFBd7bjDZ8wQOiM0B/uzGSBX1u1XJ+QetCT4uo8Pdmd/bWRIOiO05IHTubTKivr/1OX/r+1ZbBM7WHYqL" +
            "VyiuOCAWB4TOvUeGlOsE2wE93afbKmB+vRubaprzQ3GdnqMGxNUFGTkjZs8B1r/eqC+V2hHtpo3N9dz3H1zvzHWCP03FAbHVgKL/" +
            "4bb7ji+uCVlHTM/9LRKayWQUngMiEQAAAAAEAAAgAAAAAQAACAAAQAAAAAIAABAAAIAAAAAEAAAgAAAAAQAACAAAQAAAAAIAABAA" +
            "AIAAAAAEAAAgAAAAAQAACAAAQAAAAAJAGgpOTRydH8v9gZ+Hw8Ss9aaf2yQypibG7oDQdD/Tm8nd923Sk58X2u6ySbpMTUy9BhTd" +
            "guQnxNrczHapCT7n+xnSeyfnNo8rDjhiHfr09K6TtUoHrLGznbvzmZ6eeg0w2d2IoRs0im4Lauy47iBxR9iOD+X8snHxN2hQA2Kr" +
            "AaFu56C3KFXFAdyiVFUH+De8I1q9Lciq/rPZX5UKlE1Dt1nQrcbFxF2SqTkg5IQQYd/3Vk3/p6G3FhcckIoDytYEIzx8oUuSNHDm" +
            "hKS9595+x6Sm0Hn+0toPSdLc50ZuXEI7ni4o9ifhIvlux3ZC6Nx7aW0x6QCF1jU1s5iJQ6t3yeOAVGpAqCaEuh1/W1BVuqKidVmt" +
            "K8r5OKAqDkAq1efjgMj1B1StzXxWqthrAAAAAElFTkSuQmCC"
        case .buttonNormal: return "iVBORw0KGgoAAAANSUhEUgAAAGAAAAAwCAYAAADuFn/PAAACfUlEQVR42u1cP0gbURz+EjpIpJKlkIK46BA7BIcOtVPAgCCOYotT" +
            "EYcipXtSx6p7B3Eo4qjSsQhCCy62Dg4lgzjYDhIwKEhIoaPt0PwC97h3790tee/u+7bjLgfv++77/Xl/koMBpWLhL4jEaHf+5KLu" +
            "50nRYPHA9sHLryuR9zc2DwAA69sfAADvXr8FADTqi14TlHRcEzMfrd5PBwwYOVPMv77cBQA8nngFAPj0/knoi6amnwMAhieXAAAn" +
            "O29SQVDccS2snYfypssJdICrDhAF0ezdqCBUUcFybSQQG21joOuIOy4Tb3SAaw7Qxfz9pw0AwLNyCQBwetEGALw42wgoaqqO0g5x" +
            "RFze6ADX+gD5kkUhVVGdgoLR6l6miGsdvwxc2/ImVaRUS3SAa52wKKQqahvzy+OVVBN28bMZOUOg402qKXbCrjtAhRrzf3z/BgCY" +
            "r19lmjg1563O5iN504EOcN0Burmffuf8aDRw3enepZowdbzt21Zo5yzY+dKlA7x2gCDrMd+EraP7yJxAB/juAF0MzDpMOYEOcBwU" +
            "gAJQAIICUACCArAPsIJa52a9L4hb99MBvjrg8+ZY4JpzQ0HYzv3QAb45QFbvBer6gBoDRx4WU01Y93cn8r5p/p8O8M0B6ur+4XEr" +
            "NOap8+FZj/m63dF0gOsOUPe3yy5fnaLqGqgpRqYNasw38TZXpQPcdIDtLl+dE5LWwWlBUt7ogAHDeELGdne05AL1NGHcutg1xB2X" +
            "iTeekPGlD9Dt8q1VhkKf75+bLYz1sv3/WdKrm19eExR3XDre2Af4kgN0OUG3v133xUhVZfs7X5xgOy7JEfyviLQ4gEgGOsBx/AP5" +
            "rxXQKaysGQAAAABJRU5ErkJggg=="
        case .buttonPressed: return "iVBORw0KGgoAAAANSUhEUgAAAGAAAAAwCAYAAADuFn/PAAACYklEQVR42u2cK0hEQRSG/xUR2XAx+UI2yCaDGCyaFhQEk4iYDCIG" +
            "k91H2OAjCqYNIgaTiJgEQWGTFoMYTMsm8ZVkg4hFwzLhnt25d2YNztz7/+m+dmH+s985M3NnNoMY9XZlf0C1rNePz0zU/TZa9L9q" +
            "N31waTIwem67tA8A2FhZTZRRtu06vKoZPUcCXCNA5vyXyhEAoC+/CACYHO5s+kWlvYX6QTYHAJguDNSvn1S9Nsi2XVcPX9K3n6ia" +
            "QAL+WRkdASqCb7V+AEBP8BwiQVcj1tfmAQD5iYNEGGTbrjjfSIBrBOhyPt7Pm3+ieyYU0cr1cqoNVETY+kYCXOsFnW4NhSLUEFFN" +
            "BJVGp45TZdzd5ULo3NQ35fPc5iMJcHIcoKq+jKhpzu8Osok27L32GTqXfuh8080kkADXCJCSOf/+9gYAsFyspto4WfNmCx2RvulE" +
            "AlwnQFVt7S9hIEiVYbkg3N67p1rTGqoUNytKAlwnQCntOT9OZ+XvyJpAAnwnIK0539YPWRNIgONiABgABoBiABgAigHgOMBIsp+b" +
            "9nGBbb+fBPhKwEFxMHTOuaGwTOd+SIBvBKi390ry/YDMgYV8V6INK1c+Iu+broomAb4QIN/uX5SfmuY8OR+e9pwvfSMBvhCgcphc" +
            "5auLqHwHGpcjkyaZ8+N8my6QAKf059XRpnvHkk4AV0f7SoC8IHfImK6OViTI3YS2/WLXZNuuON+4Q8aXcYBula9updzI2Hj9QOwm" +
            "lFXfN9m2S+cbxwG+1ABdTYjbF7CzewKgcTeh73vIWm2Xeo7/FZEUAqjWRAIc1y99qgRyDjJfLwAAAABJRU5ErkJggg=="
        case .buttonDisabled: return "iVBORw0KGgoAAAANSUhEUgAAAGAAAAAwCAYAAADuFn/PAAAC6UlEQVR42u1cMWsUQRT+ToIGieHQFCKHhHBIuEIkjcdxBBshyHGF" +
            "RTyOYKtIsLC0sLDwB8gRYishnCIWh4VgI0GCNiGIHEFEgiySIsqySjgPYS3cR5jJzs5kU9zM7fuaZW53i/e9+d6bmX3vctDgfOFc" +
            "CEZqfPO+55LuH2OKBosR3QP93z4A4IG/l+jJ9cb1EADq9RoAoNN5BQCotF/mXCYorV0P8yeNIgcrwDYFUMynmb/6vA0AaM43QgC4" +
            "r1BCsTgFACiXywCAbrcLAPjrOEGHtetRNPNl3o6P5WNzAitgwDgwm89KHiwVT//3/Jef5FEAQGFySnhvevqCMGOWW0uxz7kGU7u8" +
            "7a8w4W1HiiCsgEErQBXzNzY+xr4wM3NR8OjtxcVME7jcaqXijXICK8CWVdC9KDZR1pY9KntQjoFLT55mirg7t24KPBAvOt6aEc8v" +
            "xvIhK8DGfcBdhRJMY/7EmYmhJmz3x64wrtWuCWNZCTSeV+yfWAG2KYAgxzYa+360WnrWyTRxcs6buzqbyBs2P4EV4JICCI2FhcT7" +
            "46fGhXG/3x9qwmR7g1+BMC6VSsKVzo5UYAXYrgBC1mO+Dq/frMXmBB1YAa4oQBUDsw5dTmAFWA52ADuAHcBgB7ADGOwA3gcYQV7n" +
            "Zn1fcNh1PyvAVQU0b9SFMZ8NiTA9+2EFuKaA9soKgP0vO9VqJTEGjp4YHWrCen96iffp/J8q5XSVgawAWxUg1zrSN87tQgEAULl8" +
            "SXh+/cNmpoiT7Q+CIJE3VoArCnisqI6WPUqxrRApwjRGDhs8z4ud+TG8hcB+ZRwrwBIcuTq6XJ3NNIHv362l4o2ro21RgPyD3CFj" +
            "Wh1NnSRyN+HW1menCTK1S84BKt64Q8b2VRDFJlWVb5U8KNU6FmtzIXCwm7DneJ+wqV2T0VVVVU68wt/jfYDVOUCVE65oOuVHoo5y" +
            "uZtQ9571ISKlXW8j3nY0z7ECbFcA/1vK0cD/lmI5/gGtg1hQ6VecCwAAAABJRU5ErkJggg=="
        case .tabSelected: return "iVBORw0KGgoAAAANSUhEUgAAAHAAAAA4CAYAAAAl63xKAAAB/ElEQVR42u2ZMUgcQRhG34lVAmJhYcDC4orEQiwsTCohASGklCip" +
            "gliIhPRqysT0FsFCJGUi1gEhARs1RQqxkBRXiAiKiIiFZWLjFDvc7u16HOLee92yxxbfm2//2ZsKDejtfvAfuTNOLq4qWfc7jOh+" +
            "05n3h7Vf05n3Fz+vAfBpeQmAhZn3AMzPvW7rgG+bS/X5Sq7n28B7TqXRzDuufQXgUfUtAOsfB+o+aOjpMwAePnkDwNbqO9O9RS7j" +
            "H/br5p42E21gWRsYVgB7NzcGqbsiAlMvuhLv9rzv8LJTNJdGudvAsjUwbeZ9H54HYORxLwC//54AMPFnMbEiGu1OhVy7zaK528Cy" +
            "fQeGJgXD8YpIWwGBvtFvplmAo83JxHXe3MNXQNit2sCyNDAQDMcrIu/Mq/YPmGoGtYP95HWUZ1ruYTcbYwPL1sCYeObt7mwD8Gru" +
            "0PSaIN4zzI51ZOaehg0sewPT/vsMdHf1JK7Pzk9NtUBeF5dniet41q3+vLSBbd3AgDOvtXzZ+Jc5E21guzcw7R0urZ2JNrDkKFCB" +
            "okBRoAJFgaJAUaACRYGiQFGgAkWB0loKnwfG51WeDzZH0fM/G9iuDWz25FiK5QvnNtAGFlox0socX472AfBj88gG+hkhChQFigIV" +
            "KAoUBSpQFCgKFAUqUBQoCpS8XAOB/pqbODSDcQAAAABJRU5ErkJggg=="
        case .tabUnselected: return "iVBORw0KGgoAAAANSUhEUgAAAHAAAAA4CAYAAAAl63xKAAACtUlEQVR42u2cP2hTURjFT0LB0kGsiGSQDqWDdBSHgiABRTSDOJRS" +
            "nUp5oIg4SBdjR/8sxUFEFEJx0hIyOLUiIqUgOJSOoUPp0CmI1BAkxCVxyLvD/cy9793EULz3/KZ8eS/L+e6533u8l5NBArkTYx2Q" +
            "I6NWb2Zsx7OU6P9mJO2JTxNWwt5srgMAT16/AAA8unMfADBVqWVCFrhfXYopdz460DcHypn37vkcAODWg3IHAO4anFh82D0PYxMA" +
            "gEL+DADgS6UWtMCuuryK9Ze6m2YiHejrDFQrYDofxTV6rghF61k5XnHdena52v0Q+FWsqy4W3TkDfSRjmnmrS+s9f7C4UtBWxFJ0" +
            "kSoOwEppqy/d6UDfZmAxvrpRM06uCNMKUDx+s0M1HVi+fU6rla5Jukdxn0rxzkkH+nYVumBwYtqZd3L8FFW1cPjzh1ZLPaUTVX3d" +
            "cP9NB/p6HyhXhKLeaAIAXr7fpXoDIK8Z5q9NWHU3QQf67sBo7rz1+OixUa1uNn9RVQe9Wr9bWn3jyrRWf/hUpQODdqCCM2+4rG0c" +
            "WGciHRi6A017OBnuTKQDPYcNZAMJG0jYQDaQsIGEDSRsIBtI2EDCBhI2kA0kbCAZLs7PA+XzKj4fHAzX5390YKgOvHfzrFbzHZl/" +
            "S9p3YOjA0BxYKm9rtXxPVO7h2SzXhI12u209nvQeKB0YmgPlv2T2Dg4BAFcvnNbO+/j1O9V0QOpXb7SsutOBoTjwrcgpSUpLyM9M" +
            "Ou3xRGfz235P55nSQSLmxPjFwCkV0oGkPwcypSJUB8ovcmIGpk2pWLx8HMDfqXyrnxtBC+yqS5LuzEoL5T7QlJYwY0wrjLqzVKTy" +
            "VSvbQeeFuupiSgfhfWAoM9A0EwsJib25OJlW5WNOXSohze98p19d1mPdmZlNBzK1/iihAz3nD9XZM9OHTQajAAAAAElFTkSuQmCC"
        case .listRow: return "iVBORw0KGgoAAAANSUhEUgAAAIAAAAAwCAYAAADZ9HK+AAACyklEQVR42u2cMWgUQRRAf1QkBBGRcEQIR4pUQYKtVgEDgoVVEGux" +
            "CBbp1ZRG+xRyhVjLYWUhCBFSaWEjQVJJCMeB4TiCiIRTMFqYr8zP7szs3G7OI+81YW83Kf7Mf//PXGZHJMDEubFfAkPLzpe9Ed/9" +
            "E4ToeHMq9sFPb+547z963BQRkZXGqoiIPFhcEhGR+/duEuU+SI3r9NWnUX8fA2CAYjX/w7u3mZ//nZFjdRERuT436X0e4iga10uX" +
            "r3jH0/YEGAADpNX8heVN5/r2fPtgxmbfhzRi4/ri4Yx3/PJ6Agxw3A2QWvNDpggZBNIIZXZovOx4YwB6gLSab5mce040j5D2+q1A" +
            "T3bWWTXYHkGfxwAYIK7m6wx6td5216eG6akZolplD7C9Wagn0PFS1Aj0AODfB7A1xdYQav5gsfG/e83N5WdrXzN7AvYBIM4AeZl/" +
            "aCZemHKue9/3iGqVmW/i3f687c10awIMAMUMEKLb+SgiIuO1i0SzAm7Mtpzrlxv1zOeevN739gQYAMo1wOjJb06PsLCMCapAM15N" +
            "oD/181BPgAGgXANoV2lXB5hgsCZIBQNggDh0Z9Bm/uLqnznUWNrHBENoAgyAAeL4l9muCTTzrSnI/MHuC2AAqGYVoHvN1gRk/mAy" +
            "v+i6HwNAfwZQej/PkPn/Uc2P3fvHAFDMAHnrf2sCrUXj5yeIaok039ec6+6uv+aHvv/HABBngNB/AtmaY7+PhmoJ1fy8/wHEAOA3" +
            "gD1frucE8k4G2ZnW3d0hqkdIqObbcwAYALINYE+U6ImTRnNLRETmZ0ed+2sbvVLWoVAOdnxanR+ZqzkMAA6H3iGn58fzukidWdYA" +
            "+rx9m1XRdSlIUlzVAPXaaW+vwDuCIG4fIHS2zNacvLdZtTpbRLkPUuMaa14MQA/gJ9QT5M1YXVXE/h6UG9e8mo8BIM0AMJxgAPDy" +
            "G6sVKqUfSc4TAAAAAElFTkSuQmCC"
        case .listRowSelected: return "iVBORw0KGgoAAAANSUhEUgAAAIAAAAAwCAYAAADZ9HK+AAAC1ElEQVR42u2cPWgUQRSAX0QOOUQkhZwiicVVFoetKUQwCIqViAgR" +
            "EbWwSu9P6U+fKoWKiIUESSXaJBBSaBuusFqChqBHiiASDrlGi+QF9rk7Mzu3q3fk+5ow2UmKt/u+92b2Z0Q8NA7XfwsMLZ0f3RHX" +
            "8X2EaG+zP3RisnjHefzJ0zkREXk8OyMiIg/uTouIyP17V4lyH8TGtXnuWdD/xwAYoFjNX/n0MfP3u1dkfUxERC6ePe6cD2EUjeup" +
            "0xPO82l7AgyAAeJq/pWHn1PjW5PrO1ds9nGIIzSubx+ddJ6/vJ4AA+x1A8TWfJ8pfAaBOHyZ7Ttf9nxjAHqAuJpvaV14RTT/Ie0P" +
            "Nzw92aHUqsH2CDofA2CAsJqvhtDjdr25uw5tNohqhawknUI9wful9dRYjUAPAO59AFtTksUJav4AYeN/7cyB1PjFws/MnoB9AAgz" +
            "gGK7R0vz2GhqvNXtEdUKsfFOvm06M92aAANAMQN416NftrvS1gm6/yqYf34pNb58+13mvDfLv5w9AQaAcg3Q7W3X+u/JSxEROdq8" +
            "iQkqQDNeTaA/9fe+ngADQLkG0P0BzXxpCyYYABPEggEwQOD6c2ePWTP96/WZzHmYYLhMgAEwQBh610kz25pg/PU0mT9A+wIYAKpZ" +
            "Bei9AWsCMv//ZH7RdT8GgP4MoNRrNTJ/gGp+6N4/BoBiBtCdP/tEkDWB1qLG6EGiWiLnp+ZT487mlnO+7/4/BoAwA/ieBLI1x96P" +
            "hmrx1fy8ZwAxALgNYJ/31/cA8t4utVear0ZBufhqvn0PAANAtgFshuve/+zcqoiITLbSNWehHfcMGlSDPT9rG73M1RwGgBR/fUNO" +
            "3x/P6yL1yrIG0Pn2a1ZF16UgUXFVA4wdqTl7Bb4RBGH7AL53y2zNyfua1drGKlHug9i4hpoXA9ADuPH1BHlXrK4qQv8Oyo1rXs3H" +
            "ABBnABhOMAA4+QO1cCiv3lj8VQAAAABJRU5ErkJggg=="
        case .tooltip: return "iVBORw0KGgoAAAANSUhEUgAAAGAAAABICAYAAAAJZ/BjAAACrElEQVR42u2dMUgbYRTHX4qopKUoSHAQp9Khg3RtXYSKQ3EUcZTi" +
            "0Ek6lIK2o02XDqWTg4hzySgOotCl7eIgDg7SqTgEERSxadQhHZJHvNfcfRcr5Lu7329KSG7I/3//914g30tOHAz25WsCN6Z8WslF" +
            "vX4HiTpLV9w3/tyeQ602ePBsJdb7SIBvCVicGqyJiLxf/iwiIm9fzgde3/3xHdUiePzkqYiIvBi/L3Ud12rXdSyWyjkS4HUCFqbr" +
            "D/LDIiLyfGyo5YVT7/ZR7xqlpUexdCyWyvQArxJg5/zihy8NB4N3emmJ6SjOtKM9cuPrYUsdrd4koMPk1JGwO1kdDav5el1hdC1T" +
            "wh19m42c93UKcvVQEuDbFOSa8101vzAwdJLqO//4sD9KD5sI7QWKTQQJ8C0BrjlfEzLx+iDTwtme92oyH3i+unXWsidYSICvCQj7" +
            "hpe1mu/6vLYn2DvdJoEEJC0BSljNr/w5R0UR+bReiewJJCDpCVDu3e07QbZwPc5/n/a3cz0J6DAYgAEYABiAAYABGAAYgAGAARgA" +
            "GIABgAEYABiAAYABGAAYgAGAARgAGIABgAEYABiAAYAB6aDt8wH29+9ZPy/Q7nkAEpDUBGx+fBh4rmfGrq6qqCjxz4SRgKQlwJ6Y" +
            "t+eGLy6rgRrY092b6p5gP6/FdS6YBCQlAfZO1yTo9g9b8+w52azX/LDdECTA9wTo3kvF7g9ybQFx1ci04ar5YRuzSIBvCdBNT82N" +
            "r/XNuRuNLYrjI72BC7f2qrcyB6cFq48yOvNGRJqbc21iSECnE2D32y8uzNX3WpqNrzr9/Dq6/K+5N+0MF7obOoZtzt1hd7RP/PPv" +
            "Dro9XR20vcEmAFonoFlRgjraikMCfEuARTfrxv1mB8HeyH/IpCUBcDNIgOf8BZYk2GSHuA9IAAAAAElFTkSuQmCC"
        case .tooltipTail: return "iVBORw0KGgoAAAANSUhEUgAAABgAAAAQCAYAAAAMJL+VAAAAi0lEQVR42mOUEOD6z8DAwHBnbwoDAwMDg47/nvcMFIAlFVyCDAwM" +
            "DCE11xgYGBgYmBhoDFjQBb59/0KhkVwoPJr7gBHGQI8LJbcNJMXFukYxlLB/8eEbI118MPQtYEQXIDUucIX9wPmAWJ8QcjndfMBC" +
            "rsZtB54M0lSEKy6SXPhQxOft+YQ37OnmAwB1jDWWGa2L/QAAAABJRU5ErkJggg=="
        }
    }
}

private var pixelFrameCache: [PixelFrameAsset: UIImage] = [:]

func pixelFrameUIImage(_ asset: PixelFrameAsset) -> UIImage? {
    if let cached = pixelFrameCache[asset] { return cached }
    guard let data = Data(base64Encoded: asset.base64),
          let img = UIImage(data: data) else { return nil }
    pixelFrameCache[asset] = img
    return img
}

/// UIKit 9-slice image (stretch resizing mode).
func pixelFrameResizableUIImage(_ asset: PixelFrameAsset) -> UIImage? {
    let c = asset.capInsets
    return pixelFrameUIImage(asset)?.resizableImage(
        withCapInsets: UIEdgeInsets(top: c.top, left: c.leading,
                                    bottom: c.bottom, right: c.trailing),
        resizingMode: .stretch)
}

/// SwiftUI 9-slice frame image, nearest-neighbor (pixel art stays crisp).
/// Stretch it with `.frame(width:height:)` or use it as a `.background`.
/// `.tooltipTail` has zero cap insets and is returned at native size
/// (24x16 pt); overlay it under a tooltip, do not stretch it.
func pixelFrameImage(_ asset: PixelFrameAsset) -> Image {
    guard let ui = pixelFrameUIImage(asset) else {
        return Image(systemName: "square")
    }
    let c = asset.capInsets
    if c.top == 0 && c.leading == 0 && c.bottom == 0 && c.trailing == 0 {
        return Image(uiImage: ui).interpolation(.none)
    }
    return Image(uiImage: ui)
        .resizable(capInsets: c, resizingMode: .stretch)
        .interpolation(.none)
}

extension View {
    /// Put a pixel frame behind this view, sized to the view.
    /// Example: `Text("OK").padding().pixelFrameBackground(.buttonNormal)`
    func pixelFrameBackground(_ asset: PixelFrameAsset) -> some View {
        background(pixelFrameImage(asset))
    }
}
