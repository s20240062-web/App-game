import SwiftUI
import UIKit

/// Codex (encyclopedia) category icons (pixel art, base64 embedded). Gold + dark, matches ControlUI.
/// 128x128 transparent PNGs, framed plaque style. Unknown = silhouette with "?".
enum CodexIcon: String, CaseIterable {
    case enemy
    case boss
    case material
    case equipment
    case weapon
    case area
    case artifact
    case chest
    case merchant
    case potion
    case skill
    case achievement
    case unknownEnemy
    case unknownItem

    /// Japanese display name for the category.
    var label: String {
        switch self {
        case .enemy: return "敵"
        case .boss: return "ボス"
        case .material: return "素材"
        case .equipment: return "装備"
        case .weapon: return "武器"
        case .area: return "エリア"
        case .artifact: return "アーティファクト"
        case .chest: return "宝箱"
        case .merchant: return "商人"
        case .potion: return "ポーション"
        case .skill: return "スキル"
        case .achievement: return "実績"
        case .unknownEnemy: return "未発見(敵)"
        case .unknownItem: return "未発見(アイテム)"
        }
    }

    var base64: String {
        switch self {
        case .enemy: return "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAYAAADDPmHLAAAJnElEQVR4nO2dW6gVVRjH/0e0i1le85zd5bgJCwkLqdBuD7KTqJ7q" +
            "IbVMuhCiEF0kwsx8MCuJ6IaQRHThZKU9FAQVcdr44CVFQkpCTGqfU7GPYmQXKxPcPcz+zjnzzay91qxZM7N36/u97DOz15lZs9b6" +
            "/+ebb+2ZAQRB8JeutBvomTS+4aIiRVE/9BYAoDTznkLrYcvQsb9S9eEYVxUROhPj0dM4urUBAF3TFnYBUeWTkjqFpZc8ELu+7+DG" +
            "nGtiB3cscgLeTzrEATxnrK4AjSi+TCOQlP/E8gdd1y0Tnt70ilG5dj8eHruo+knnBOIAnqMcHTSCtly1Ovb7RXufAdD+SlExWD0V" +
            "u7630lmaIEfT9ZPKCTrraAXnRGIAfi7RQSNQ5QRv9P9uU6/ciOQB+gurSiz3LTgndr1pLEOoYgJxAM+JOACNEFMnmHf92uZfk2K/" +
            "7+2JX98uUP17e3oLrkk8/fsV65v13r19ndF2JAYQYomMCtMM36vrzUaekA8r1qyNXa/KGBLiAJ4zHAOolE/RPUWdc697EgBw783j" +
            "AABvfnoSALBn99vnZ1xXYRRz5939MzDSD9Qve3Y8BWCk3/hVDvUzOYE4gOdErgK48lc/vhAAcHxgOwCAXxqMWo5PrQmZoOoH6ifq" +
            "N5UTEOIAnqOdDYygtgBxgDxpYcVJEAfwnMQOIDFAe+DIAMQBfMfYAWbe8DoA4PzpF7BvhseeOECuxHsA9dOhL+432oo4gOckjwEa" +
            "yuWWDlAqV34FgHqtOjnpPn2E2mvfV58DALqnjA21W4t+SIQ4gOdoHWDfrp2m2zKKAWhkE/VadaLpDv7PlMqV3+LWd08Za9U+pv0m" +
            "DuA5ueUB6rXq2QBQKlf+AEbObTTy6Xvf4O0x54obAejbQ/IAghMKmwvYs3MbgJAT/AEA9Vr1rMR16kBK5cpxYOT4Y2jdnjIXILjA" +
            "IgZoqJatMoHkBK9tDO5sIWUQ9Vr1TJvtthulcuXv0cstlE+0bM8W/ZAIcQDPSR4DqDFygHqtejoAlMqVE8CI8glannvtfDTL/T36" +
            "/zoNOk6d4kdF/7kepziA5+Q2F5CUmNjgxOjv67XqOJPtXLxh1UkX9flu1Qaj/ZXKldD+DM71HKN2lLkAwQnOYoA5Vy61Uhqd60nx" +
            "KnisQErrnhrcjnD89vjbEmbferlNtSKonOSsD34GABz+Jfi0UHwI23a0RRzAc1zOBeTCsgeCJ15MWD4XAEBJA1dKV6HaPt28OwGB" +
            "A1E0b+sEtu0pcwGCFRZzAW7Cz+lTzgMwohh+jues3B88uoOUzxV556wbrepBvHvATrG8HuQI17+2BgCwfdn6lv9Px0/tYR3OW/6f" +
            "OIDnuMwEpkJ1NUDKJ0hxz84zezrZN78dMCrHHSStI+z/6GsA5k5QFOIAntO2VwFc+R8/+7rVdi6bOCu0nJcjJHWCtO0oVwGCFYXH" +
            "AOeyqwGK8glb5asgRzB1AoIcwZUT/LlpD4CR4y8KcQDPcTkbmAqu/Kwze3nDnYCOt7HlJyfbl9lAwQqLGMDtdcA/iy4MLZNS0mb2" +
            "ssI2FiC4E/yzKLjb+owtP6asmWQCBQsKywOcUCifQ9E6v563JWn0nxVRJwja43RLJ5A8gGCFyzuDMoUr19QR2kXxxuT8gwBxAM9R" +
            "OgA9G3jH+8+F1qc1gH8Xm537HywvNNreK7WtCWuQDh79f3mTWaZSlefgscCJZvuc9n6yWEDVD7o3i4gDeE7EAVRv1MwLU0URKqfI" +
            "yhmS1o8rnyDFZ5Xx3LR2sPnZuj/FATxn2AHoadIqB6DvL71yVWh9w9VkgGO4MyR1BNMYJCuStiuVN+3HrmnB8YkDeM6wA9Bz5BeM" +
            "mRBbkL6fPLHHakcn7wi/lSvv2T5StM4JXCuf5v11s538aoDaa9x7g4n2Z9qPhDiA50SuAvoObgwtUx6gf823ALJPBF79WfCM26TR" +
            "tikqJ7Cd3TOFnICOzxTT9uXllq8LHOS6xY+F1osDCCGUmUB618wt89nTwXOaC1AphTtD/dfjseVKk1s/bMxW8ab7S6p0JbYW0IS/" +
            "9Y0jDuA5bXtfgApS1ofzXm5ZjpSqcwJTVMrn39+2+yEn+yNSGoAWcQDPKfw3gUnRKX/p1G4AQN8vhwFEnUB3buZXISrl8/3w+rlz" +
            "gmw9QBzAc9rmvgBbSImq9aTQpFE5L2+6H9eYtq/cFyBYIQPAc2QAeE5udweP2TwAADi1ZAYA+1/EUHRN0Tade/k5mtanjcaH96fZ" +
            "Dy+fFGoPgtora8QBPKfjMoGEygn49873p4j2i8oA2pYnxAE8p7DnBKrg50JdjOBaeTpy21/SdpXnBAo25B8DvFMLPu8qA4gqnmN6" +
            "taCbI7BVblbbJSLH32wfiQGEXNA6wCfb3DzDRsgX034TB/Cc4mYD+2oAgK6l5ZbF0t4/4CwTqIkFksLP/Y1me9gis4GCFYU/KbSh" +
            "cIK0cwSm2P6Cx1XOP63y0yIO4Dku3x2cinPnhO85HKodiS130cM7W2+oHih6SSmYdRyv23Gz/PhbP2pZbAmC7zfXB4zKf//StbHr" +
            "p7HjPNL3g66GRsi7gwUr2uYpYUdW7gIATH/hmpblSFlaJ9BASubL5By2qJTPoeN1hlwFCDa03e8BDjeV0W3pBGkVrEO1fVPlH3at" +
            "/CYyFyBYUXgeQAVXisoRbGMCV06hU35WineFOIDndMydQUOPhJXU82LYEVxdHZiiUj6vZ17IXIBghbED3LfgHADAuzuyvQ6o1QeX" +
            "GJVbHL6On7lq/mYAOHrPRQCiGTdbZ+BKP7pvKPij+Xlowzaj+nLKpd7NVhVSEvQD9ZMp4gCeU3geYMBQ8Tq4Eg81P7kzJCal0lVw" +
            "p5uR0hEkDyBYUfhcwIye8MgfGHLjCIRr5bqCH3dRLw8WB/CciAPQkyTpqdL8OXPvzH40VN51GqCXK0PBoGOncIVp/V23G22P+on3" +
            "G39CKCEO4DldfEXPpPGhwUlOwHl1/bpsaiRYsWLN2tj1XPlDx/4K9bk4gOdEYgAaIY2jWxsAsOWq1bH/uGLvMwCAGSwmEPJlYP/z" +
            "ANT9NOoNIRG3B8QBvCfiAKR8U2gEUtTJeaP/d5t65QYpRBUlF40qt697HyCH+pU7gTiA50QcgEaIqROolE8knZ3Ki8HqKQAjb9ei" +
            "d+z0VjpDE7r3AHAkBhBiiR0Vo1E5gSpj2O6QYlTv1aN3JrX78fAMnypfo1I+IQ7gOVoHIHgUaZoxbFd0DtDuqDJ8qmhfhTiA5xg7" +
            "gAruBJ1Gu+cBdPDcflLEAQRBELzlP+SxFdqDnpylAAAAAElFTkSuQmCC"
        case .boss: return "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAYAAADDPmHLAAAKp0lEQVR4nO2da4xVVxXH/9P4oZKW1jhSrhI6kAZfFSshFBjQ5opG" +
            "p5oYNbS11DRV+zBNA4OgUDImEzro4AzGkBaxbRpphRJsmqhoDL2hMtApabBR46Mh7UBobh+YPtT6waTXD+eumTnrnnX3Pvvsc+6Z" +
            "7vX7MrP3OXef/Vr/vc46L0BRlHDpylrA3EtnNXxUpFPUTz8EAKhccXNH6+HKS6+/lWkML/BVEWVmYj17GucPNgCgq3ttF9Bq+WRJ" +
            "M4WbFt2ZmL/vud0F18QNrlikBHycTKgCBM67TDvQjOJpmoFk+XfffpfvuuXCPXt+YrVf2dvDfRdpnExKoAoQOOLsoBn06NKtiduv" +
            "e2YIQPktReJs7e3E/PnVmWUTpGimcZKUYGa1VvFOiw/A1xITNAMlJXjwyJsu9SqMljjAkY5VJZFb1sxOzLf1ZQjJJ1AFCJwWBaAZ" +
            "YqsEn1pCa89FidsXzU7OLwtk+Ytmv7+zFREYO5mcT/3+5Kkhq3LUB1ASaZkVthG++7YP5lOjghh86HkAwKHtHwEAfHXbXwEAAzcv" +
            "7FidsnDHtoHEfCliSKgCBM7kbJAsn7x78jpXf2ILAOBrX3k3AOAXv/wvAODYnx/5QJaKVHqqLwJAfaKWqRzb45Dlc0gJiq5H77rd" +
            "qY63+mM3vggkjMMfdwBoHTdJCVQBAqflLIBb/tYtawEA/zkzZiorObSWkmlKUPFRnomrVqwEADz71Am+yUt7OJWean16unfdbq/t" +
            "pHGicaNxlO57UAUIHOPVQA4PDkxLe7EYWhPJUuoTtct8lFvpqb48vXyyfILSh7ZP7p/r8cnXgGO/tRmHVKgCBE5qBWiD1zXz9BPf" +
            "BDBlOfWJ2vtcyqn0VF8FZMvnJCiB0/HpuAS1pyhfwxZVgMCxVoArPn0/AGDhRXGntTG1+OQyk6cpQcyi6hO197b7XaWn+k/AbPnn" +
            "7z4FAOi+Z0ksP0EJXvV53Gm4+QCN5DSNE/WbCVWAwHE4C2hI6VzXMr6GkqXVJ2rvafc7k+XztKQEQHuvvdJTfQ1IZfltyzPRZhxS" +
            "oQoQOEYFSPBaJQrxZsmyBvoOAAAqPYtfA4D6RO2SKF19A5DXQLL0y0fnJ24/05+sBNN8kcTjLX7sYFS/S36ftkm59JvtuKkCBE5p" +
            "IoH1idrFAFDpqf4LAE4/kbyG/nwkfu/hQN+fEP1usZXl2yL5BNOUIGb5xJff+CwA4DFBCaZdbbw4VYUYGglUvFDaSCCHWz6HlABI" +
            "vluWLNlWCbjlc7jlc0xKgA5HAAlVgMBJ7wMIESjkPKO/vjGybEkJaLsJsmzy9qXtJsiyydKl7W3I1F9txiEVqgCBU5qzAFu4Epgs" +
            "v/a3OQCAZSuvieVfeO/axP3/zdInTxwFAFQ//Eri/lwJLCyfyKYAhrQtqgCB43AWIM49LwpAz8IN7WjvZQMHm/vFc+8aPhRLL7MO" +
            "ySdDyiEpA7H08Sg+YPecDoDM/eVHA1QBAsebD7Dsozf8L2n/Xx3bF0t/cfVNbcv/zIp09eEWnzfc8onlX4reOTT+uN07hqi/0vaP" +
            "hPoAihM+I4Ex+Mzm+dJMN71PYO/u6KlY7tVfNu+DVvV6+dw/rPZLC6/PrXe29wZc+8c3qgCB4zMSCAD49VjyzObQTKc1dXDzAwCA" +
            "ebOSb8MfGP4GgClLs7V4Dv+drSJIaz+H6re36QpQu4i0/fOFVXZKoJFAxYncfABbyGIGhqM0txhfli9B5bn6Bnzt5/lSu2whxbBV" +
            "grSoAgSOz2sBAIBrmzP1N5ZrHcEthuf7tnyOpAS2a7+E1K60kBJcKyiBxgEUJ7wrANHXnKmHHZWg7KStp692kbL2MSVQBVCc8Hk1" +
            "MJG+VesAAIfHHrYqndbcmaIEafHXPr0aqHjAeyRQ4vO9kRL89ridEnDIO8/rbCBtHMC3UtmWR/3I0Uig4kThkUBJCWwtwLcSmCyf" +
            "6pM1HmAq7/ub7m/+F/3l/SNZflZUAQIntziAic+xGT240+6NFgRZ7lVLku/Lr79ypu3v0iJZblZfYGDS8uPw/jGhcQDFCVEB6B2z" +
            "xw/Eg9i+FCArkuUTlTmXAwCePZX6eX2r49GdSVN3/gw5Hc9X/0nlmL4sogoQOC0KIH1RsyxwSxxfnvws3/LxU7H9XZVAPN7Dv4ul" +
            "fR3PF3sGzjb/th9PVYDAmVQAepu0pAC0/eNXborlN1xDUCmRLJG/6+dM/9nYdlfLLOp4vvqPyrEdx67u6NlIVYDAmVQAeo/8mguS" +
            "v/JF2+dc6PTKXqUgbMeRUAUInJazgH3PxZ9tozjAkebbrfKOA6SNrNEaXBRZj8cjiXnFAW4fjHyV3us3x/JVAZQYYiSQvjXTd828" +
            "WH5eCrD1Oz8DAAz96FtW+5O3bYoD+ML38ai9vpDGgX89jKMKEDgdfzLIFjqf5ufntpYnnY9L5+t5Ha9sqAIETmH3BNqyZWO0Nu4Y" +
            "idL8bECyTImslujreOT9U/t8o/cEKk7k/lxAVqS4gMkyTZbPf2eK3bser/Vewrz6S58LUBzo2D2BJr63cS8A4AcjtwKQlUB6Z1Be" +
            "cEuX7hbm+dSevNB7AhUnSh8HsFUCW0zefNY7eoq2/KyoAgROaX0AE76e1PEFr893C7Z89QEUJ0oXCeQMj0Zrv7Tm2yqBbSSP72/r" +
            "C/D6/bAZydzcX4wSaCRQcaJ0ZwFk8YStt5/Wwm0xlUtxCA7Ve3g0nl+UItiiChA4RgU4fPRcLJ3XWcBOw1pvgtZq7hNIT/X6yjfB" +
            "20OKsMmzEvBx4OMmoQoQOB27Grhz9LZY+p36VjAOtXMn8w029f80Y8l6NVBxIPdI4B/G98fSWWP5ZYsAEmnbxfd7cjxKf3L5DU7H" +
            "10ig4kRukcBjT+9PzM9q+Rs3xNfKkV23JexdPFSvkV1R2rWdpJirr06nBBoJVJzwHgmULN8VyfKl/YrO53AlINIqAvVjWiVIiypA" +
            "4JTufgBuaf0Gyzdt7xS8XqOOvgEpwSqDEuhZgOKEdx+AZuqYoy9QVovOCrXLVQnGLJUgLaoAgePgAzTaponeq68HABx/+kCq8mmm" +
            "0+/faWzYsAcAsCujEvD+kcbBhCpA4FgrwC1rZgMADhyN55siUCuXRTP1xMl0SmAq9/nz525MVWBBLOye94jNfuvX72n+F/3N2j+U" +
            "pnGyRRUgcAq7J9BWCeYuXFVKy7bFVpm4Utj2D+3nC1WAwCk8EriiOYOfYjN9plt+WrhSLGgqgtQ/KwyWr5FAxYkWBaA3SdJbpfl7" +
            "5vZ/qN/LgfmMJgt4oaTevW8WGM4WTBYvQePEx42/IZRQBQicLp4x99JZseWElIBz3/bBfGpkybd//JdSKsW966+0igP45o5tA4n5" +
            "3PJfev2t2JirAgROiwIQjfMHGwDw6NLkZ9+ueyb6StYCTz6B4sYLf48eMDCNU1f32sSxVgUInJazALJ8W2gGktfJefDImy71Kgzy" +
            "cSQvudNIsX3T9wA5NK5cCVQBAqdFAWiG2CqBZPlE2qtTRXG29jaAqa9r0Td25ldnhk2YvgPAUR9ASUQ8CyAkJZAihmWHLEb6rh59" +
            "M6ns7eERPileI1k+oQoQOEYFILgXaRsxLCsmBSg7UoRP8vYlVAECx1oBJLgSzDTKHgcwwWP7aVEFUBRFCZb/A7vKurDUrWmhAAAA" +
            "AElFTkSuQmCC"
        case .material: return "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAYAAADDPmHLAAAJtUlEQVR4nO2dXWwdxRXH/zcYCm6+CFSyU8e6piaxQSAaIpG2qQqO" +
            "BQh4CZAUpWoboUpNEI1ASKhxrVvhGhNVqqAWgrSq0kAECk5AfYA8IIemUloSKaUoUhMT3DqkxnbbEJKgOAkOmIfZY3vn7tydmbu7" +
            "cy9zfi/37uzHzO7M+e+Zs7OzAMMw/pIr9wB182snkyiIK0YHtwEA6pvXOS2HLWOnxsuqw1lJFYSpTrRbz+SJvkkAyF29JgcUWz5Z" +
            "UrXww8UPR6ZvP/psxiWxQ1YsUgK5nuJgBfCcmrgNqEXJy9QCyfJ/sX5j0mVLhSe39GptV+nnI/suqnqKUwJWAM9Rtg5qQa8s64hc" +
            "//2DPQAq31JUHH/r88j0xrbqsglStLh6UilBdZ0tkzhFPoB8L4mDWqBKCbb2n7EpV2YUxQH6nRUlkgfb50am6/oyhMonYAXwnCIF" +
            "oBaiqwTXtj8T/Lsmcv3svF3BsoLKPzt/k9NyqOgbVKQH5X6//xGt47APwERS1Cp0I3zPd3elUyLGig2dhch0VcSQYAXwnCkfQGX5" +
            "5N2T19m88mkAwGO3ie1+8+c5AIDBvzz99XSLysyk+XuPfggAj932iVgO6mVwz6MAputN7uVQPZMSsAJ4TlEvQLb8jk1rAABnP9gn" +
            "NpiUOgfTy9GhNSYdFPVA9UT1plICghXAc2KfBhrAClCFsAJ4jrECyOHBGcusABlSoh6MYAXwHG0FaF75BwBA7aIbwiu4F+AGRS+A" +
            "6mlwz0+0DsMK4DncC/AcVgDPiVWAd9/+WzjhSxYJ3Dl6y+mZy6vrD8xzVRYj1PUAIKLeFLACeA7HAQJW1x+Y47oMJnAcgEkEb3sB" +
            "9fm2swDQ+/ZZAEDruoFPAODItpavOixW5rACeI65AnxJegFk+RG4OY+R3nMAgIUbr9DaPqYXoAsrgOe49wFGei8AABZu/EqCZYll" +
            "dUt4ecaYWtdKlmn+rACeYx4HkO41k8n5AJm0/Pp82wQAjH4c7QO0rhu4AABHtrVcmkV5MK9lQvw+RylCEU8PlMy/RD0YwQrgOYn5" +
            "AE3ffnjCZr+hXYvL2j8t0ioPne8U05YfZqQ3lH/T/UfTKA4rgO8k2QswYuif/dKy+G26vj2V/M6PHAZQsv8f4vJgFrHzCc8aJlsy" +
            "nXfcdmnBCuA5SUYCIxl6dYnR4YvukQFN971ndJzEsPSudWm6biWA6etkfZ7cC2BsSN0HULXoocNm2zPpwArgOUlGAo3It7YBAI69" +
            "JoLy+XsHrI4Tx4UxcdzlneHJdnZqZnf5kp8BAM4NmM3KZUq558+RQMYKZ3GArFl7d73rIlQkrACeU/UK8MT+10PLv1x+j6OSVCes" +
            "AJ6TeiQwjvyqI1b7XfhvOF5QKGwGAOSC8tB62fuXKWx6QSu/K1rEXDvnjvzWqJyZwb0AxoYk3wzKlM3Hoi077fJU6ifS+M0gxgrn" +
            "PoApn/4v5jn5Hd8Vvy8KHyDx/n/G56sN+wCMDUoFoLmB/7rj15kVxoQfzwtbNo3r//RFMUdOnPdvS+11jwAAxg8/AwB4vfsfofX3" +
            "dH4zlXxtifuyCCuA5xQpgOqLmq6he7/K+88a2RcpFH7lqCTRbCkcD35L1ycrgOdMKQDNJq1SAFrf+K0nQ+m2z6GTJu17v8z8W6PH" +
            "87u6HpSvbj3mrhazibMCeM6UAtA88u2zZkduSOsv/dq1qRdqJhP/fx8AcONrfUb7uXr+f/Ml9wEA/v7Zq07y161HghXAc4p6Adul" +
            "N2EoDtDfqRjGmxKy5a9dujTT/HW5YXXwR/pol2slWN/VCAD4zgOPh9JZAZgQykggfWvmrlsbwiscPwuQqb9STOqVlfcv07pKjCdo" +
            "UW2Q1fVR5CN/9U2GFcBzKm48wMUTwpLj7v0vnB5NOOd0uLnmfgDAwYu7Us2HxwMwVlTMeICLH/0rkeNk3f8/tfch8afu5yW3W0ZK" +
            "MLEznYLweADGBufvBciWbxrxcwVZPs02tqpV72mgfL41V30j2YIZwgrgOc4VQIVu5O+yH4mvY+3vbg5SouMBSfkGLStuF/nttdt/" +
            "eeAr1DT/GwCwb19Y8bJWBFYAz3HWC7h4UljAihXiubRsCUnz8hvhuIGpIpDly+je+4n9Y+INphXN4rzp/Am6DjULrjE6LvcCGCsq" +
            "JhI4pQT3BhYh9QaSfhooK4IKleWbMmX5ksWrML2uHAlkrCjDB8hJy+ny8jvvhJbTHh+gsnzqbbz5e9H/Nx0N3LAwH1oeHjkWWpZ9" +
            "okuubIo5Ynn1wArgORUbB4hDVgQ5HmA7PiCpez5x+9K1AID9uzcnetykYAXwnFgF2L13ONEMP/t4CIC+N2zLdGSwNDS+n2L7uhG+" +
            "fX8q/fSSLD8O8glkX6BcdOuNFcBzypgpNCctlwdZwgNrxCjWHUE8wPTpoGr7Q8Hx6PjTHBM/UvqOPjEaunDXIaP8Zcvv2n2jIl89" +
            "4q9vefXACuA5znsB256YG/w7GUrfERgyWa4K8v7p3cBDwW+5kMV29QkLNlWCcpHjAbPm51PJhxXAczJ7Gvj56Q8AAA+2C4vv2DS3" +
            "1OYY3CMsu+cpYQHjC9YDABoaGiO3H7a8x+pC93IZer5PsX65v0/nIStc5+8WhJZjewNx15l9AMYG5z6ALcPDx8vav/unJyPTZcuM" +
            "997FB0/zENvVntwCAOjYVNp3ofxlhcsaVgDPcTYegFq+ylJovYyt5VebZcrEXWceD8BYkfmYwKPn7wQw7fX2PLUlcrtKsTxbbBVO" +
            "7g3I8YDc3OheEPcCGCtS7wVMnhH3bNXTv6wt3dYydZHPp9IVjhXAc7QVgCJ4fzxg5wOkPe7fnOjybO0/I6WkNVey5XFV1ztIp3rS" +
            "hRXAc9KPA8xZFJk89p/3fmCad5L07Bp3mb2SukVLXiq1XnW9OQ7AWOHsWYDc0l0rgiviLD5tWAE8p0gBaCZJmlVanmdu602d4R0S" +
            "GhNY17BYyxLGho9WhVLonk9ib1YFx6F6kutNniGUYAXwnJycUDe/NtQkSQlknu/uSqdEjBUbOguR6bLlj50aD9U5K4DnFPkA1EIm" +
            "T/RNAsAryzoid9xwsAcAUC/7BEymjL7bDUBdTzO+EFKk9gArgPcUKQBZvi7UAsnrlCmOrVcWZCEqL9k1qth+3PcAZaheZSVgBfCc" +
            "IgWgFqKrBCrLJ0yfTmXF8bfEaF76uhZ9Y6exrTpsIu47ADLsAzCRRLaKmaiUQBUxrHTIYlTf1aNvJlX6+cgRPlW8RmX5BCuA58Qq" +
            "ACF7kboRw0olTgEqHVWET+Xtq2AF8BxtBVAhK0G1UelxgDjk2L4prAAMwzDe8gV8k6M6nD+rrwAAAABJRU5ErkJggg=="
        case .equipment: return "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAYAAADDPmHLAAAJuElEQVR4nO2df4gV1xXHvxuq0dVd17gF3/qDpd0kJrGltIulsdB0" +
            "a6CE/iGErqU/Qgj5w2SXbQuloVYkSCqk9I8imvhHkKJNqZaClBIKNZsUmoSkEkprU2Ns2fjrCVVcNa5GIds/Zs7bzHlz3r1z586b" +
            "ed7z+Wd37tyZd2funO+cc++dewFFUcKlK+8Jlvd1z/ooSFnUT/wKAFAberTUcrhybnomVx3e5qsgSmdi/fTMnj84CwBd/aNdQLPl" +
            "kyV1Ct+7azw1ff/xXW0uiRtcsUgJeD2ZUAUInE+YMtATxbfpCSTL/+nmCd9lK4Sf7dlpla/q18N9F6meTEqgChA44tNBT9CB4S2p" +
            "+zcd2QGg+pYicXLyo9T01SOdZROkaKZ6kpSgs65W8U6TD8DfJSboCZSUYO/hyy7lahtN7QCHSytKKo9t6E1Nt/VlCMknUAUInCYF" +
            "oCfEVgk+88Bz8X9rUvf3r3QtWnug8vevXFdySdL5wzEhPS73P1990uo86gMoqTQ9FbYtfM8/s72YEilOPLF1W2q61GJIqAIETsMH" +
            "kCyfvHvyOtd+ZTcAYOzBKN/uPy8DABx97dkVxRZV+Thr1z91BgDGHrwQbcf1cvQvYwDm6o1HOVTPpASqAIHTFAVwy9/yk1EAwNX3" +
            "/xplmGXBwdx2etOaUgxCPVA9Ub1JSkCoAgSOsTeQwxsHPratCtBGWtRDJlQBAiezArR49lQBXDi7838AgIGJT2Y70I8GqAIEjrUC" +
            "DH3tBQDAHbUvJHfMPXgdqQC1wZELAFCfmlxWclGy3T9BAKieTrz8uNVpVAECxyEKmJW2K60AtcGRi4b9F9LS61OTSwsp0JI1UXmW" +
            "UG8qot+/dMzq91rUQyZUAQLHqAB/f+N123NVQgFqgyOXbPJJvZy8pUxSjvrU5JJMBTu7M1muOcvn+ZK/NzCR7XdibOtNFSBwsrcD" +
            "yOFnWxSgNjhyJUv++sWr6Tsu/C41+Td/OpLY/vbXh6VytFSa+tRkTyJhYKKHZUm/juZ86XhqClQFCJzKRgG1wRHBdNORLP38lZup" +
            "6f2W5+WKQEjKQEhKVZ+aXAQAuHQs+nt2Z1TwgYlFlkUCoFGA4gmHvgARJwWoDY5cczmOW7xk6RLn528EAPT3zAMAvPLmvzMdb+sr" +
            "cLiy1V/fSP+WEkWpAgSOQxTQ3hFBWd/ttry77/7ob7w9P/57Y3if0/mcfYX7DwEA6lMTGfsCxHrIhCpA4FRuRFBTC10cr9M72xWy" +
            "eGLHrz8PAOhd3JdIH8cjiW1XRSBsWxyR8f7piCDFC95GBK354g/zvZQ9wS2dIIs3sevQSGKbKwKRVxk4+e+f+gCKAz77Agpl4Xs/" +
            "Smxfu/MXAOR3uy+4IhCSr7Bu3h6W88t2P5T3PmpfgOKCzyjAD8u+CQC4+vb3W2YjRchr8S88ex0A8PhTCzIdR8pAxwPc8iPoS523" +
            "bm5ueb6SBEAVIHR8fhdQCgd3Jy13dOy6kLP1cbZKMGfxvilHA1QBAqeyUQB5+dz7N0GWLSkBt3yOpASulm969zfQKEApg8r7AL6U" +
            "wGT5nLzvemvLb6A+gFIC2dsB/HRDW5PV8jkmy//jwy8BAL7x+4dy/Q6HWgRtlSDvfXQ9XhUgcCrvAxQFWT7f9q0E9qgPoJSAz1HB" +
            "heAaBUiQpW/auyN1/4GHo3n38ypB9iigHFQBAqfyUQAh9f9/7kvpI4A4/J1vm9+kBOJXuMPZFECjAKUURAWguYFf++3P2Z5yogBp" +
            "rB9ZoEkJyJJtlcDZ8p0pJgowrSyiChA4TQograhZdbIqAXn70n7T71SdPdtOxn9b16cqQOA0FIC+YJEUgPYPrUv6BLMFhQH9Nw4l" +
            "t7/1YwBpPkkSslAaKyj1BXCfwLflf3XoaGr6KyfWpqbnvY90vG09dvVHs4mrAgROQwHoW7UNty1OzUj7F91xb+GFasXdj0SWKEUF" +
            "xJbvvg0AGB2zUwKJrJY/98VQugIUjW09EqoAgdMUBew/viuxTe/cw1vfiVOKbQeoLY2mypG+qiVslYDIOjKIxgSOb7TKbv2toDxf" +
            "gN92gM3bVwMA1se+E6EKoCQQWwJprZmHHkgu/em7L6B76T0AgJmLyTl66EmlGUKyzggifTFkUgI+Gpi+ABrfOGmVTnBvX7J8uv6i" +
            "+gL4qm8cVYDAqcx4AEkJTHBfwPZbQa4Epi+CmuYNiC3fdZ4Aut6yUQUInMqNCexeGq1CPnMxWja7ERUYfAFSgi3IpgRZvwrOavn8" +
            "3U/X578XVccEKg50zIigopXARF7LJ4q6XzoiSHGicj4AsbDvbgDAtel3E+m2SlAWkuXT9RQ3gkp9AMWByrQDSLgqgS9fwPbdb7b8" +
            "aqIKEDg+ZwsvlIVL7gIAXLt0PJFelBLktvy4vG0Lk3S2cMWF6s0TaGBBbFnXmRKYsFWCvG38VL523xedJ1BxorKzhJlY0BsrweVI" +
            "CdrdPsDf/VSe0qZL0JZAxQWjArz06mmWUhEJEMgaFfCRPa5ef/n3Ifn7zfWWjipA4HRcFMC5vfdOAMCHl99LpNsqwXisBK6WT79f" +
            "9n3QKEBxomNaAk3c3jMEAPjwyolEukkJ1o/9DYC8cqho+fHvVeX6tSVQcaLyvYFZcVUCjtHybxFUAQLHIQrws2590czv+TQA4MaV" +
            "/3g9X1Wv17VcqgCB07F9AbbMXxwrwQeREnBfgMPf/XR81a9T+wIUJ265KMAWrgRyG/+tjSpA4NyyUQBn3uJPAQBufvDfRDopgZS/" +
            "U65PowDFCWsFeGxDLwBg/xtsR8kGcurM0e+4HLe8r/vFtPRz0zPR+aazzfK1asXa1PO1jbgeqJ5sUQUInBzfBnaxbb+cOvMvJ8u2" +
            "hSydlKBh+Y7YKtGqFfd5Vop89aAKEDiVGxF0umDL5+S1/KyQsq30rAQ6IkhxokkBGvPzxTN18nnm9n326Thn/O7xPCJm5cC9LwLA" +
            "6bPvtNUy2wVdn7/7lqwHqideb3yGUEIVIHC6eMLyvu7EoynN2fv8M9uLKVFGnvylWzuAb577QbntAE9s3Zaazi3/3PRMos5VAQKn" +
            "SQGI2fMHZwHgwHD62jqbjkQrb65q+ARKGZz6x9MAzPXU1T+aWteqAIHTFAWQ5dtCTyB5nZy9hy9nL1UbIR9H8pLLRmrbN60HyKF6" +
            "5UqgChA4TQpAT4itEkiWT2TtnWoXJyc/AjC3uhatsbN6pDNswrQOAEd9ACUVMQogJCWQWgyrDlmMtK4erZlU9evhLXxSe41k+YQq" +
            "QOAYFYDgXqRti2FVMSlA1ZFa+CRvX0IVIHCsFUCCK0GnUfV2ABO8bT8rqgCKoijB8n9U3C1L4Gkk3QAAAABJRU5ErkJggg=="
        case .weapon: return "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAYAAADDPmHLAAAKu0lEQVR4nO2dbWwUxxnH/3aTpqENVMWkMS+usazUiqBNHSsv0NLg" +
            "UCmqmsQJrWmgiaKoqiCqaD+0VkMoqih1qjaKCo0gqqIqgkDAwaohqArBEPMWosZ1iYMigqhLCNgmHE1Mal5brh/2Hp/3uZmbnb3d" +
            "273s8/tymtm9u7mb/f/n2ZnZGUAQhORSVugH3PD5MekgChIVA0efBwBU1j4SaTn8MvjRuYLqsDyoggilieerJ51qSwNAWUVzGZCr" +
            "fFJSqfDQjT9W5q878kyRS+IP7ljkBLyeTIgDJJyrTCfQFcXTdAWS8p9YuDjosoXCb55d5em8uP8eHrvo6snkBOIACUd7ddAVtKlh" +
            "ifL4vO5WAPFXio7ju64o86saS0sT5GimetI5QWn9WiFwcmIA3paYoCtQ5wR/7jzrp1xFI6cfoDOyoih5dM5YZb7XWIbQxQTiAAkn" +
            "xwHoCvHqBDPvpLbnc8rjNZPV+XGByl8zeWLEJVHTdVidT+Xe39Xq6XMkBhCU5FwVXnv41qxYHk6JBF8sWrpMma/rMSTEARLOSAyg" +
            "Uz5F9xR13vHNxwEAD3/rWgDA2h3nAQAH9q+fFHJZhVHcMXPBSSBbD1QvB3Y/CSBbb/wuh+qZnEAcIOHk3AVw5S95vBkAMPzePucE" +
            "fm+QTau71gQ7+lcNAAAmLq7Me56mHqieqN50TkCIAyQc42ggR28A4gABk/f/zFMPVogDJBxrB8hDJA5QWd14WpXf/NgKAMDKlhkT" +
            "ilqg4CjK/ykOkHA8O0DtXc8BAKoq3cFpOuC7gMrqxjM255PSibbVSwEAK1tmjA+iPEVjXJ3zu8etphzH2YYOK39HOq1OUz0d3flD" +
            "T18rDpBwIosBKqsbP1Tlc0V7peneu12vwNl43pX0r1L+7lHK5+dbOaIt4gAJx+gABw+87koX2g9QWd04BNgrPavs/MyuOzvO6oOL" +
            "zcTFuvIN2ZyfxoIhd9oNrzcd4gAJxz4G0IWfBd4F/PIX7id13n7nqNX759/dAAAYOKaZ7hszUuX1H49OVwz1XAcA6F/l5E9cfF3e" +
            "D9DXgxXiAAmnaGMBldWNw0Bu21+o8hXE2gFS5fXDo9PZ3zv2YwCYnZ0ELGMBQviU/FiAgriUIy/c6Tq2vgIAmP2DkSwZCxDCxz4G" +
            "0Aefyiu2srrxIhBe20/R/6i+71g6QKq8/iKgVz7xkxec37OyxRADBHMTIA6QdEo+Bnjj9noAQOqJHucVPRcB4Esbn7o6ivJwUuX1" +
            "l1X5XPnEypYZRS23OEDCCawf4Jbb5ruu9P5TgwDMbb9fbr36WQBASnN8+J8bLgPArPnbAvk+W7a/6TzU9+vf5l9zaF+7+/gt7c8o" +
            "HcOE9AMIvvAxFmBIF4m/XV4IAKjBj5THZz0YkfK73cqnUUze5u/bHPBqZHIXIPghyLGASHi6/gEAQOvcYwCAtWu6AQBj+5yVSYag" +
            "XmEjaF71qHwi6P9NYgDBF0H2A0QCKa32LqcHbdl3bwYANM+6EQDQtucIgPCcwFb5e4Nu+wtEHCDh+BgLSOdNmyCl8P6A6TfVAghk" +
            "PoAL7gQfpfNPtPHKjr+/q8zXKX/PS38M5Ht12NYDIQ6QcEKLAW6Y8EUA2Sd1/M73jws6xZt6+sJWfqGIAyScIOcDRAo5zPKM49Dd" +
            "wMhxFgt8eMVbLNDZ40/5u9uKq3yZDyD4ouT7AXRRtw6vTmBSvu5+v9jKLxRxgIQT+ViA3/t+W+VzuBP8O+MEO30qn4gqJJKxAMEX" +
            "kc0H0EXRpqeAdcqj/oa668dYlYOc4HtPdymPe1X+CCVmAeIACUfrALQ28P6Nv3Pl+zUArz2CXGE65dHnERPGOz2PZ/6XOZ5p20nh" +
            "OoJS/muboo3+dfVg2llEHCDhjKwdT6tIzylX7/DReeU/ALJKW3TPZwEAa14eVp6v4/SZU6607RgBKZ/KYWL8p5zH7XVOwB3A1MPH" +
            "iVr5vB7o/zXVo6wWLgAYFQPQatK6PXXp+PRbW1z5tuPQFV+43pXmbTmhW/+P3u/1e1P/dZTAYwKd8r22+bs22u3aFTb0f3itx7IK" +
            "ZzVxcYCEM+IAtI68ru2g41zBhaL7PO4MhX7vS939yvxSVz7Haz0S4gAJJ6cfYN0RdxRM/QCdS98BULznAsYzxfv9nq6DR5T5XPkm" +
            "dsZc+fz/Wbi8CgAw8/vumE0cQHCh7QmkvWa+fedk94G4PRqkoesttfJtqftgMwCg9yrn/vn05ZjuhKqpB77rG0ccIOFEPh8gKHZ7" +
            "VLyu7efRPymf4PMHPoiZE8h8AMEXJT8n0K/ydff7XPmcuDuBLeIACadknwvY05tf+XxUz6T83s2tAIA6w/wBgjvBqUvROoE8FyD4" +
            "IvIY4P6GC3mP/6X7M1afR7OMvfbw7dhA98fqUcNPOuIACSd2/QC06/VIOvPaMHcrAGCvoe3X4XUe/+AlOyfgscBgRLGA9AMIvghy" +
            "z6BQ6W6/FwBw3vJ95nn86vIPXnTm2vl2gsz7i4asECL4IfIYoP3Na1zpJZrziIpLHQCA145Oy3ueSfnb1680Fc0X3AkGiuQEEgMI" +
            "viiZtYJH7QcAAKjJ5Pf96k8AvD8tvP0FO+UPXLCLBYgcJ7gQshNIT6DgB6MD/LXrhCsdtgHU37/FlX635/cAssrnzK49BADoMHzu" +
            "K5bK5/T7dAIibKPkn8/rTYc4QMKJfCzAxJfrfw4AePWmKcrjw+/tAwC0znXSS9qrXccLVT7H1gl4LNAfdixgiThAwon9fIBJ1zpP" +
            "vT7Sd1h5fBvqXWnaN+BrTVsUZwfHyfOFOQG9PyhkPoDgi9jGADOn0CWtXvPnWOpc3vf/o+M+VzpsR/BK2E5gizhAwol8LIAzOdPm" +
            "H9NsCFhdYbcKGBFWqHLCMhbgBFUuGQsQfBH5fICvV/Ect8JNbf3N93UAAA5uaXLltz7Z5ko33+Z+X9sbn/ZYQm+cOOeU2+9dAb3f" +
            "NzIfQPBDZDHAlDGOsv229e8zxXw14wRvMSfQEVZM8L6lEwRVHokBBF+E1g9ASiRlEt8YafP93d/vPZ7/e+n75t2e/7ywMTkB5XMn" +
            "KzbiAAnHswM8OsfZeXPjAXc+Dz57tza50uQE33lwAwD7Nv/4sDq/7+TxBfrSAq35H/INjZpJVetHp6n8pHieHxRUD1RPXhEHSDiB" +
            "xQCkfJq7x9n24nwAWScw8fzr+RUeV3TO1MfS3CmiQhwg4RTcD8DbfBMmJ+g6kipJ5dvCnWJqgY4g/QCCL3IcgFaSpFWl+TpzL37l" +
            "Z67zp9/TAQB4++UmT1+oU/7uY57e/olh6kSm+IC6AqmeeL3xFUIJcYCEU8YzaOcQgpyAs2bFcmX+ww81KvPXrttlW7a8PPaHQ7GM" +
            "FVb/dFok0f2ipcuU+Vz5tFMIIQ6QcHIcgEin2tIAsKlB/bzuvG5nVa2pLCYgDmVigmmZGEEIh3/1PgXAXE9lFc3KuhYHSDg5dwGk" +
            "fK/QFUhRJ0Ezci6cO+u7cMWAYhxdlBw1ur59036AHKpX7gTiAAknxwHoCvHqBFz5HNvRqWJxfNcVANndtWiPnarG0tCEaR8AjsQA" +
            "ghLtXQChcwJdj2HcIcXo9tWjPZPi/nt4D5+uv0anfEIcIOEYHYDgUaTXHsO4YnKAuKPr4dNF+zrEARKOZwfQwZ2g1Ih7P4AJ3rdv" +
            "iziAIAhCYvk/E4F34nOQ01EAAAAASUVORK5CYII="
        case .area: return "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAYAAADDPmHLAAAIuUlEQVR4nO2db2hXVRjHn6kvwtKWjbJN1jQdCr60vVHM2QySvZL4" +
            "OWiKWMiUMFlDcg2joTPEwkTckBJTizlir4ZBLieiBUMiYqSopA5nBlpm6YtKf7347dm8557nd8499577x/N83vx2z7l/zr3nPN/z" +
            "nOee3QPAMIy7lIQ9wfTSyfkoCpIUv146CAAAz81ek2g5TLlx+16oOpwQVUGYbKLdevI3e/IAACVluRIAv+WjJWWFVdVvSdMPX9gb" +
            "c0nMEBULlUCsJxWsAI4zSbUDtihxG1sgWv57TRujLpsVtnft0dov7fcj+i5UPamUgBXAccjWgS3o6IJWaf7Ksx0AkH5LoRg+8UCa" +
            "Xrk0WzaBiqaqJ0oJsnW3TOT4fACxL1GBLZBSggP9d0zKFRu+OEB/YkWRsrZuqjRd15dBKJ+AFcBxfAqALURXCeYtbx/9q0yaX1ot" +
            "T08LWP7S6lkJl0RO7zCRPlruc8e2ap2HfQBGiq9V6Eb4Ore1S9OZZFjfJlcCKmKIsAI4zpgPQFk+evfodc599QMAAHh7YaEhfXKm" +
            "cNj5459VWC4r8xBzl70xAjBeD1gv579+HwDG600c5WA9oxKwAjiObxQgWn7rlhwAANy9erqwgzg2GN+Wh9YYOxD1gPWE9UYpAcIK" +
            "4DjKt4Ei+bGmVyJsswLESZF6CAQrgOMEVgD2AVICXQ+BYAVwHG0FmP3ypwAAMPWFKmqXVClAbU39LQCAgcG+p5Muiwmm5cd6uvTt" +
            "m1r7swI4TuZ9gNqa+j8U+bdk6QODfU/ZKVEwOluai5YfqOfKPgATBUoF+PH77zzb4njTdhygtqb+T5Pj9u1uAgCADZu6qPNKLW9g" +
            "sO9Jk+upoO4jt7hadaj0uRapBwDw1xsFK4DjBPcBaIoqQGdL81+y9PW7Pp4CAFBbUy/Np+ju/rBo/u83rgDAuBJQiApBWerAYN8U" +
            "nXKp7kMsd+++A6pTWvWtWAEcJ/FRAGUxKguPCl2FUFl20z+lhV8o/C7pfbfoeU+uGL2/umdUReRRAGOPEG8DfdtGCkBZ+p6ONmn6" +
            "xtZtJpcxRqUQP23olqajhYtKMGb5+hiNAnRhBXCcxH0ARLR4nNHStKxgYV3HGwAAoEPYL25FCIqBxYuwD8DYI7Y4gC6i5SM+JdjR" +
            "E8XlQoN9fASWTsFxAMYekfkAc15a82+xw5pfnCZNx75ftPzDp+uk+69aJPcJkvYFbCmB6rmOwT4AY0KUcYBQiH2+7v5Z+6JHUHSf" +
            "L8cBGCOiHAWEAvt0XSVI22jA4ijAKqwAjhNlJNAI9N7Rm0fLRm9fRLT8pL1/65av+3x5FMCYkBofAEHLFn2CtPX5QYkhYmgEK4Dj" +
            "BI8D5PNFt00R+3L0CXCcj5a//cvz0uN/G/oq1PXn1bUAAMC5/l2BjqMsu61hBgAAnM41au1Poft8TeuBFcBxUucDIHF592j54rap" +
            "EizqOeJJx21KCTRmBVuFFcBxEo8D6PLs/Ne08sP6AqmD4wCMTVLzNlDFlnU5z/aO/T3S9E0bvdsUYt9P5ev6AmLfT+WLvoAKfhvI" +
            "WCW1owBk9x555E+0fHH/1bkaaf6xb4ZGf9d40t/ZeRAAAD7a7E1Hlr8yX1HSbMIK4DikAuC3gc907/RmxDQKoCxfl0M9gwBAK4EI" +
            "ZfkqxL5/Ru+QZ/vaCq9yBPYFQo4CVCuLsAI4jk8BqBU1sw72/WGPF30B0ZIbhP8FDOr1R0XX1uHR3+L1yQrgOGMKgF+TphQA82cu" +
            "9q5PF9XbQCRs3y+CvkBZ6eRIzxsXQd8G6tZjSVlhFMUK4DhjCoDfka+b8IR0R8x/rLzceqGiJGrLp3wBJK4vm1Do1iPCCuA4vlHA" +
            "4Qt7PdsYB+hv+7mQYCkOEHXfb7vPRyVoXF2ltb/puwDTOEBTeyUAACxs2OxJZwVgPJCRQFxrZvmSGbEURPctni5HDvVFer6sIq76" +
            "JsIK4DipnQ9g2mfGbfl4vcbV9dJ83TmCFDwfgLFKZuYE6oKWiN8Kts206VV2L8BzAhmbpG5GUNg+My3ozhFsjqMwRWAFcJzU/G8g" +
            "I4f/N5CxSmp8AFvz6uMm6BzBpGEFcJxHLg4QFR2N+6XprUfWFT0u6BxB5X8HcxyAsUniPoD1efWWaalrlabv6u+IuSRmsAI4TuJv" +
            "A6OaV09ZoqrPpjA9TiTsHEF+G8hYRakAx05e8yZkfBRg6t1TWO/rDUcBvnojYAVwnMRHASKmfaZoiXHNB8g6rACOk/pIoGqc3dBQ" +
            "fI1eH2WFH9WKoLbBcucWVxffkSOBjE0SjwOYEtjyBXBVcIqwChG2fAjHARirJO4DKC2lrHj2pfvy/4KlmD3xb639dBUirKX3nLoA" +
            "ALL7CHZf7AMwRqQuDkAR1NKDnkdXGRCVQgS9flKwAjhOakYBF+8/rryyTajrz5l4N9Lz2boPHgUwRiQ+Crj4n8ryk4Uq35xJd4vm" +
            "xw6PAhgTtBVgbd1UAAD4/AezC20/MWJ2oMDIL1dfj+REIRm/m5vS/IpZz38RV1keButJF1YAx0ncB0BGLqfDsqNCV6kqZkakFOwD" +
            "MCYkFge4fnn4kbJ4U0TlK59ZaaQIHAdgjPApAH5JEr8qLX5n7uACYbUtw76nvMrb0q9fcVMRxOdg7FONHof1JNab+IVQhBXAcUrE" +
            "hOmlkz1tEJVApHNbu50SKdiweygTSrFv0/xY4wDr27ZK00XLv3H7nqfOWQEcx6cASP5mTx4A4OgC+azclWcLs3IrRJ+AiZWRs4WV" +
            "TVX1VFKWk9Y1K4Dj+EYBaPm6YAtEr1PkQP8dk3LFBvo4lJecNFRsX7UeoAjWq6gErACO41MAbCG6SkBZPhL07VRcDJ94AADjq2vh" +
            "GjuVS7NhE6p1AETYB2CkkKMAhFICKmKYdtBiqHX1cM2ktN+PGOGj4jWU5SOsAI6jVABE9CJ1I4ZpRaUAaYeK8FHePgUrgONoKwCF" +
            "qARZI+1xABVibD8orAAMwzDO8j/5v6BkDO7vgQAAAABJRU5ErkJggg=="
        case .artifact: return "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAYAAADDPmHLAAAKNklEQVR4nO2dbYwV1RnH/2talcUCbTeGXTfQlJdCs7vquuiFkqZF" +
            "2A+labjBgCk0aQBba8zGD0oECR8ooAGTNhtjbaukibIBAlnTqjFXpP3AyyqLtSvFlZekUFz5gMpKd7dK4+2Huc/uzpl57pw5c+69" +
            "cznP78vuOffMeZkzz/8+55m5cwBBENylJmkFU6fU5m10pFJ8dPZPAID6mT+vaD9MuXRlONEc3mCrI0J1on315C/vywNATd2KGiBo" +
            "+WRJ1cLPZj8cmv/i6WfK3BMzVMUiJVDnKQpRAMf5SlQBuqLUNF2BZPlPPNhhu28lYdtznVrl0j4e1Xfh5ilKCUQBHIe9OugK2tu2" +
            "MfTzlb3bAaTfUjguHPoyNH/aouqyCVK0qHnilKC6RitYJ+ADqN8lUdAVyCnBroOfmfSrbATiAAcr1pVQ1iyeFJqv68sQnE8gCuA4" +
            "AQWgK0RXCeYt2FX4747QzxtvNexZmaD+N976/Qr3JJxcH5Nf6Pfxo2u06hEfQAglcFXoRvh+t3VLaXokGPGrTZtD87mIISEK4Dij" +
            "PgBn+eTdk9fZNv95AMDapV65F15tAAD0Ht9yW2m7Koynbd7mDwFg7dIBL12Yl95j6wCMzZu6yqF5JiUQBXCcwCpAtfyNG1YAAIbO" +
            "HwYAqEuDcenw0JpQErh5oHmieeOUgBAFcJzIu4EB8nkuLQpQTvh5iIUogOPEVgDxAdJBkXmIhSiA42grwMx7vXVmfd0C5RNDH2Cg" +
            "82MAQEPHN2Mdd72jfV7CNYDm6eyb67SaEwVwnDT4AGXxHbKZ3Kcmx3X3tH/ddl80KXpexAcQrBCpAO8eO+rPSBoHmDxn0Pv7LOV4" +
            "ljnYP1nreE2ymdzg+HR7608N6+nyKUd3T7vVfhah+PmMiAME5o1BFMBx4kcCecKv2IHOq770mOWr5XwWi4aOr8VpPJvJ+doxtXgV" +
            "tZ5spsvXz+6e9lj9ZJk8x+v/2Pnx2hnst1M/gyiA4xisAvJcOlwBGjomKjlDmuW0yGZyvvpUi124bIZWPYdfPqdVjurPvdNF7V8F" +
            "gO6edr3+D3SGj59Xxqth2UXmIRaiAI5T/ruBg/0TAAADnSMAgIaOCbH7ACCbyY2MT5NlqhY/44f+4879Nbw+9bgoRQhRgiEA6O5p" +
            "Lz4efrwjoblc+fwGf3m5GyiYUPWRQF3LV/M5JSCovrhKANPxDPbfBAAY6PwcANDQcVOx4hIJFKxgEAdgr714V35Dx1fjtw1kM7lr" +
            "AL/O5yyfKxelBLpQf7KZrs8BoLun3Wh844g4n3Y0QBTAcaz5AC2tj19L3h2eGTcuAmC+zudobloFAHjv5O7Qz3V9AWKcElwDgHNf" +
            "HIrVn75XvN9ZxD2f4gMIRtiMA6QC+k6P8gWoXHNTafsT9/y0LP2wLO0QogCOY/NuYEk4tv92AMDqVfGO45TAltevC/WfmH/fP8rb" +
            "gQhEARzH5t1Aq/TsvwMAsHpVHQDz+/ucxZP3r6a51UBcqL+rV3kRwpd2XwYQVITMfe9aaU/uBgpGpMYHIIuPC63Pk8YDouovFTRu" +
            "W0oQF1EAx4nvAyjrTTUthHPP8r/70m8duNOXTnoeTY8XBXCcivsAqiUQZDGzbl6iVQ/nC6je/ihzw5/Ba4a6OvD+lvqtaHQeVKUo" +
            "NaIAjpO6OMDdy98xOo57T54tuPp1lUE9TzTOtw+0Fi2ni8QBBCMqfjcw+NvDoo/CsXCWaEsZEvsAzHmyNX65GygYUfFVgMofHvMe" +
            "iv3FTkNLUOCV4aFY5W1D46w0ogCOwyoAvRv4yJ4dvnzbq4AHdt4IAPjjY1/48slCHtj5updRWBzY+tVvqaHfCXww8rovXx0nQefB" +
            "9Ok+bh6idhYRBXCcgAJwO2pWCrKYp6tjQ08WzvJLxXObLxT+Fp9PUQDHGVUAeps0pwD0+dzW3/jyk97F6u2eBwBoyx735T+/3v9Y" +
            "/KMP/7nwn/e37+ieRO2St09xAtve/1h/w1m3w/vhEI0/nz9erHgkNA+681hT571NXBTAcUYVgN4jv/iGW0IL0udTJt0e+nlcHu87" +
            "AADYP5r2/j7VshzAmIWoSkC0LLi/aP1JFSKKqPY5aFxR4zdFdx4JUQDHCawCXjztd7cpDnBw0ykAyeMAJ7rvBjB25avQd+Jd2bcB" +
            "AGt3hIcqXlj/v6Lt6FrokUPxyuvC9ftEYXy649dFnYcHt0wDAHzv/vW+fFEAwQcbCaS9Zn70g0arDdKVvYHZEVP3yn/6mZ/40mqE" +
            "0LZFq5CPMe7NIACA94dfK3qcrfHrou76piIK4DgVex7gyeYsAODEy/cAAO5a9las498fehUAMHeit4EhWSIpQalXAQHLL/RHl6Tj" +
            "DyDPAwgmVPyZwNZlPYmOPzX0CgDguxN/DCCoBLZRLZ/aNyXp+Al5JlAwInVPBJkSsETl4WJTRbBt8WlDFMBxrtvfBv7zP3/xZ5j9" +
            "3CBYT0qR3wYKRlw3PkAU1WLJ5UYUwHEqHgdwlTO52QCAWe2nrdQncQDBCLkAHEcuAMep+K+DXePMxTf96X97f2c13pusYokDCCZE" +
            "KsBrf7voS9vaq8aUlfO9t2lv3LCizC0XZ/uT+wAAe4/d5ss/+8Z3tI4/o5SbueSDWO2r86DOG4cogOPY3DOorJDFpQ//+Zi5pN+X" +
            "PssYplouabu6iAI4js19AwVEn48Zjd7eR+femOOlE1u+XrscogCOU3VxgD1H6wEAw8Oel7xwobcaaGz4llF9W3/5CQBg0++/YXT8" +
            "xYF/AQAOH/Z8ktra+ngV2Dp/EgcQTKi6u4Ejw97dM7J8U8jy1bSpElB/SAkm1M4uWv7bi08ZtcMhdwMFI6r+iaC43/1k6ZefCH9I" +
            "cOs27929ukpA7ZMvUG2IAjhO1a0CTFG/83XLm/oEZT8vsgoQTKiaSOB/R84AMF/3kyXrKkFcy6f+qKuBmyfMilWPKRIJFIzQVoA1" +
            "iycBALqOVPfdgFEl2NZa9HN7lOv8eO3QPOkiCuA4qfMBzn/U59u2a+qU2t1A8pi/iuoT2LJ8zhe4dGXYN67p9S12NikuID6AYERq" +
            "4gDnL73HbPDnQZZkmz0VerCIlG761GY7SiBxAMGEgALQmyTprdLqe+Zeavq1r7wtH2BawRIuKEqgfndeL9B4bZ0/qofmSZ039Q2h" +
            "hCiA49SoGVOn1PouSlIClXLtrsXx0G9PplIZnn2kyap3rwu3P6Jq+ZeuDPvmXBTAcQIKQOQv78sDwN62jaGfr+zdDgCY3lRZJXCd" +
            "8yc9y4+ap5q6FaFzLQrgOIFVAFm+LnQFktepsuvgZyb9Khvk43BecqXhYvtR+wGq0LyqSiAK4DgBBaArRFcJOMsn4t6dKhcXDn0J" +
            "YGx3LdpjZ9qi6rCJqH0AVMQHEEJhVwEEpwRcxDDtkMVw++rRnklpH48a4ePiNZzlE6IAjhOpAITqRepGDNNKlAKkHS7Cx3n7HKIA" +
            "jqOtAByqElQbaY8DRKHG9uMiCiAIguAs/wfvqAITS5ohVgAAAABJRU5ErkJggg=="
        case .chest: return "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAYAAADDPmHLAAAI0klEQVR4nO2dS4wURRjH/4uvgAoIKzDDIxshSIgaYgiG5T1wEA4e" +
            "zAI+EyXGADEEhZi4kD1sYE2MGLIhQJSICfHBuvHgAT3A8FjAoMSAMQTJYpYFZggBAhogiHE89Hw7OzVVU1U93T091Pe77HZ1dXVV" +
            "V3///uoxVQDDMO5SV2kCo4YOygWRkWqR7f4CAJCY8EZV8+GXS9dvVVSHA4LKCFObGL89uSsdOQCoq19SB5RaPllSrfD6xHek4bvO" +
            "bIk4J/4QFYuUQKwnHawAjnO/LgK9UeIxvYFk+euWrwo6b6GwcXu7Uby4l0f0XVT1pFMCVgDHUb4d9AbtntosPb/0eBuA+FuKit70" +
            "f9LwcanasglSNF09qZSgtkrLBE6JDyB+S3TQG6hSgs/3/uUnX5FR0g+wt2pZkbJswWBpuKkvQ6h8AlYAxylRAHpDTJVgzoK1+f8e" +
            "lJ6f2FDvN2+RQPmPaz4Pd8vDKd8H935slA77AIyUkrfCtIdv24bWcHLE+GLF+hZpuKrHkGAFcJw+H0Bl+eTdk9c5a/4aAMAr84YA" +
            "AL7afwMA0HXw29Eh55Xpx6w5iy8ChXqgeunatwlAod7EVg7VMykBK4DjlLQCRMtv/mAJAODmucNeBLFtUDiWd60x4aCoB6onqjeV" +
            "EhCsAI6jHQ0UUQsAK0CUlKkHK1gBHMdaAcrAClCDsAI4jrECTJi/AwDwxNjhReE5bgUES6b9KgAguWp4uWi5nPyY6ql731tGt2MF" +
            "cBz2AeJLJM+TFcBxtApw4qejRceqbw9ipgCJhtSNMNLN9qSHhJGuhLLPs0w9ACitNxWsAI5T8z5AoiH1tyy8pWlK2es6Dp0pOl4y" +
            "e6Lp/aTKku1JP2qUgIohk7xyDNlKId59bpyuLF0NrACOUzNjAYmG1E1ZuM7SRUTLF8N1SqC6n0qJsj3ph4sCMu3ScvSz/GIy7dJ0" +
            "eSyACQR7BYi4FZBoSN3uf2xr8T+fuhBI/GmTx5S9TsxXa+cJAAXlyvakBwIAkqsGKpK4LQ1VxM/lum4XH5fNnhJWAMeJXSsg0ZC6" +
            "AwCTRgxC/7+6b7OtpdtiqwyUb0JUsmxP+qGiCDdOe8eZ9jsAgOSq4vMhwQrgOD58gJzquCIFSDSk7gKllkOIXnrYFm+KmI+eK7ek" +
            "8UQlI6XL9qQfUCSt6QlU1oMVrACOE5gP8Fxj010/1/VmrgEoeNGqdjoRF8uvFCovKd+45DAAwLHO2QD8P09bWAEcJ8ieQCvOC5bv" +
            "KlR+6jeY1nTIVzrcE8j4wt4HqFACzmevWd/SJUgZxyaG2V3IPYGMH6rmA7j67adWjNiDKPoCts+VfQDGF5H7ACouXP8TAND4TPks" +
            "ZTLB3I/Yf9Qbh5/XuDKQ9HT5B/4xSygiCWAFcJzIfICLl8za/fS7dpG2DzsM72QGWb54/OYLa2XRrdGVw9QXGD3KrDXAPgDjiyDn" +
            "A9QEZOnnXpOvtLnze2/dvaCUIO6wAjhOkHMCYw1Ztm38aiuB6fPlOYGMLyJrBSRGet7sZ1290vMLnzZL5+RVfxOPnp3xHgDg1yOf" +
            "WMW3JZk0i0flOKl4HvS8TJ8vtwIYX8SmJ9D3/RVkL8tHHcW9jlTnVSRGWI7SqQj6ubEPwPihb+VoWkNWtIwj33wEAGhaf8qLl7eA" +
            "txcNBQB8uue60Y0Of/1iRRm1hdbK6dwwuWy8GS+9D6BQThVUftO1dypl5svfGcUT6+FSXvmo3FQ+ghSO1wpmAEh8ANWOmrXOlOmN" +
            "0nBaW1d13nSljbixvaU3/7d8fbICOE6fAtC3X6UAdH7K9HeLwk1/kRL0aF61iKocudx9lvG9ejCtx7p6b7SSFcBx+hSAvMMFAx6R" +
            "RqTzIx9/LPRMMf4xrUeCFcBxSloBu85sKTqm9vHefDvYb0cg7SD6/GRvfz76FW1Dvfer2WTSmyunm0lz9Ld/i66rFOovIHTt/ExG" +
            "vj8iYVoOVTo/nroCABhhqbRiPSxvHQdA3Q9AsAI4jnIsgPaaWTRXWAGj2mMBPhHb89SzJ2Lagxg6Ac0KFnd9E2EFcJyq/TKoWqgs" +
            "XxWvWkrAvwxiIsGZOYG1hu1z5TmBjC+c+10AfdN1vkDVWwERwQrgOM61AnTExfK5FcBEQuSzgsWVNOk4mbTLimpFzrDR3de0HNr8" +
            "8/oATBTc8z6Aac+f3/hhwT4AEwmR+wA0ji/OBzBeO0dIx/R86f3MsL/OrByq9E5fzvsG7AMwUXDP+wC1CvsATCRoFWDPgXtjfX7X" +
            "MK03VgDHCXLPICZAbJ8r7xnE+IJfAMfhF8BxeE5gTOE5gUwkcE9gTNi5Y6Y0/MmFB4yu555AxheRzQpetmBw/j9vtKwwc6Z49Ey3" +
            "AkdhRw670UPV/cK6TlcO+hXxxtZU2Xh//DAXALCuJQ0A6PwlWJtlBXCcyFsBqjee3vB7jaDLq3re3ApgfBG6D7B4mrcqtu5bR+dF" +
            "y6hVxdCVl6ByVKucrACOY6wA5MV3HCsOD6sn0FYx2jovvRpOTuxobhr1pUk8Mf8qS+84ZmajVA+F1pYZrACOE1k/QLW/dVFjW15T" +
            "Sw8aVgDHCX0sYLf4Zissnb7h9A2tVcUo9UXSUp9A57OMH5s08iUIHgtgfFGyYwhBq0qL68xNmLIaALCmyds5ZFOnfG8eU85eyJS1" +
            "BJVXHRevPyjGj7GzeEKsh+4TmwGU1pu4QijvGMIA6KcAhEoJRLZtaA0nRwpWbv69Ji1+6+qnfFm2LSvWt0jDVZZPsAI4TokCELkr" +
            "HTkA2D21WXp+6fE2AMD4vE/AVIez+W++rp7q6pdI65oVwHFK+gHI8k05K3idIrRPQFwhH0e3Y2i1UPXtq1b/VkH1KioBK4DjlCgA" +
            "vSGmSqCyfMJ2dCoqetPePAXaXYv22BmXqg2b0O0DIMI+ACNF2QogVEog7sKtU4K4QBaj2leP9kyKe3nEHj5Vf43K8glWAMfRKgAh" +
            "epGmPYZxRacAcUfVw6fy9lWwAjiOsQKoEJWg1oh7P4AOsW/fFlYAhmEYZ/kfwaCPdEuy7TIAAAAASUVORK5CYII="
        case .merchant: return "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAYAAADDPmHLAAAJHElEQVR4nO2dbWwURRjH/0UCpgIWrAKFIBwECfJmBCKihNRSKi8N" +
            "8UMhSgmpJlAw6AcjUJrGNFCR8EFRoTGmIYAKjSGIiIDYEAVKkChFJYRAKwQqYsEK2IAi54e7p3XnZm535/b29pjn96Wd2ZnduZ15" +
            "/vvszOwMwDCMuWQkeoI+WZlhLwqSKn49sxEA0HfI/JSWQ5dLrW0J1WEnrwrCpCeOW0+4pTYMABnZRRlArOWTJaULxUNflsZvPv2e" +
            "zyXRQ1QsUgKxnuxgBTCcznYJqEWJYWqBZPkrFi7xumxJYVX1Okfpgv57RN9FVU92SsAKYDjK1kEtaNvYMunx2ceqAATfUlScr7sj" +
            "jR+Qm142QYpmV08qJUivX8t4TowPID5L7KAWqFKCmv3XdMrlGzH9APtTVhQpJXk9pPFOfRlC5ROwAhhOjAJQC3GqBBMnrYn+1196" +
            "PJSjWzR/oPKHcoanuCRyDpyUx1O5D33zuqPzsA/ASIlpFU57+DasrExOiRgtSssrpPGqHkOCFcBw2n0AleWTd09e54Sn3wIAzJsa" +
            "Sbdpb1cAQH39+/2SW1Tm/0yYsPgiAMybeisSjtZL/bdLAXTUm/iWQ/VMSsAKYDgxbwGi5ZctLwIA/HXuYDSF+HLQHpZ3rTFJQl4P" +
            "VE9UbyolIFgBDMd2NFAkHFaGWQF8JE49uIIVwHBcK0AcXClAcajwdw+vrQ3NAFLNEEo1mxt3PpjM87MCGI5jBRjyzIcAgAF9HrHE" +
            "h9P0LWDl+KEAgHNz11nC5UdPp6xMCqT3NSy8BVCY6unM1y85OjkrgOG49wGU3QDOFKA4VPiH62t6CD3zyfJVx4PiExSHCq8AwObG" +
            "nT0tB9T14ApWAMOxVYDj9Yct4TgNLy18ALJseuarjgcQy/21EwCx3lSwAhiORj+A3lhAcajwuvtrJQ/y9oP2zFdRHCr8EwDWHtsO" +
            "APj8y3cBANvXLYym0HMCWAEMx7exgBk95LNb7Zhct1Er34Hc+Y7S0Xx6Kl+yryeiez0RHgtgtEjZWAATDFgBDMe9D6Dog4ZCAbaN" +
            "mXvLdamQPs/iVD37pxcsBgC8OC0SFuvFKawAhuP7WADjETwWwHiBhg8gDz8+bsE/svTOvlxj3OKRALACmI6XYwGMr3hTD6wAhuPl" +
            "WICFpbfbdMqTNu/jqXr/fzZ/kTSexwIYLbgBGA43AMPxciyA8QHV/eaxAEYLbgCGww3AcDT6AcJxw0xyUd1v3XpgBTAcL+cEWnjz" +
            "nnsBAMv/vekq35yCWQCArXt2uMpXk/MUAKCk+aBNSivz5ka+pt20xdnXtIlez+3v631zPQBgzMwTrq7jFFYAw/FsPoCKqqgSlNko" +
            "QXWXVks4f0rki5d9X1XHzUcWTDi1TEonnsdOCXSvJ/4+t0pgd595PgCjhcacQGprGUI4PlWdulrCvTr/5ug6+XkL4ibrkvmwND5/" +
            "S3ncfPmqA81n4ua7eu2yNF78fSK9FPGkBFdv97bEN5w9FP0v4gM0RIs1evBE4Qzu6kGEFcBwlApAawMf2rrGEu/XfCC783ZVWH6q" +
            "ICW61XZOK3/DrtFa6TZ8EHk7UN0vu51FWAEMJ0YBgvadfGnu/dL4miPy9Puqi5JYmo7z5y+s9fS8o2Y0WMInzjpLV1oo3/ituuJ8" +
            "9G/8+mQFMJx2BaDVpFUKQMdHjnsjGhNpeckaC0jXMQbdcov5RoaeBAD8+MWYSHj6cUVOaz04rceM7IiSsQIYTrsC0DryeZ26SRPS" +
            "8eyeA5NdpqQwfIZ1Nu3JXesTShdUnNYjwQpgODFvAbRqFkH9APvLIxvYBaUfIKjolluVb4Ty2R8//8LKAQCAiXOsX2eyAjAWlD2B" +
            "tNfMtMnCjqBebVVhw/WZeQCA1dHwsFlC7/2RgD6bde9HovdRkV/c9U2EFcBwkj4fIFFiLD9Kr3URb/3qEqsSUA+d2CPo1Ju3S6fq" +
            "AWy70eTo/CoSvY88H4DRImlzAnVpLHgegNryg8rPux+Txj867QefS+IOVgDDSfvvAtz6Arqonv3f1WbFzUfKsKKiDgBw+MRtabpE" +
            "7yN/F8BoETgfwGvIcrv9fVR6fHvNWkv4uZLX5CfqMt7TcgUFVgDDCXw/gFMu5w4BADxUJ5/VeyNqwaISKC1eyCeSP+x7AMCKikh4" +
            "VWWuNB09++3gfgAmJQRuncDQno8BAKeiYbv+gFM79gEAMj/bCwC4IRzv1n2wJaxSAhHR8sniOyzdavEqS7dTho63gtRoACuA4SRt" +
            "nUCRV/IfEGLEsBUaBSQLF5WA4oklU1Tna7WEao5kAVA/24mSJ6z5LkSDZLkqy1bFqyiaJN+/8J19V1ydh9cJZLQInA9ALGs7BgBY" +
            "nTkWQKzFi+mcIlq2U/pnhSxh1TPfTiGcvhW4v6/sAzAa2CrA7gMXLGG/+wHcWrhfiIogorJ0u3xEovYv1psKVgDD8XLPoLhUfnoc" +
            "AFAwPNsS/0tLZFXxgdmZrosS7PxdpOmbm62WKebfc7IFANCjuzAX0w5+C2B04LWCA4rb+8prBTNacAMwHG4AhuPbWADjDrf3lccC" +
            "GC0COxbA8FgA4wN3zZzAuw1/7J8VwHh8GwtgXOKTBLACGI5jBSjJ6wEA2Fqf2FgAjXaJnLqst9fw3ZpfdyyA6skprACG49u3gZn3" +
            "9Y17vPHi2Rd8KkqgCPUb/FEqr88KYDgpGwtoajbT4kVE5RuUo6cIPBbAaBGjALSSJK0qLa4z98moZUIOvaY3KCdkaelNzY1GKoJ4" +
            "HxJda5TqSaw3cYVQghXAcGK2m+iTlWlpgqQEIhtWVianRDYsevuntFCK9a+O8NW7Ly2vkMaLln+ptc1S56wAhiPfcAZAuKU2DADb" +
            "xpZJj88+VgUAGBTjEzB+0nQi8h21XT1lZBdJ65oVwHBi3gLI8p1CLZC8TpGa/dd0yuUb5OOovORUo+rbt9sPUITqVVQCVgDDiVEA" +
            "aiFOlUBl+YTb0Sm/OF93B0DH7lq0x86A3PSwCbt9AETYB2CkKN8CCJUSqHoMgw5ZjGpfPdozKei/R+zhU/XXqCyfYAUwHFsFIEQv" +
            "0mmPYVCxU4Cgo+rhU3n7KlgBDMexAqgQlSDdCHo/gB1i375bWAEYhmGM5T+LJYAXFuAe4QAAAABJRU5ErkJggg=="
        case .potion: return "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAYAAADDPmHLAAAJm0lEQVR4nO2df2geRRrHv2+t6CWnTbVn01R71UTJVVGQQq9c4Wyt" +
            "d0X9o6BUiRzntR6n5QhyotjY6x9Bq9x5xxFEK9TYQ/qioqCg4o9a+4dahSL11BKkMbW2SQRPU+VtKW19/WPfJ+k+u/PO7Ozsu/tm" +
            "ns8/yczOzM7u7PPdZ2benQEEQfCXUtoC2ttaqi4qkhdj+7cBAOZ13Z5rPWwZnziaqg1nuKqI0JwYPz3Vb56vAkBpzpoSELV8sqRm" +
            "4Q+X/TU2/pnPH2twTezgikVKwNtJhyiA58zUJaAniofpCSTLf+DOXtd1y4SHtgwYpSv69XDfRdVOOiUQBfAc5dNBT9Bzi/tij9+y" +
            "ZzOA4luKioM7f4yNX7CiuWyCFE3XTiolaK6rFZwT8QH4u0QHPYEqJRjc8b1NvRpGZBxgR25ViWXtynNj4019GULlE4gCeE5EAegJ" +
            "MVWCzhs31/5rjz3e0h0fXxSo/i3dl+Vck3iePaSIr9V7+JX4dz9HfAAhlshTYTrC98SD/dnUSLDiro2bYuNVI4aEKIDnTPoAKssn" +
            "7568zktueAgAcO/SIN0/d58BAPjijSfnZ1tV4XQu+f1fDgPAvUtPBeFau3zx6gMAptqN93KonUkJRAE8J9IL4Jbft2ENAKDy5btB" +
            "At43mArHD60J2aBoB2onajeVEhCiAJ6jnQ2MopQAUYCGopbiJIgCeE5yBRAfoBi4EQBRAN8xVoCua7cCAM6+tCsUf9qDJwrQQFQC" +
            "QO20/+07jMoRBfAcCx+gqgrnogDzFq74rhHnGTuwc3YjzmOMuh0SIQrgOVoF2Lv7fdOykinA6MARAEBH76xE+RRs/dvvXBQT4Y5/" +
            "v0n/ZqJwleHyEQBo7exxch8I03YTBfCcIowDNEvvwWk9K8PlH1iYlOAcowJkHEBwQRHmApxY1tDwmIti6uGknpXhcgUAXrnptdjj" +
            "N76IHwCgtbOntX5JMhcgOCCxAtTpfppZyKzuY8HfxymmAgA4MvSzpHU5ne7OeWmy1+ET+ieVAlSGy8cSpq8AQGtnT+x9cTQMIArg" +
            "OxY+gJKwhYwOHI9NNWX5YUYH4i2ko/csk5MX1QeoDJfj74N5/mMA0NrZY3QfkiIK4Dkp5gJKLMwspKP3TEUJJ2Jj1emNePTlT/SJ" +
            "0pFIASrD5ROA2ttXUad3cBwAWjt7gvukbodEiAJ4jjMfYOHydfGWreDA9quCfLd9TFGJ8hNnXXwxAOD4yAgA4PbX99sUE2Hbqq5Q" +
            "+abX99nWa52cXwUpiytEATzH5VyAHUVfZTBh/S5f9zYA4LOnslECKj+CjAMINiQfCUTY+6ymNOG0+bPGtn6L1gVLjex78frY42pv" +
            "Pz49lRclXTuIAniOy5HARPyyZ29ep24ok0rw1MpU+bNCFMBz8u8FFB1H17dobU0JBs2UgNIbI70AwYbcfICsGMIjeVehLpNKoPL2" +
            "k1p+SkQBPMfll0HTk4yub9Gf3gIA7Hv6ulDYGpkNFGywGAmsH55uZH19v0pr+TVs6ykK4DkyDqCjWa5PxgEEG1x+GTRNaZbrk16A" +
            "YIFSAWht4Pee/Uf4QMEE4MShg9mW/1VQ/pkXLsj0PKlRtINuZxFRAM+JKIBqR82iwC3e1a+AOd2v3x8K06+ECZ0ibPj1eVbnffiD" +
            "b63ycbZsOlj7W789RQE8Z1IBaDVplQLQ8Yt++/dQfDXjuYCTh78KhbOyeB38vFwRZs6/yMl5bO8n5TNtx9KcYDVxUQDPmVQAWkd+" +
            "5Yyfxyak466edB1FsXwVVB9SAqpvo+6PCtN2JEQBPCfSC3jm88dCYRoH2LFxXxCR8TjAydFiWz5HpQTA+XYF2t5Plu/O/qCX8ptb" +
            "7wvFiwIIIZQjgbTXzPXXXMiOZCMBJ0fDW2QW3fI5XAn6X9gbOj6wuxKbr3dpsBjYzA5+n5MS3w581zeOKIDnFO73ANzy71nSEgr/" +
            "68Ojbk/oGK4ExuT0lbUogOfk/pvAU2PBu7/Z3vk6kipBXsssiAJ4TtN9F0A+QdF9gcSkvY/yXYBgQ27fBp4aPwxA/+4nS+e9AcEN" +
            "ogCe07QPwD1LWkQVHNC0D4DghsKNBBJXd38UCr8T7DGG5bOW1U2XNx8NXQ0g2v/ftOG/senbrglWT5/YtT4Uf8bc+clOLCOBgg0p" +
            "1gmMD7uCLImzfIlZOoIUQpdOlc+0XgRZPlm2KTw9KcKMuR1G+WWdQMGKwvgAL7zUAwC4YvWVddP9+UOz8nq6wzuJkkWXh96MS67M" +
            "x1GV88GqYNfupJavgvsGMy7QKIH4AIINWgV4bdchXZJcUFkqWSb9pXQ6y59umLabKIDnNN1soO4dzS0+a8t3/e7nRHyBXyj2R5TZ" +
            "QMGG3GYD6UmmfjPNCqp6AzrL59i++7nvoDquo//hP4bCqpHAvBEF8ByXewdPK4raa1Ddb9k7WLAi91XCSnPaAZj7Aq5J+65vPKr7" +
            "Lb0AwYLCzAUQKiUorw6Om/YG0o752/YiupfFl6uK1zH0Lju/WwEQBfCdwuwYUjo/8AWq/x8HYK8EjXp3f/rS/wDEfAG0LAiXXx1z" +
            "ch4aAaT74xpRAM8p3FxA6by5QbHffg1ArQR9CCww614CQRZP3Ly6HKofQe9s23c+L2cS3X2WuQDBBmMFWLvyXADAIPupXGYDgTUl" +
            "gEIJCFIEjk4ZdGP+fY88GgqTxRORr35r9aV39hDCs4M6ReAWP/krYVLEurmnjlM7mSIK4Dm5jwOMj4zcliT9tlVd208PqxSBv7NV" +
            "kC/B0Vn8+MTRcL0nRsIF7FofqidXBA7/LgCzawpoen9lHECwIbe5gPGRA4ksfzIfszyuCITtiiNk6du2aCxeQyQ9U4QIsy9gEUnv" +
            "q/QCBAsiCkArSdKq0nyducHF4ZUnbd897QsXbgeA8QN2SkBwS2tva9kOWKzSpSk3NW3cwhmOFgmiduLtxlcIJUQBPKfEI9rbWkLP" +
            "IikB54kH+7OpkYL1//nUrUU64vG7r6j/bm8Qd23cFBvPLX984miozUUBPCeiAET1m+erAPDc4r7Y47fs2QwAmMd9AqGhjO0JVnPX" +
            "tVNpzprYthYF8JxIL4As3xR6Asnr5Azu+N6mXg2DfByVl5w3qrF93X6AHGpXrgSiAJ4TUQB6QkyVQGX5RNLZqUZxcOePAKZ216I9" +
            "dhasaA6b0O0DwBEfQIhF2QsgVEqgGjEsOmQxqn31aM+kol8PH+FTjdeoLJ8QBfAcrQIQ3Is0HTEsKjoFKDqqET6Vt69CFMBzjBVA" +
            "BVeCZqPo4wA6+Nh+UkQBBEEQvOUngCDDi/HG9OIAAAAASUVORK5CYII="
        case .skill: return "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAYAAADDPmHLAAAKrElEQVR4nO2df2heVxnHvxmWzf0wac3WLLZFcJTYNpJ1hQYWh8QS" +
            "sDJYimslmzCKbk0YQXAOrVmYsQ6ZHUgoSd2kjNWFdnNtQewfLzHommkiWRvMLKFM0HRmTc2WZKWzpbDXP+77JLnnPc8959733vve" +
            "7Dyff5Lz455z7nvu873POffccwFBENylotQCaqpuzcfRkHLx/rsvAwDuvuexsrYjKpfmPy6pD2+KqyHCysT66snPvpYHgIrq3RVA" +
            "seWTJa0UvrPxSW380QuHUm5JNFTFIiVQ+8mEKIDjfMaUga4oNUxXIFn+T/Z1xt22RPj54V6rfFk/H9V34frJpASiAI7DXh10BR3f" +
            "tl+bvmfsOQDZtxSOqaFPtPEbmleWTZCimfqJU4KVdbZC7BT5AOq9xARdgZwSHBn8KEq7UqNoHmCwbE3RsnfH57Txtr4MwfkEogCO" +
            "U6QAdIXYKsG9jb8p/PcVbXpNddSmpQO1v6a6qcwt0XN6nIkvtPvcyHetyhEfQNBSdFXYzvD1H+hJpkVCJNq7urXx3IwhIQrgOIs+" +
            "AGf55N2T19mw/UUAwBMPevl+/fsaAMD42we+kGxTheU03Nf1HwB44sFLXrjQL+OjjwNY6jd1lEP9TEogCuA4RaMA1fL3/3g3AODq" +
            "v4cBAOrQYFlYP7UmJALXD9RP1G+cEhCiAI5jfBpYRD7PhUUB4mC6dwYAUNu5NjAf3w+hEAVwnPAKwGOnANO9/wUA1HbeGWPdn0ZS" +
            "UVRRAMexVoB7vu7NPd+5ptEXn0dkH0B8huVU1n3g/e2jGE8pFyY/r8ueV8YBFKZ+evePds8IRAEcJz0foLJuzvu7eIV7V/zC5Oo4" +
            "Kp/IbZ8DgPqWUavy+juq54LS2/tmteWErYdlutdf/9Lvoub7wBeu7Yzl9yJEARzHqADjf/2LL5xXxpt5bh5gunfBF+avcL8l1HZW" +
            "mtqkq6d+C4UxF1ROf0f1gi5eg/Z8bOsxUnycvl1M+QH9AKC43zhEARwnOR+gtvMOJf2K9qjifFZM5LZfAZZZZHG6Z7Eto4Hlt/fN" +
            "BqbHVY+RhUnv+Ole73eK+LuERRTAcSIoAPs8MHgUsDB5GwBguvcqAKC287bwdS8xfOqfAHjLrG8Z9ZXf2pi7qsvXlHvmCgB0d/+M" +
            "qSkHADh5Irgdw6eqfQrX3jdb0vnBOE8S8Fw2BKIAjhNaAaxHAWYizQT2d1T/zxcurE1seuhLAJZbst7io9K6qw4A0NPzjK+elq3s" +
            "IdFmOms7P2uTzTQKsEUUwHHSfxpY23lzjHWivW/2ZgBobRy4bpP/5EiLr/6JHK7r4onWxpyvXNVXyJ0d0Ja7UhAFcJzwPgDzFAoJ" +
            "Pd27+4vNNwDg/X8NrQKA9r7ZVcvTWxtzN4KOPznSskoXP5HbfkMJXweA+pZRX371eK4+Ugo1v9r+uAjoh1CIAjhObD7A5oanAy3R" +
            "xIfzY4HpZElEY82PtPkuXPO/3ru5YVDbrmPP/1l7fNjz2HjLDl+YFGLk0i8AAN07/w4A6O/ADQDoOe1/h3JN1bYw1cWOKIDjxLkq" +
            "OJAPF94OVQ1ZDrHrQOENmK0t2vxkcWsq7wtVT/2WRwAAE++86kWEPJ8ReMqlKtLk+TMAgIGn/MfReZESmJTP+nxkHkCIQoRRQHC4" +
            "VMbPenPvl8e8mT2aaye4ez+hKs1qxYKO//JNAEuWT1D4WCF9zw8f8KXPMQpGlv5Y8x988RR+eeibAICpYW/KUD0fE7a/b9R+EAVw" +
            "nDifBoaCLF1l7TVv5dDaLd5feto3gw5t/sOnmwv/NfviL4/dr82/aPlf1q9QqoeXTkqhsqHprDaeLF1Vgsr5Fwr1wve37eAZbTl1" +
            "m76qxCSrAaIAjpMZH4AsliyfSweGmPhg1Hu+bf7F0UEBuperqMpATw0Bfb1UDqcohPgAQqKkNg9g4q5tb3n/XDOkW8arykCWbKsE" +
            "quUTJosl6Kkht5LIthzr31fmAYQoxLkeIBZmbvG8fbJgzsJNcMdNjBWUgLk3k+VbW6iBhaofALC/56eNKIDjxLkeIFZsLX/fTm9U" +
            "sDQfYFfuohIo3n5UC1XH/ypRy7X9fWU9gBCJzIwCbCFLJ8svFc7bLxWaGRx4yv9qX9tB21cTC8goQEiSzMwEcpzoqrHKF9YXiAvu" +
            "3q9aflRkJlBIFFYBaG/gt449r6SkrQF6OF9ADXOKQKMBmm+w9dJN3v7Svd+qOAtK0wDTl0VEARynSAG4L2qWC1oLqPoCFFaVQH13" +
            "z1YROFSLV8snyPI5Qnv/JXK4e6rwN7g/RQEcZ1EBaDdpTgEofWPDC774qG+lhoVTAuLkicnCf48Uwl6I3uolVEXo6fF8ANO9nSuf" +
            "5vpV4rJ429+X8tn2Y0W1t5u4KIDjLCoA7SO/46bbtRkp/Y7b6xNvVBCkBIRpJRF3zyb4nUH8x5e6sictbPuREAVwnKJRwNELh3xh" +
            "mgcY7DpfiMnGPABhWklE6/BbtrZp09ftPAYAeKD5G754mskz7UWUvOVHmwfY17MBAHD/t5/2xYsCCD7YmUD61szOr63zxWfF/k8M" +
            "/FaJ8b6x27SxH0D4N3BMqHsRDV9oL6S8BABo2/u9WOsjSn0WoH71TUUUwHEytx6g2LL17Gp7lEnxfIJdlq/d/43ZUpcfx3v3/LYm" +
            "v8UPHHnJrkIq31YxZD2AkCSZWxPIW3a2Sc4HkDWBQoLIBeA4cgE4TuZGAbbYjhaIqL6FrXeflA8gowAhUTK3Krj0eYB4sbXspOYB" +
            "ZFWwkChl2yOIQ+YBVGSPICFBMucDCH7EBxASReYBDMg8gPCpxqgAp//0XhrtWMTWsnsOvgKA33E0Lso9DxAV234TBXCcsq8H4Pb/" +
            "J2h3cPoegO3xSSlD8V6+wXDtJwUjaNdxFVkPICRK2fYJVC3X9B0ALt1WGaIqgq3Fl9r+sMoSF6IAjhPnt4MDMVlIVGyVgfMVXjy0" +
            "H0B8lh4WU3nn5t+wKke+HSxEInNPA+PCVhkef/K5UMenjzwNFBIkM7uFn5v/Xaj891Z9K1I9SVt2WucRF6IAjpPaKIA4O/d62CpD" +
            "lbN19cOxlB+1/rjKofMIu0dQWEQBHCc1HyAui4laT1RlSKvd5apXFMBxrBVg7w5vB46jZ9L5YgjHxZl3wn0AsMDUzIQ2/qG6nlcB" +
            "4NRkd6RyOdav3ZLMhwgYqB+on2wRBXCczMwDRLXsUonb8gnb80lbKVREARynhFXBFUo4HBcv/6MsFp81VKVYf9fmkIpQWj+IAjhO" +
            "kQLQTpK0q7S6z9wrm37qyx91DLBOudLfc1QR1N8h6u9Jx1E/qf2m7hBKiAI4ToUaUVN1q+8iJCVQoZ0z06bjV+UZLYSl7/vpevft" +
            "Xd3aeNXyL81/7OtzUQDHKVIAIj/7Wh4Ajm/br03fM+atpFm/6dkEmiXYcvH8swDM/VRRvVvb16IAjlM0CiDLt4WuQPI6VY4MfhSh" +
            "WelBPg7nJZcbbm7f9D1AFepXVQlEARynSAHoCrFVAs7yibBPp9JiaugTAEtf16Jv7GxoXhk2YfoOgIr4AIIWdhRAcErAzRhmHbIY" +
            "7rt69M2krJ+POsPHzddwlk+IAjiOUQEI1Yu0nTHMKiYFyDrcDB/n7XOIAjiOtQJwqEqw0sj6PIAJdW4/LKIAgiAIzvJ/ofl05cQo" +
            "essAAAAASUVORK5CYII="
        case .achievement: return "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAYAAADDPmHLAAAK+UlEQVR4nO2dW2wdVxWGf+dKLsQJJI3tBreAXfuhqtKQl+BWhTSI" +
            "igeapomTUhdFEYI2mFMuEVJDlIeoBAmltFgmSVEVIuKSa9v0BbUiNSDq8mJKhCJk4oBSE1/SixK3TUpJsXmYWXZmzezZe/bZM+cc" +
            "z/pezpn7vq1/r1l7Zg8gCEJ+qSr2BDUL5467SEipGD53EABQ27C5pOmwZeTy1aLqcJqrhAiViXHrGX/72DgAVC1urQLClk+WVCk8" +
            "dEt75PpDZzszTokdXLFICXg96RAFyDkzdDtQi+LL1ALJ8n/0cMF12lLhx/s7jPYr9/xw30VVTzolEAXIOcrWQS3o6Mrtkds39u4G" +
            "UP6WomKgeyxyff3qyrIJUjRdPamUoLJyKzgn5APwvkQHtUCVEhw49a5NujIjFAc4VbKkRLJlzYLI9aa+DKHyCUQBck5IAaiFmCrB" +
            "F+/5vupUAIDmhk/Ypi0TKP3lms7Xzkevp3T//qWfGZ1HfAAhklCrMI3w7Xt8VzopyimPfPM2AMC+X/7N7vgdOyPXqyKGhChAzplo" +
            "DSrLJ++evM67vvw9AMCmOxcBAI786RIA4I+vPHdjymmd2gx1DAIA6gpG5XjX3fcPAhH18PKTAML1plICUYCcE3LdueVvf6wVAHDl" +
            "jVe9Hfi9weRydGhNx1DHMACgrlBrdfzUw6wcFfVA9UT1RvWoeu5BFCDnaEcDOWoBsFQAd8dXJtXNF73fvbTGU8TRvqVxh8XUQyJE" +
            "AXJOYgVw5gNUN7/l/U60fM8SRvuWJE5TJTDU8Vbk+sn88/0vRq6vK3jl40gCRAFyjrECNNz9jPf76UWB9cY+wFDHO4FldcsPWkpd" +
            "4ZOGSSxv1Pl4J3KtJt8qAaB6OvfKN4ySJQqQc7LzAeoKi9iaS0b7fTQQvV+lMKOe5zvIaJ+3fajDy2e4nKIRH0BwgVYBTv/5tcCy" +
            "szjAaF81AGCoYxQAUFeoTnR8hVB78+pLADB8vts0f0blqBMAXm8qRAFyTnIfQE0qkcBKfeo4AtPyyTQiKgqQc5KPBYwrl61abk/3" +
            "Wf9f+3vXr29p65xnc74yZgwAerrar0RtTJrfmHpIhChAzinZaGBPV/sH1y8vX/V5vssYMPlegWlkyxZTrzkpB079nf6OAeF80nVJ" +
            "GVraOueYnFdGAwUnZD4a2NPV/iEQafGcTLzhh790xPvdVZ/2pSLzw8uBlLGlrXN27NkkEii4wMIHGFctx1psT1f7tbjtvA9u+ezX" +
            "xgBg+Hz3TACovXn1NSB9X8AV63d4fT+ln+D5VCkhKWVLW+fMqO0x9ZAIUYCc48wHWHXnulgL3/OtOgBqL3jb00PBA56OP1+xUN+f" +
            "NtpygZd/Khf6pXLRHT+B+ACCDS7jAJE84Vt+0vNmzf6dAwDc3w0Umy9Szh9whXR0HVGAnONyNDAWVd+va9mmuOrTSQm013OkFJT/" +
            "JzS+QFqIAuQcl6OBVhR7PLH/d5sAJFeCQ6+uAQA8dIfZ5EBJLd9V/nTnkdFAwYrMfICsICUgVIpAlq8jgzGCkiIKkHOmjA+gwtY3" +
            "cGX54gMIZc2U8wFMMfX6pzqiADknMx+AIlo80vWkHwHbs9JbvrDlROx5kr79ahshtB0boOcACF35PLU1fpTU9DziAwhWpD4a+Ohe" +
            "L9b9861mo4LLDqwHAPybKcGNdQsBAINDl43OU2oovbx8PuXnb4Le+Fg/lZ8OGQ0UrMj8LkDlC2xjfd4ebik+g/c8Y3QdVd/PI4U8" +
            "XXw00NYXCFm6z7be+GcC0x7944gC5BylAtAcsz1HfhpYb3sXUPiF15d1fDvaFwg9HcuehDtz0m4WbZXFq+CWbvp8AIfSe+va2wLr" +
            "Dd6HADBZXqao6kH3ZRFRgJwTUgDVFzVdMaEEMHs+nixpwYveW8TvG14nqeWrsB0ToPSe8Ze5EhC8z09q+SpIufbvjK9PUYCcM6EA" +
            "NJu0SgFo+4o7Hg2sH7cMQW2+MB8AcHCZZ9PcEs7421XXSRoRTBseAaz/lXcXQApGv6eXRWvYdzoHi7o+lY9pPVYt9mYTFwXIORMK" +
            "QPPIr5k2P3JH2l5bYzeZ13trmwCE+8LNCm8ZF6K9frr+8Ig3uViplYBbPqWP3wXQMo150PLHT/4DAHDTwQ2R65NiWo+EKEDOCd0F" +
            "HDrbGVimOMApv6XbxgHmv+C1aO4VcwvhSkDH8cvULPUsbeRiUAmItBSBWzxPD5WHKr+hfLL1qvzq4PVAdy8tm34YWC8KIARQRgJp" +
            "fr6vfGFZKhdWWXzSiB9XAsK1b6CzfB2qfNlGOE3hXw/jiALknNSfB+DM8/u4K/c1BdbzPjLp+Zf6lnjRsRKoLJ+ulzT/qojgPMu+" +
            "n5DnAQQrUn8m8Oq66Pv/f339OAB1rHzu83YWccMNnmW++WZQCXb/5BiAye/pcX77hwuBZZqfUHV+07sfygeVA0FKx/P5mV9viNyu" +
            "Q54JFKxI/YkgasHc0nlLd+0Nq5Sg2PMVC88nlQPfbmr5xSIKkHMyfzeQ3/+rImT/fM6NBSxZQpabLKGTx/lHF/mOny7iGbr7SXg9" +
            "8QEEKzJ7KniOb9Ef3N8UuZ1biNGU2RWEyvI5cxwpnymiADkncx/gYyfiR8loe6nnDXQ9b0Ha+RYfQLAiNR/gP+ujI4Dn2o4HltMe" +
            "DStXdPlu6ArGSUghXCMKkHNSGw2crejzqGX3+0rwoa8Usx31/fcujz8DjQno+KrmPC+erjJO0/VQPnm+qVwIsnzTcpHRQMEKrQLw" +
            "UTLbBwL4fXAja/H0bFz/g0EfwZa0nmSaKA9Lk2t8NjrfRMg3ML0O2y9UbwpEAXKOy28GRTLreB8A4L8bmmP3o5Y/y9K01t5udZg1" +
            "997upfPkX5MdZxoRpHIzFwD5ZpBggcvvBsYy65jXolWRMNpeLGn1/fz8tr5AauUgkUDBhtTiANdavT5fNe5t+/Qv574Vlgc6Yq1/" +
            "/RdetzteVw5Nv2kN7DdToRASBxCsSG00cMbR6L6O93m0X7ERwLT7ftX1yBdIOhpH+f5oY3Nguelw8Kll03KS0UDBisyeCFI9C8gj" +
            "YX0PmMXq133OXdpcQOl5/i9m+zczS9dGBFNCFCDnpP5u4HS/7/rfRrNI4HTN+UYveW/sbH+sPOYGWr7K+6V3EKsXLTA6zjQiON3Q" +
            "R5K7AMGKzCKB04/ER8Boe8VTqvKQuwDBBmMF2LLG69tO9AbX2/Y9xUYC+ZxA5UKpyoP2p3oyRRQg52TmAxDTDnt929gDzYFlUxZU" +
            "B1v42TdGHkyWgnS45aaaZwFkXh4TiA8g2JD5HEFE1eH4+9v+MrFsU0yVqJGUgqErDx0SBxCsCCkAzSRJs0rzeeaOrygED3D8Dl3/" +
            "QGVZflJI2Rrro5XAGr8eqJ54vfEZQglRgJwTer2lZuHcgE2TEnD2Pb4rnRT5bH3qzJRUgr3fvdWt5fs8smNn5Hpu+SOXrwbqXBQg" +
            "5yhfcBt/+9g4ABxduT1y+8be3QCARu4TZMy5MvEZGlz36Yb0v+718bp6qlrcGlnXogA5J3QXQJZvCrVA8jo5qhk3XVGzcG5Rlkc+" +
            "jspLNuX9d9PJpyq2r/seIIfqlSuBKEDOCSkAtRBTJVBZPpF0dCorBrrHAEx+XYu+sVO/ujJsQvcdAI74AEIk2mkuVEqgihiWO2Qx" +
            "qu/q0TeTyj0/PMKniteoLJ8QBcg5xhPdcC/SNGJYrugUoNxRRfhU3r4KUYCcYzfV1XVwJag0XMUBSgWP7SdFFEAQBCG3/B/mzdWH" +
            "1MyB0gAAAABJRU5ErkJggg=="
        case .unknownEnemy: return "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAYAAADDPmHLAAAJFUlEQVR4nO2dW2hURxjHv0grGjUXEzGijSUN1i0pLXSf2pdifSil" +
            "FNoHjYgXvIDGshShBTVNTKo+tCBl0Sj1ghfE6EMLpZQ+WOlDL1C2YEG6IqlgalExMTEaBQtuH06+bM7szM7lzLms8/1ekjPnMnNm" +
            "5vvPN985OweAIAh3qQp6gaa66oKNgsTFzYETAACwoHV9rOUw5dbow0BtOM1WQYjKRLn3FIbOFwAAqhpXVAGUWj5aUqWwZsmH3PTT" +
            "Vw9EXBIzWMVCJWDbSQYpgOM8IzsAexS7jT0QLX/XloztsoXC3sNZpeOSfj+s7yJqJ5kSkAI4jrB3YA86l97J3b8ytw8Akm8pIgYv" +
            "PuGmNy+rLJtARZO1k0gJKutuCeuU+ADsWCIDe6BICY5fGDMpV2SUxAEuxFYULhuW13DTVX0ZROQTkAI4TokCYA9RVYIX0r0T/zVy" +
            "91fX8dOTApa/uq4l5pLw6c8J0ifK/XeuS+k65AMQXEp6hWqE79CeXm46EQ9bO/lKIIoYIqQAjjPpA4gsH7179DpbXusBAICP3/c6" +
            "0hffeKdd+/PYwpDLSkyh5ZWN/wIU2wHb5dof3QBQbDd2loPtjEpACuA4JbMA1vJ37lgBAADj13+WXYsfWiMiBdsJ202kBAgpgONI" +
            "nwayFAroKlQx23wFSKUztwEA8rnsfP3iEVh/CNZjmXbQghTAcbQVoAxlfQBOT55nMe+nhlQ6c4eXHlZ9kQI4jrICtL51FAAAZtQ8" +
            "LzqEqwD5XLYBACCVzgxPTceejvtdh60fRLd+sJ0GftykdDwpgOMY+ACst1l+FiCD7fn5XLbe5DqVRiqdGVE8VFCvwnbQghTAcaQK" +
            "cOm3X33b7HRzynZZBcjnsrUAAKl05l6549Ay8PinDdn9I7L7L9MOAFDabiJIARwnsjiALqyl5HPZOTavHxWpdOa+4amRPFshBXCc" +
            "yGcB+Vx2FgBAKp0Z18mVtSS8joye3ita+Yjo7lqqlJ/ufbGo3hfNAggrGDwNFG5H+j4AWlo+l505Nb2n98oj3vH93/YZ5dP+Xgde" +
            "12fZ3V1Lffmm0hluvgYo1aNsFqAKKYDjJHYWoApr8aaWLkJ8vQ5bFs8SaT2SAjhObM8C8rnsswAAqXTmP53zcEz+/dJPvr9IS/NL" +
            "3POuDf6lk40UVhmwXKL9MrA+1KFZAGEBaz7A4rZ1WpaMVM9QC/mjZbMWrwqrDFEpgqoSmNZfUEgBHMdmHMCI8UdeyH/WTL4SiMb0" +
            "oOB1bSsBgpYvUwK8/6BQHIAwwuYswCphWb4on/iUwFb90SyAMMBmJDAQ449GAQDg5RdfjyX/qJXg2Ll9oeSjCymA4yRGATau9Na5" +
            "M53nVxp4v3ErASmA48QeB3AN1hewVX8UByCMiD0OsKl9FwAULSOq+X/c4P1uavd8gaP9ewNekeIAhAGJmQUgOA9XVYK+6QPc9I7H" +
            "rUb5yvihdTo3/e2Bx1r5JQVSAMeJbRaweZV/7GeRKQFa/uL9zb7069sHfftlSqBr+aL8cL+uEhR9Aa8+jpw18wVoFkAYEfssQAar" +
            "BKIxX4RICYKO+bLjzX0C0/qkWQBhgFABcG3gX/o/j6ww5Zi0WMYicQxWPj8gqvklBdmXRUgBHKdEAURf1LTF5lWdAGD/FzyVDtYH" +
            "1s+Rs3sCXe9w1+DE3/LtSQrgOJMKgKtJixQA9y9s2+FLN12j1hT0rlW986ARuqjzQ3TrFY9XbceqRm81cVIAx5lUAFxHfvm02dwD" +
            "cf+0GQsCZWhr7JdZpu3YfNT5maLajggpgOOUzAJOXz3g28Y4wIXOYPPomtnhLAkcteWFnZ8thdzS6z2zeKP9E186KQDhQxgJxG/N" +
            "vPPmImaP3rOAmtnxfjl0dOhyoPPrGtsslUQPVMyxB0OKZ/Dbgf3qGwspgOM481aw6vr5CK67Hzeq9UvvAxBGhPZOYO2ceMb+oGO+" +
            "7HpR+wRYj/fuq/oCepACOE7i3wgyhR3zdcf0oOfbR1bP9EYQYYD1WUBdTbI/Bygbw237ELaonePV6+gY97OCNAsgzLA2C0ia5cc/" +
            "ZocD1rNICXQhBXCcxP02MCi68/SkjvlRQQrgOIHjAEkb+01J3ry/PMV6fzjxl+IAhAGB4wCVhu6YH9f7ALpgu1RpnkcK4DhSBfj+" +
            "pxvc9Ox31dYLEyWVNuaLKLbDA1+6qN1YSAEcx8LTwGCM3LsNAABb1/QAQPy/GYxqzNf9oogcmgUQBiQuEmjfMpIF+3WxuCEFcBxl" +
            "BbA9Nt4dve3b7jvVDQAAHWt7rOaTVGwrXH3t/In/vL9fX/K2Pni1/IompACOE7kPcHf0Vtn9fae6AACgY20vAITnC0Q978exH+9v" +
            "bl1TpPmLIAVwnMgUQGb5LFEpQdiwlp80SAEcR1kB8CkazgYy73rPoTEWPTziWXhDfZNvOygHT3qWs22dXSUI+1kAWj6WP2zY+pd5" +
            "/wgpgONY9AHC/cXQwZOfAgDAtnWf+dKT4huwET4sb1CGR276thvqF/jScZueBRBGKCvAhuU1AFCMMMUFWtad4X9WAwDs3n7izNT9" +
            "qooQdMxnLX73/vWrAQDmNTx3hnuCANbCo4YUwHG0fYBij61lttn9ZqBlq4KWN7nNKAKCyqD7TEP09I7NF9Eov5ZSIGz94mys+7S3" +
            "rer9I6QAjmPwVnCh7LYuQ3dvaFm8DJEiBH0OL7J4U1ilaJy7yEgRENN2IAVwnBIFwJUkcVVpdp25r5Zst1oAtueHrQhJIajFi8B2" +
            "YtuNXSEUIQVwnJIfkjTVVfsGE1QClkN7esMpkSIdX15OpGX3fdQWimXL2NrJf+bAWv6t0Ye+NicFcBzhT8kKQ+cLAADn0ju5+1fm" +
            "9gEAwDzLPgGhx52r+wFA3k5VjSu4bU0K4DglswC0fFWwB6LXyXL8wphJuSIDfRyRlxw3+AyGRfY9QBZsV1YJSAEcp0QBsIeoKoHI" +
            "8hFRD46bwYtPAKD4dS38xk7zssqwCdl3AFjIByC4SBeUECmBKGKYdNBiRN/Vw28mJf1+2AifKF4jsnyEFMBxlJeUYb1I1YhhUpEp" +
            "QNIRRfhE3r4IUgDH0V1UqgRWCSqNpMcBZLCxfV1IAQiCIJzlf2UZrUVijF+7AAAAAElFTkSuQmCC"
        case .unknownItem: return "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAYAAADDPmHLAAAHp0lEQVR4nO2df4gVVRTHv08KbSvZ4gWKssUmIrKQ2NY/KYhJRX8E" +
            "/bO77RItuoW7RIRQoG677OYPKKgIcUVXWZDddvefoD8iYTPBfkBuYiAhYkKLkdBSpqjIgq8/nsd9c2fumzszd2bu85zPP7t33rw7" +
            "d+bM+b5zztyZAQRB4EshaQdL6utKNgaSF39dGAEALF3Rmes44nL5yo1ENlxgayBCbWJ89pRmJ0sAUCi2FAC/55Mn1Qqvr3w7cPnR" +
            "8/syHkk8VMUiJVDtFIYoAHPuC1uBzii1TWcgef7Ore/YHlsq7D7wudF6ru+PGrvo7BSmBKIAzNGeHXQGTTTvCPy8dXoPAPc9RcfM" +
            "8duByxs21pZPkKKF2UmnBLW1t4J1fDGA+lsSBp2BOiU4MnU1zrgyw1cHmMptKIFs3rQ4cLlpLEPoYgJRAOb4FIDOEFMleLJ58M5/" +
            "xcDP6+qDl7sCjb+uvjHnkQQzPq1Zfmfcv0/3GfUjMYAQiO+sMK3wDe0aDFwu5EN3b7AS6CqGhCgAc+7GADrPp+ieos7GpwcAAO+9" +
            "Wj6RPv6y/LWLvx5elvJYhQoan9ryJzBvB7LLxV/6AczbTc1yyM6kBKIAzPFlAarn79jeAgC4/sf3YX0Fl9aETCE7kd10SkCIAjAn" +
            "9GqgSqlEoUJBaYsCZEkVO0RCFIA5kRWgCqIANYgoAHOMFWDF88MAgEWLn9CtIgrgAGSnC992Ga0vCsCcGDGAGm1GywI6Osf+BYDR" +
            "kfZHom9bmEdrh0iIAjAnVAHO/PSjp62mmxXtqDGAxAwJqGIHAH676RAFYE5mdYCh4dlrALBu3QvU/g8AuruKD1scgxARUQDmpJYF" +
            "dHSOXa9sk+erdHSOXatsj460Pxh9TByRLECwQIyrgdq2RwFGR9ofqGwPDc/eDOpPXc82A4PnArcblf6+VamOU6Wjc+wmoD8+YVmA" +
            "KaIAzMksC+juKi4EgI7OsVsAMDrSvtDGRgcGz92q9vn4V/ttbAZAT1Ul6e9bZWV/Aki1XiIKwJzMrwVUEOvMHhg8N1fZtufh1Qnf" +
            "To9Hifr7Vt0fZztDw7NzgKdecgsAuruKSn+SBQgWsBYDPN70xlz4WpXrH4u0/uaW7QCy8/io+MfVMwcARyb3Vv3euuYXvW19vSTS" +
            "8TJFFIA5NusAVtnSut3TdtXzddB4SbmIwxNeRTh56pinrVMAdT0VqQMIsbCZBVhhS6v3WTc6z29sWB2p34szv8UeUxJo/G2v9ACY" +
            "V7bDE3sC19/76TYAwPpnXgIAnDz1jeGWJAsQYmCzEpiIMM+P6vEq6vezVgS/EpT3V6cEWSEKwBxnFICw7fk6qN+8lUCH+W9/MkQB" +
            "mJN7HaCrrfxbmJXnq+StBBQLDI8niwWkDiDEwrk6AF+SHkepAwgxyC0L6GrbCSC9Gv/p05Op9FtfbLLaH+0/HY/h8d1W+w9DFIA5" +
            "uWcBOigqT5oNmN4nHwbdd582cY+nZAFCLJzPAmwpQe0Q93hKFiDEQKsA9GzgH8Y/SmXDh77YFbj8zdd6AfizA7VSR4qQVrSv48rs" +
            "2cDlptkBXQNQ9193PJIS9mYRUQDm+BRA90bNtNF5vg5VEXTRvq3o3Vb/tH+0v2l5/oG+mTt/q9tTFIA5dxWAniatUwD6fFmTd5Zr" +
            "3GfUEm+1f5Do+6bEreDpfvNtQUpwcOzDRP2QHUztWCiWnyYuCsCcuwpAz5HftOChwBXp8wWLllrZ8JrV6wEAP5854VkeNd8/beih" +
            "cesIafWv7rctTO1IiAIwx5cFHD2/z9OmOsBUbz7z6k3JqlafFhQLJY0FiK2DDQCA59re9ywXBRA8aCuB9K6ZlzcsVz5xa0bQ2rUt" +
            "uW7fPnavBahvfVMRBWBObvMBnl2zAYA7d/0mzfeTziqm4yHzAYRMce7OoLxJ+5qCa4gCMMf5GUGuYXtWsB+ZESRkiLOzgtMi7at7" +
            "SZEsQMgUtlkAt2hfhygAc9gqQBjpR/tuIArAHKkDOIfUAYQMYVcHcJ2kdYBCxO+JAjAnVAG+PnEpi3EIljG1mygAcyQLcA7JAoQM" +
            "YVsJ5Fbz1yEKwBx2dQDXa/xSBxAyhV0WYDojKD+lkCxAyBC2WYDMCCojCsAcdlmA68isYCFT2GUB7iNZgJAhxgqwedNiAMCh71Ib" +
            "S6bcq9E+2ckUUQDm5F4HCHuDppAuogDMiVEHKFVtm7JvpPyM3Nl/LnXE6uAeo/jo8tEk349rB1EA5vgUgJ4kSU+VVp8zd3DlNqsD" +
            "UM98LoqQ1ON1kJ1Uu6lPCCVEAZjjm0CypL7O82NCSqAytGswnREZ0vPZWSeVYv+7Tal4dhjdvX2By1XPv3zlhsfmogDM0U4hK81O" +
            "lgBgonlH4Oet0+X33T9mOSYQovH3+U8AhNupUGwJtLUoAHN8WQB5vil0BlLUqXJk6mqccWUGxTi6KDlvdLX9sPcBqpBdVSUQBWCO" +
            "TwHoDDFVAp3nE1GvTmXFzPHbAObfrkXv2GnYWBs+EfYeABWJAYRAQm8k0SmBrmLoOuQxuvfq0TuTXN8ftcKnq9foPJ8QBWCO8a1k" +
            "ahRpWjF0lTAFcB1dhU8X7esQBWBO1JtJfahKUGu4XgcIQ63tR0UUQBAEgS3/A1hP6CG3LzNBAAAAAElFTkSuQmCC"
        }
    }
}

func codexUIImage(_ icon: CodexIcon) -> UIImage? {
    guard let data = Data(base64Encoded: icon.base64) else { return nil }
    return UIImage(data: data)
}

/// SwiftUI image with nearest-neighbor (pixel art) interpolation.
func codexIconView(_ icon: CodexIcon) -> Image {
    if let ui = codexUIImage(icon) {
        return Image(uiImage: ui).interpolation(.none)
    }
    return Image(systemName: "questionmark.square")
}
