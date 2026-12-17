import SwiftUI
import UIKit

/// Control UI decorations (pixel art, base64 embedded). Gold + dark, matches HPBars.
enum ControlUIAsset: String, CaseIterable {
    case attack
    case attackPressed
    case dodge
    case skill
    case element
    case potion
    case pause
    case joystickBase
    case joystickKnob
    var base64: String {
        switch self {
        case .attack: return "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAYAAADDPmHLAAAIUklEQVR4nO2dXYhVVRTHlxEik4iIiIpoD4PMQ4joPPQhYRgSFiEj" +
            "fTAFSUhElE8RNfYQhFOET9JDxCAFNTiFMkiZyBjSxygxyWBRIvNgIiYiIsM0hS/2cGc5nuVed+19zj7n7DNr/V6G83HvuXM5/99e" +
            "Z+99zwEwDEMv8+r+ALFZvrjjVpnvf+XG9Jz6zu6p+wMY9dK4s1lK+N8Tn5V6/BWdO9tub5ohzADKSf5spYmPnfB//voJAADuW7Op" +
            "0OuRzi0DmeXUjWAGUE5yZ2do4mkCJWjSQ18fSupGMAMop/az0TfxRZPa/8FXQfv3vfNsoeNxpGYEM4ByKj/7Yic+NNmxKWqKuo1g" +
            "BlBOZWeblHwp8VLS936yP98HE/j54EfO9UdPXmr7OmqG8VOjmeX1Dz2cWa7LBGYA5ZR+lmHyQ9t6LvFc0tesezfHp8vPYN8i53rO" +
            "DNs2r3KupyZA0Ahlm8AMoJzSzi4u+aFtPU181UkPhZqBGoEzAcLVBmWZwAygnOhnVWjyq0r88mUrg/a/cvVylOPmNcIjz78FALPf" +
            "W1kmMAMoJ9rZRJM/1N3n3O+pQ9sAIH7yQxNelFBD+Jrg0r4bztfj9xbbBGYA5dxb9A2k63zK7Hh8ywCYfN/EV510Du5zcGbo7Z/M" +
            "LA/2tRKPJsA2f2if25z4vU2caC13bhm4BVDcBGYA5eQ+e6Rq/5sdR52vO9s9BQDNTb4vvjUC1gZognVjC537rXpzMQDE7ycwAygn" +
            "+KzhRvW463xsu/a8uhsA/JPftMRLSEagJsDviRuNRBMUHUU0AygntwGknj7uOl9b8imhJkBoj2GsWsAMoBzvs8WSH5dYJqDbD4y0" +
            "+ht8TWAGUE7unkBpXN+S7+bbH45nljd2PeDcD3sOaY8hBY0gzVHkMAMoRzSAb18/tv2+s3OrSv7CDnfPmi9T01NRPgdNPoLfg1QT" +
            "0KRz8whefrxVOxwYAa+xAjOAcoJrAKnqR7i2v+zkF0289H6+RsDE//bHhHP7k49uzSxzJpitBdzzCdAEeWsBM4ByWAOEjvP7Vv2T" +
            "k5Ntt4dCExr7/SWoEX4cPw0Adycfl1/rfTHXcXyvChDfWsAMoBzvGsC37efoWFBu21wX+Dm+Gx0BAID3P/y40Pvh9zT9n1+tUbQW" +
            "MAMo5652IbTPX2r752ryMfEIJn/7008AAMDwkWOZ7ccPfpHrOJwJuLECDm6MwAygnMKzgqsileRTpOSnjhlAOaIBilb/RUkt+bTa" +
            "l5Kft+2vCjOAcnLXAFVX/3UTmvzRI8NRjsv1C4T2DHKYAZRz2wChff9lk0rbT6/3Ed/k4/8Ra15BXrixATOAchrTD1AVXOKlPv5Y" +
            "bX7VmAGUk5wB6mr7ub59Cd/kp1ILUMwAyvE2gG8PYNOu/6VRPYRW/VW3+aHzBHwxAygnuRqgKkLH8+cqZgDliAagd/VqKtz1PaXp" +
            "yae/zMI7s3CYAZSjtgZAQmfxNrXHj8MMoJzgGUFNI2/fPqUpyZfafIoZQDlztgaQku97vd+U5OfFDKAcbwPgc/CkMQHsq656TMC3" +
            "ra9qLl9sYo8BIGYA5eSuAbh72BZla9d55/rj59Y610s9fHRUj6Ps5Kc2DwAxAygn2asA+uxdfI7G5pfGAcC/b5/S9L7+2JgBlHPb" +
            "ADhPfEXnzqR+H0A5+fl6AAD4V9iP3qOnrqo/lbbf7g9gOMldA+Bv0fC3afSpWHn7Aw6fad0vz/3srFmW3hwGAIBr87cDAH8/vqZd" +
            "71Ni3SGEwwygHNYA3Cigb49gUbqfaR1/7OtNmfXX9pxp/YUzM2tmZsC89ykApFPlp9L2S5gBlJNsPwCCJvjzl7cB4M7kZ3ms83cA" +
            "ABgW3k9L1e+LGUA57L3k8X4BEyd2ObfTGgDvUEmvBpBYo4PH1nY41y/duyGz3Hfo/sxy05Jf9v0BETOAcnLXAKFXA0XnCayefxEA" +
            "AF654N5+GLIG6N/R2hHHDsqiquSXhRlAOeKz5equBR5cfq3t9svXpwEA4PCXvW33i2WCsqv8qtp+xAygnNw1wPipUQDg70+PZ2ze" +
            "MQJs8y9fd29fucR9NYBQM23tav3lZhZxVHVdLyW/LMwAyhENgG1I55aBtrWA73PtEM4Es22+O+HY5lO4sQMKzjnEUce6CX0yiIQ9" +
            "O9gIIncNgM+vx1qAIs0XQIr2D1y8uTqzjCbo2eDaOx2k5Mca75cwAyjHq524E65fgJqAe+49NUHXIqbMn4FW+1gD0ORz9GxwP5O3" +
            "rhqgrOSHtv2IGUA5uQ2AoAm4WgBrBbwuRxMMDF5texxMOjXA6StLQz9yEoQmH+/1I/3eH5OPmAGMIIINgEi1ACaf0vPCYNv3xcSj" +
            "Ac5NLgGA5t2B1Pf6niZ/3Zj7/zzb7X6/vG0/YgZQTm4DIJwJcPYuBWfuvP7GcGY9bfOpAZDUTZA3+djmD3W7fxHx3Fg/AMzWBEWT" +
            "j5gBlFPYAMjUr7szVweSARA0ATXA9xcWBB2/ajOEztyho3rcdb5UA8RKPmIGUE603wUs3Lh/HsDdJuCgNQCyq3dZ6+/MMjeGQJES" +
            "GWqIWHPzfJOPYNJpP0Ds5CNmAOVEPZvuhDOBlHxuDAHxNUJdhCZeoqzkI2YA5ZRmAESqCaT5BBRuplHVZuDm6sUavy87+YgZQDml" +
            "GwDhRhHpKCGHlCzp9bGJPVOn6KheXswAyqnMAAg1AT7VmsIluuw5clVTV/IRM4ByKjcAJdQIsQwQ+nStWNSdeIoZQDm13yOIJuDA" +
            "CDiN0NS2P7XEU8wAyknqbHThWyOkQuqJp5gBlJP02emCGoFStiFowimpJ55iBlBOo85WHyRDFKVpCZcwAxiGYajlfz0warDio16x" +
            "AAAAAElFTkSuQmCC"
        case .attackPressed: return "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAYAAADDPmHLAAAIR0lEQVR4nO2dT4hVVRzHf0WIaUjEICpigwwxm0LCTeoinYiIiEEh" +
            "xBZJSbgwFy2EZkDC0KJFRbQYYhJbNETh8JCIFqO10HFjIhYhMcgUMokMEoN/Bols8fz5ur85v3f+3HPPPXd+v89G7nv33fe8nO/n" +
            "/O45Z+4FUBRFLg/U/QNis+rRZXerPP7Vv28tqnP2YN0/QKmXxrVmW8L/mjpW6fev7tvd9f2mGUINIJzsWytNfOyE3/zjNAAALH98" +
            "S6nPI30Do4Xt3I2gBhBOdq3TN/E0gTZo0n0/70vuRlADCKf21uia+LJJPfL+N177D73zSqnv48jNCGoA4SRvfbET75vs2JQ1Rd1G" +
            "UAMIJ1lrsyXflnhb0g+PfBr2wyyc+fpD4+vf/3Sl6+eoGS6cnSxsb3hmU2G7LhOoAYRTeSvD5Pv29VziuaQ/+dTbAb8unJGhVcbX" +
            "OTO8+Oxa4+vUBAgaoWoTqAGEU1nr4pLv29fTxKdOui/UDNQInAkQrjaoygRqAOFEb1W+yU+V+PU9K7z2vzw7F+V7Q42weecBAOic" +
            "t6pMoAYQTrTWtCD511rG/W7e7gGA+Mn3TXhZfA3haoLN254wfh7PW2wTqAGE81DZA9iu8ymd+fi2ATD5rolPnXQO7ndwZth75Gph" +
            "e2SonXg0Afb5nDnxvE2dbG/3DYzeBShvAjWAcIJbj63aX/7wrPFzwwdPAUBzk++Ka42AtQGa4PChbcb9zpz6HQDijxOoAYTj3Wq4" +
            "WT3uOh/7ruG9+wHAPflNS7wNmxEWmODeeeJmI9EEZWcR1QDCCTaAbaSPu86XlnyKrwkQOmIYqxZQAwjHubVo8uMSywT0/aMT7eO6" +
            "mkANIJzgkUDbvL4m38wXpy8Utrf2rzfuhyOHdMSQgkawrVHkUAMIx2oA17F+7PtdV+emSv7aR8q18Ss3/o3yO2jyETwPtpqAJp1b" +
            "R/D6c+3jHZ0Ap7kCNYBwvGsAW9WPcH1/1ckvm3jb8VyNgIn/5bcp4/tvbNlQ2OZM0KkFzOsJ0AShtYAaQDisAXzn+V2r/rm5OGvt" +
            "EJrQyIdfAPUXNcK3Fy8DwMLk4/ahnc8Hfa/rVQHiWguoAYTjXAO49v0cPUu8drcSu68PBX/Hx5PthL/3wWeljofnafaO2/5la4E8" +
            "zqJSGwv6Bd8xf1vfv1iTj4lHMPmDL78AAACtEz8U3r849lHQ93Am4OYKOLg5gjzOplIbpVcFpyKX5FNsyc+dPM+qkgyrAcpW/2XJ" +
            "Lfm02rclP7TvT0VeZ1dJTnANkLr6rxvf5F8/8UmU7+XGBXxHBjnUAMK5bwDfsf+qyaXvp9f7iGvy8f8Ra11BKNzcQB5nWamNxowD" +
            "pIJLvG2MP1afnxo1gHCyM0BdfT83tm/DNfm51AIUNYBwnA3gOgLYtOt/26weQqv+1H2+7zoBV9QAwsmuBkiF73z+YkUNIByrAehd" +
            "vZoKd31PaXry6V9m4Z1ZONQAwhFbAyC+q3ibOuLHoQYQjveKoKYROrZPaUrybX0+RQ0gnEVbA9iS73q935Tkh6IGEI6zAfA5eLY5" +
            "ARyrTj0n4NrXp1rLF5vYcwCIGkA4wTUAdw/bsqzrNzf1Py+ZlWIb4aOzehxVJz+3dQCIGkA42V4FcE/l3vtaCwDcx/YpTR/rj40a" +
            "QDj3DYDrxFf37c7q7wMoI18OAgDAbct+9B49dVX9ufT9en8AxUhwDYB/i4Z/m0afihU6HjB5zu0n9dxptb9nySAA8Pfja9r1PiXW" +
            "HUI41ADCYePGzQK6jgiW5aUd4wAA8N3x7YXXZ4fPt/+F8/deubcC5t3PASCfKj+Xvt+GGkA42Y4DIGiCH8+177TRSX6RrX2/AgBA" +
            "y3I8KVW/K2oA4bD3ksf7BUyd3GN8n9YAeIdKejWAxJodPNbfaz7+4acL20PHi/s1LflV3x8QUQMIJ7gG8L0aKLtOYMnSeQAAeHP6" +
            "kvH9cSga4MiOaQDozB1URarkV4UaQDjWZ8vVXQv0runeRmeu3wIAgPGvdnXdL5YJqq7yU/X9iBpAOME1wIWzkwDA358eW2zoHAH2" +
            "+TPXze+veWxZ189TM63rb//LrSziSHVdb0t+VagBhGM1APYhfQOjXWsB1+faIZwJOn2+OeHY51O4uQMKrjl0nXWsGt8ng9jQZwcr" +
            "XgTHAJ9fj7UAxbZeACk7PnBnfmlhG02waWPY8VJhS36s+X4bagDhOPUT/4cbF6Am4J57T02wZsV81++j1T7WADT5HJs2/mN8va4a" +
            "oKrk+/b9iBpAOMEGQNAEXC2AtQJel6MJRseudf0eTDo1wPRMs+bbEd/k471+bH/vj8lH1ACKF94GQGy1ACafsv3Vsa7HxcSjAWbm" +
            "2n190+5A6np9vyD5h7YZ9xs+eMr4emjfj6gBhBNsAIQzAa7epeDKnX1vtQqv0z6fGuD+5zM3QXDy8f5+11rmD6wcBIBOTVA2+Yga" +
            "QDilDYDc+Hl/4erAZgAETUANcG7ar9pPbQbflTt0Vo+7zrfVALGSj6gBhBPNAAiaILQGOLivt/A6N4fgi68hYq3Nc00+hY4DxE4+" +
            "ogYQTnQDILQmQGjykT27VgIAP4eAxDJCVYQmnqOq5CNqAOFUZgCEMwFiW09A4VYapTYDt1Yv1vx91clH1ADCqdwACDeLSGcJOWzJ" +
            "sn0+NrFX6pSd1QtFDSCcZAZAqAnwqdYULtFVr5FLTV3JR9QAwkluAIqvEWIZwPfpWrGoO/EUNYBwav/zGJqAoxNgNEJT+/7cEk9R" +
            "Awgnq9ZowrVGyIXcE09RAwgn69ZpghqBUrUhaMIpuSeeogYQTqNaqws2Q5SlaQm3oQZQFEURy38g0FEc7KEcNwAAAABJRU5ErkJg" +
            "gg=="
        case .dodge: return "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAYAAADDPmHLAAAIiUlEQVR4nO2dT4hVdRTHT9FCTMREZIwhod7C1SDDIJQuQluJO6PE" +
            "hUhJRIS0ELEpXAxlErMIaRExibQQDYuIYYgYZRamEDKIi3AxLZLBRKKGYRJpY4s3Z+wef+ed39977/Ocz0buu+/euT7u9/M79/f7" +
            "3XsBDMPQyxNNH0BuBtatflBy/3cW7j1Wv9mTTR+A0Sx9dzZLCf9j7kzRv7+pc7Dn+n4zhBlAOa0/W2nicyf8n98vAwDA05t3JG2P" +
            "dHZNVJbbbgQzgHJad3aGJp4mUIImPXT7UNpuBDOAcho/G30Tn5rUE598E/T90fdfS/p7HG0zghlAObWffbkTH5rs3KSaomkjmAGU" +
            "U9vZJiVfSryU9I+/OBV3YAI/n/vU+fnUzHzP7agZrl+9Ulne+uJLleWmTGAGUE7xswyTH9rWc4nnkr556MOIo4vn7Oha5+ecGXa/" +
            "POj8nJoAQSOUNoEZQDnFzi4u+aFtPU183UkPhZqBGoEzAcLVBqVMYAZQTvazKjT5dSV+YOOzQd+/c/d2lr8ba4Tt+44CwMPfrZQJ" +
            "zADKyXY20eSfHxl1fm/Pt7sBIH/yQxOeSqghfE0wP77g3B5/t9wmMAMo56nUHUjX+ZSH4/FdA2DyfRNfd9I5uOPgzLD/xGJl+exo" +
            "N/FoAmzzz4+7zYm/29zF7nJn18QDgHQTmAGUE332SNX+5N4p53Y3RpYAoH+T74tvjYC1AZpg6Noa5/cGj6wDgPz9BGYA5QSfNdyo" +
            "Hnedj23XB28fBgD/5Pdb4iUkI1AT4O/EjUaiCVJHEc0Ayok2gNTTx13na0s+JdQECO0xzFULmAGU4322WPLzkssEdP3p6W5/g68J" +
            "zADKie4JlMb1Lfm9wf+31HNIewwpaARpjiKHGUA5ogF8+/qx7fedncsl/9JXQwAAsPPNG177kViz2t2z5svSvaUsx8EhmQChSefm" +
            "EbzxSrd2OD0NXmMFZgDlBNcAUtWPcG0/nvE/fPdR5fMf1z8PAAAXlpffmQk9sipf734rbQfLUIOUMgJngoe1gHs+AZogthYwAyiH" +
            "NUDoOL9v1b+4WB0XX/P3skHWH3N+/9XfTgIAwIUX3Os5Dkx96fW9z3fsC9ovpXSNgPheFSC+tYAZQDneNYBv28+xepW7Gl96pvfd" +
            "taHJD+Xdy+d6rpcMgTVCLhPg73Tvvt/+UmsBM4ByHmkXQvv8pbafS/7MtLu/AGuC0slPhTND7pqAMwE3VsDBjRGYAZSTPCs4N21P" +
            "PsLVDmiGuq4OUjEDKEc0QGr1H8rZ2dmo7X45Xq0pPps8U1l+b89B53b0e6lQM5wc3pN1/7kxAygnugaIrf5LsW3scGWZmqSzcN+5" +
            "HWcGCV9zHJudrCyHGoHrFwjtGeQwAyhnxQChff/9xvpTR52fb1v+96/D7vn3HFJNgeupKVKNEAs3NmAGUE7r+gGaghpCMoJUU+B6" +
            "aorcVx2pmAGUYwZg4GqGUDPQZWqEgfBDy4oZQDneBvDtAUy9/r/5/U9B31+cvQkAj/YD0J5Buj6W0FqBMnD7z6i/GzpPwBczgHL6" +
            "vgZYO7wFAB41B217qREkfI2RaoSmMQMoRzQAfapXv3B359bKMs6q33jputf2nDHQDLiemgKN0JQJ6J1Z+GQWDjOAcvq+BgiFmoEz" +
            "AtfTh8nH9aWuNurCDKCc4BlBjxu+RkCknr4VQyQfWRxSm08xAyindTXAv7d695Td/7O6HvsBsEeQfh4KGsH3aoHC1Q5txQygHG8D" +
            "4HvwpDEB7KsuNSdw1YYNlWVMPk3eHDECB2eK0NqgNLnHABAzgHKiawDuGbZ1g0aYr4oBOnN+s2SpKSQjxJqgrXcKmQGU07qrgFzM" +
            "d7rz5QcFE/jWDrFXFW3HDKCcFQPgPPFNnYOtuj/g5JnxrPuTnvjBXcejGTYG/r22tP32fADDSXQNgPei4b1p9K1Ysf0BuRNPoXfv" +
            "+j4lrKkevlxPCOEwAyiHNQA3CujbI+jLlgNjACDfMRP73ABk//Cw83M0QurzAiltafslzADKaawfQEp+auKl/VEj5DJBvyQfMQMo" +
            "h32WPD4vYO7iIed6WgPgEyrp1QDCXQ1w98s/NzHGHRoA+M+65e7xQ7jaINQE/fZ8QMQMoJzoGiD0asC3X4BL/q1Dx52fS28EQVNI" +
            "JoilruSXwgygHPHdcnXVAgg1AJd8DskI3L18vj2Epav8utp+xAygnOga4PrVKwDAP58ez9jQMYLQxFNoQtv+1jBESn4pzADKEQ2A" +
            "bUhn10TPWsD3vXZI6dnDCCaYu7rgnvrddPIpudt+xAygnOgaAN9fj7UARZovgEgmiL0qkHoSV/ZDeiLrQkp+rvF+CTOAcrzaif/D" +
            "9QtQE3DvvedMgFATSEmOhRsDKP3s3lLJD237ETOAcqINgKAJuFpg+75uzxvety6ZYOzXGefnpWYEIW1LPj7rR7rfH5OPmAGMIIIN" +
            "gEi1wPz4gnO7GyPdJHAm4AxQilLJ972+p8kfuua+GsLfjRLb9iNmAOVEGwChJsDnCp4fGXV+//VrJwAgvSaIpem2HuHafN/fLTX5" +
            "iBlAOckGQKgJJvdOOb83eGQdAPD9BIjUX0Cp+y1loTN36Kged50v1QC5ko+YAZSTzQAIVxNwTxTJbQKOUEPkmpvnm3wK7QfInXzE" +
            "DKCc7AZAfMcMKHUZoRSxiecolXzEDKCcYgZApFnF0nwCCjfTqG4zcHP1co3fl04+YgZQTnEDINwoIt5XIM0hlJIlbZ+b3DN1Ukf1" +
            "YjEDKKc2AyDUBPhWawqX6NJz5OqmqeQjZgDl1G4ASqgRchkg9O1auWg68RQzgHIaf1YwTcDpaXAaoV/b/rYlnmIGUE6rzkYXvjVC" +
            "W2h74ilmAOW0+ux0QY1AKW0ImnBK2xNPMQMop6/OVh8kQ6TSbwmXMAMYhmGo5T+dVpX4Sz5/6AAAAABJRU5ErkJggg=="
        case .skill: return "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAYAAADDPmHLAAAJrElEQVR4nO2dTYhWVRjHn0JCVExamIrkIiENlaAhK4UshxZmYQom" +
            "uhFxYS3EhUhN5mKyScKFuDAXIm6UFDIpczWWgR8ZBmKRLmxRDGYuwmQcJAJbvP1neJ85zzznnHvux+t5frt37r3ve+dy/7/z3HPO" +
            "vZfIMIx8eajuHUjNtCkT7pf5/TdvDz1Qx+zhunfAqJeOO5u1hP9x/VCpvz999voxl3eaIcwAmdP4s5UnPnXC7/52loiIJs5aXGh7" +
            "MHvpgbbPTTeCGSBzGnd2hiaeJ1CDJz10+1CabgQzQObUfjb6Jr5oUvs+Pha0fs97qwv9nkTTjGAGyJzKz77UiQ9NdmqKmqJuI5gB" +
            "Mqeys01LvpZ4Lekf7d8bt2MK5z77xPn3U2cGxtyOm+HyhfNtn5954cW2z3WZwAyQOaWfZUh+aFsvJV5K+qwF2yP2Lp4jPZOdf5fM" +
            "sGzJTOffuQkAjFC2CcwAmVPa2SUlP7St54mvOumhcDNwI0gmAFJtUJYJzACZk/ysCk1+VYmfNnVG0Po3b91I8ruxRli0ZhsRjRy3" +
            "skxgBsicZGcTT/7Rrh7ness/X0ZE6ZMfmnBwoOdbIiLa2Pdy0HahhvA1wcDu287tcdxSm8AMkDnjin6Bdp3PGRmPbxkAyfdNfGzS" +
            "OReP4HvWtX1euNYv2dJ+SGZY23en7fORnlbiYQK0+Ud3u82J43b9dOvz7KUH7hMVN4EZIHOizx6t2j+56pRzuytdg0RUX/LR5s+f" +
            "t865/KefDxMR0dkTvzqXH/plo9fv+NYIqA1gggWXJjnXm7l1ChGl7ycwA2RO8FkjjepJ1/lou97ftJmI/JMfmvj1T7ePpmlJHakB" +
            "2vl0Z6/X7/maAGhG4CbAcZJGI2GCoqOIZoDMiTaA1tMnXeenSj5PPMc3ob79AKGGkQg1AeA9hqlqATNA5nifLVUlX0tkbPJn3Htl" +
            "zO00boz/ptD2nFQm4MsP9rf6G3xNYAbInGgDaKN7ocn/8vhO5/I3Vra2l5KPxBdNeFG4Ifj+Ll7xJBGNNluoCaTRQyw3AxhBqGMB" +
            "vn39PPnq97I2n+iccz0s5z1zscm/89gPQetP/us5r/WwH9wEb2/f0faZ1zg4DpoJkHzNBBu6W8Y42E9eYwVmgMxR2wmt7Q+t+qXr" +
            "fKkGePzePiIa6aNHcrTk+yZ9z5aviIhoy57XvdYfHBr0+v3e3g+IaGTM4c/x7zjXQ40DJBOEXhX41gJmgMwRz47Q637fqn/CePdo" +
            "Fzi260ciGj1a9+bKOWNuNzCuf8zlEgd3fEdERBt6X4raHkaY88gK53KYYGqXu8a5dWkRERGtfvdZIiIaujc45u9pVwWh/QJmgMzx" +
            "nhGktf0aWvIBkgAT7Njx4ZjrF00+/xxqgkkTWv/XtaETRDTaBNj//afcNQO/usFx0kwAuAn41YKGGSBzRrULqdt+Lfmbn283yd7v" +
            "2++qldrW2OQDbgAQWwsA35oAptOQTCBdFUhItYAZIHMKzwqOhSefU1byy8a3JmgKZoDMUQ1QtPr3BW1/pyafo5kAn6/9c6K6nXJg" +
            "Bsic6BogtvqX2v6qki9V/3x50asBDpIeagKpXwB3GvE7jEIxA2TOsAFC7/FLhdb2dzqoBdA/oKH1i8QizRMwA2RObf0AGp1W9fsi" +
            "1QJ1YQbInMoNkKpNi+WJhfX8bmgtAFAT7DqzLPk+EZkBssfbAL49gL7j/qCqtrD/a/f1/6N3WzOP/p542Ll+92tp+wMkcBxgSH41" +
            "EDpPwBczQOZUVgNgho82Dp5qhg+Q2nwkn3+WTPD7Rff3xPYYalcDuJNIelJJKswAmaMagD/VK5SrJzGbd13b57nLrwV9j9aH78tw" +
            "8ufucy+/6jZB7H6FGoIfr/nzWp/2Lvfbnt+ZhSezSJgBMqe0GgBtPs5kabk0QyZV4gFv833X9zWBBP8/pBoIcwW147V8y1OF9odj" +
            "Bsic4BlBvuBMH2nT3MulKpi3nUWNgCT7mqBo8oFvDQATfnHcvdx3FrHW5nPMAJlTej8Aqn20YSPXtWFjAlqSfA0xbIKrbhOEJj/1" +
            "zCF+vHyTH4sZIHO8DYD34GljAuir5mMCZfdoaUnkYwG8JpCSX9VYAIcnP/UYADADZE50DSA9w7YoM//tJqL0M4KQZMkE0vqp4PMA" +
            "bEaQ0Qhqvzew6lnB0qhe3dR1h5AZIHOGDYB54tNnry/l/gBpposE2kzMpetUYucAglRzKO35AIaT6BoA96Lh3jT+ViypP8AX1AQD" +
            "9GDdHxBa66R6QoiEGSBzRANIo4C+PYISoW1a6loAPYZlPSMIFG37q8IMkDmNuTdQvX/+/ydtNP2qQEq+1Pbj/36V1rb9vao7qMwA" +
            "mTPKALhOxLtpr58e++1Yqa8GOtUEscmX2v6ynw8IzACZE10DhF4NhJoAs2T5rOGmmcA3+b5PCC3rLmAJM0DmeL8xRKoFuAHwtGpe" +
            "CwDt6WH8HTt4U4h0/wAfRQs1QuhTwbTre5586SnhS7rds3eravuBGSBzomuAyxfOE5H8fHqcsb5XBbgbFuAdO3jTBpK0aVn7W7n4" +
            "c/Z4QovWCL49elKbL70Njc/61ZJfFmaAzAl+cyhqARiAw99gIdUCgJsAydDesaM9dbvsGTbaqB5+/0y/+z2KqAFC3xGkYW8ONYKI" +
            "NgDgJpDeaxdqAik5x7dPI6L4uYShZoj9ft7Dhxon9u1gvpgBjCC8DQCqNsHoewpb+L5bqCq0vn3sb1OSD8wAmRNtAKBdFSxas42I" +
            "Ru5bjzVBUbS3eMVeVWgzeWKTj2f9aPf7I/nADGAEEWwAoNUCA7tvO7e70tVKgq8JQKgRtPn10pNLfJ9epiXfd1SPJ3/BJff/iePG" +
            "iW37gRkgc6INALgJ8FzBo109zvXfutRHROE1AfA1gZRQXI/zt5MDjD5q4/aSYXzv45fafN/jVjT5wAyQOYUNALgJTq465Vxv5tYp" +
            "RCT3EwBfI4DQt5TxeQfAtwYIfWIHH9WTrvO1GiBV8oEZIHOSGQBINYH0RJHUJpCQDCE9jSvVM3l8k8/h/QCpkw/MAJmT3ADAd8yA" +
            "U5URyiI28RJlJR+YATKnNAMAbVaxNrOIw40AqjaDNFevaOJB2ckHZoDMKd0AQBpFxH0FUrKBlixt+9SkSjooOqoXixkgcyozAOAm" +
            "wFutOVKiUyevbupKPjADZE7lBuCEGiGVAULfrpWKuhPPMQNkTu3PCOIJONhPTiN0atvftMRzzACZ06iz0YVvjdAUmp54jhkgcxp9" +
            "drrgRuCUbQiecE7TE88xA2ROR52tPmiGKEqnJVzDDGAYhpEt/wFs6Xaw1MURiwAAAABJRU5ErkJggg=="
        case .element: return "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAYAAADDPmHLAAAJEUlEQVR4nO2dTYhVZRjHnyIkTHSQiFHG2gziYhCRKTJbhA4hg6uU" +
            "cikS0UKihQRN0iLMIFyIuIiQIWijYa2GIWJGWvQFioS4kJhNKDWEDKOYhES2OPd/p/vc88z7cd73nHN7nt9G7uc5cz3/3/u8H+cc" +
            "IsMw9PJI0zuQmuGhtQ9zfv/i8v3/1W/2aNM7YDTLwB3NroT/vvBZ1u1vGj286uuDZggzgHJaf7TyxKdO+J+/fkdERE8882Klz4PR" +
            "ved6HrfdCGYA5bTu6AxNPE+gC5700M+H0nYjmAGU0/jR6Jv4qkk9+dEXQe+fevfVStuTaJsRzADKqf3oS5340GSnpqopmjaCGUA5" +
            "tR1truS7Eu9K+oefnInbMQffn/+49PnZb2+t+jluhp9//KHn8Y5dL/Q8bsoEZgDlZD/KkPzQtl5KvJT0LWPvROxdPOePP1n6vGSG" +
            "yZdGSp/nJgAwQm4TmAGUk+3okpIf2tbzxNed9FC4GbgRJBMAqTbIZQIzgHKSH1Whya8r8Vs3rg96/y9Ld5NsN9YIuw8Vfzd+t1wm" +
            "MAMoJ9nRxJN/YXyq9H37v5wkovTJD014VUIN4WuCW6eWSz+P3y21CcwAynms6he4+vmclfn4wgBIvm/iY5O+eXGRiIj2ry8+v+9o" +
            "8advmNxJRER3Zq8SEdHXZ/8mIqKZu0XCfxseDtoPyQyHTtzueXz+eJF4mABt/oVT5ebE77YwXzwe3XvuIVF1E5gBlBN99Liq/ZkD" +
            "s6WfuzZ+j4jyJ58nHvDkc7gJwKdr1wZt37dGQG0AE2y/sq70fSPHhogo/TiBGUA5wTWAtC6f9/NRtaLteu/Nt4jIP/mxie9uX0i+" +
            "L3g/TPDG/ftE5K4NAN9/yQi792zteTxLhQnwO/HZSMwqchPg/yXUBGYA5UT3AlxV/0o/P6zar7s/z+G1wT662vuGs539izQCTHDz" +
            "Um+CuQlgTCCNGC7Mv05E/esJfDEDKMfbAL5j/NIIX67ku9r+3GB7M539cJmAJ5/TVxN0egf4FyZALYDnj0wU+zE9R0G1gBlAOdE1" +
            "gGtev+1tPvr70ngA4COFvDeBXkLXPI7aYO/B60RENH9xrHR7W/b0rh3kI4YcGMG1RlHCDKAcZzsR2vb7zuoh+V8deUBERK9Mr/HZ" +
            "3y687Qe+/X9X8iVgAg4fOYQBgFQbwAQ8+UCaReS9Am6A6bli+65awAygnOAawFX1A1fyeRs4XwwcdttICd/kN023d9AxwWahl4C/" +
            "l48TAMwiukwQWwuYAZQjGiB0nt+36keb73p94vRfPc9v61TXnLYlnyOZ4Ebg7OKKCfyS7jsuYAZQjncN4Nv2Swx3toRkX54sf59v" +
            "8l2krv7553lvgM8eusDfxU2A32nR72sq1wJmAOX0xSR12z8sOObZl4t+79zbjxNRePLb3vZzeC0AQk0g1QJS4l21gBlAOZVXBVeF" +
            "J78qoSt/UhNaCzSNGUA5zrhUrf5Dyd32S2P5dRFaC+TGDKCc6AYztvo3wgjtDYRiBlBON6eh/f+2sjxXfu0eMDRxe9XXU22HqHzW" +
            "simk8QAzgHIGpqUetJE/F1JvoG7MAMppjQGqzvc/v2319fh1tf0/3fBr+3ny6+7/AzOAcrwN4DsCaP3/PISuE/DFDKAc9QfAhsmd" +
            "lVcJpeTi2AhdHFv9aqIpUX8AaMfZYvOretUNquXYcQCp+uepl9b6pUbq91/+pves4cv0NBGtrJzyhZ+Zxa8zwDEDKKfxmr3q/L/U" +
            "//dNvvQ6N0HV/r+U/BPPbS19HqAeOHg9brbPhRlAOcErgtpOqhE/6Xvds4BhINlo86XXfXG1+RwzgHJqrwH4eQAYA5dqAd9egCv5" +
            "oX19qRYINYHU9vOxf1T7udt8jhlAOd4GwH3wXHMCGKvmcwJ9/dzOuYGh/VxOrjbfd7up1/9LyU89BwDMAMqJrgGkO2py0Oa7Xp84" +
            "XTyuWgu0Bd+2v2nMAMrJ3gsIvR6Aq1cwqLQt+cAMoJyuAbBOfNPo4SznB7iuB8CRTND2WqAta/040nUDzQDKia4BcC4azk3jd8WS" +
            "xgNCrwfwx1BxD52nlu9F7GVzYL/pwT+Vvkfq//N7DcViBlCOaABpFtB3RDAVS50EPcWeR1u7jzbWsh8ueNu/VDH5dWEGUE7jK4J8" +
            "QTW9cU1xzKImOHpyiYiIzk7VawJ+h1G0+YOSfGAGUE6fAdBPxL1pcVcqidjeQCzdhMX2DkY/WP31hfe9viZ38lNV/677BpgBlBOd" +
            "y9DeQG4TuGqB7j2CPJfMSecHYDt1Jz8XZgDliHlMXQvkAglc6vQScvUK8L3dsf2aq/3UbT8wAygnukXGnSul69PjiM3dK+AgoZhz" +
            "wGyirxHQ9vclPvOsnqvqz4UZQDnOHPrWAtwE0t2uu9+b2QQcJPrzsBNnKoPV0NLq59A7g7jwbfuBGUA50fnbsas4slELcHx7BXWb" +
            "4M6Z/URU/d5BLvrOg2AmcCU/1Xy/CzOAcrzaif+CawrzWoCbgB+5qAlc4wOpTcDXFKI3IBlA7AV4wpMv4bpXcGjyQ9t+YAZQTrQB" +
            "AEwg1QK7DxX3E8B563WbgBsAq4lxZRF+ti+u9IHZvthVvZIJfJOPa/24zvdH8oEZwAgi2ADAVQvcOrVc+rlr48X8va8JutsbmLVL" +
            "Bajyb14qTOCb/O1X1pW+D78bJ7btB2YA5UQbAHAT4LqCF8anSt//2pWTRBReE3S313IT+I7sSW2+7+9WNfnADKCcygYA3AQzB2ZL" +
            "3zdybIiI5HECELqeoG4zhK7c4bN6Uj/fVQOkSj4wAygnmQGAVBNIVxRJbQJxvwINkWptnm/yOXwcIHXygRlAOckNAHznDDh1GSEX" +
            "sYmXyJV8YAZQTjYDAMkEwLWegCOtNKrbDNJavVTz97mTD8wAysluACDNIuLMItcaQleyXJ9PTeqVOlVn9WIxAyinNgMAbgLc1Zoj" +
            "JTr3Grm6aSr5wAygnNoNwAk1QioDhN5dKxVNJ55jBlBO47PrPAHTc1RqhEFt+9uWeI4ZQDmtOhrL8K0R2kLbE88xAyin1UdnGdwI" +
            "nNyG4AnntD3xHDOAcgbqaPXBZYiqDFrCXZgBDMMw1PIvnhLlMQw4SsYAAAAASUVORK5CYII="
        case .potion: return "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAYAAADDPmHLAAAJIElEQVR4nO2dXYhVVRTHVxESk9TQQ2gMTQ9DqA8iMpRlhTQSg0gI" +
            "fQ0+iUiYDyIRQqMPPpRBDBE9hMQgPg0zZWAhg8QI0qeFiBSkxAQZQyMRMQ02iC/2cPzPcNecdffae5+v616/l+Hee865x+tZv732" +
            "2vvsQ2QYRrrcVfcJFM2q7q5bZR7/2tzCHfWb3V33CRj10nFXsyvCZ6dPlPr9q/t2tf280wxhBkicxl+tPOKLjvD/rn5DRET39T4d" +
            "tT/oGxhted10I5gBEqdxV6dvxPMIdMEj3Xd/X5puBDNA4tR+NWojPjZSj777idf2w2+9EvV9Ek0zghkgcSq/+oqOeN/ILppYU9Rt" +
            "BDNA4lR2tbki3xXxrkh/59iHYSfm4Nvx93Lfnzw303Y/boZL33/X8nrDk0+1vK7LBGaAxCn9KkPk+7b1UsRLkd67/nDA2YUzNnx/" +
            "7vuSGbZt6cl9n5sAwAhlm8AMkDilXV1S5Pu29Tziq450X7gZuBEkEwApNyjLBGaAxCn8qvKN/KoiftVDD3ttf+2vPwv53lAjbB46" +
            "SERLv1tZJjADJE5hVxOP/In+4dzttn+2jYiKj3zfCI/F1xBaE8yMzOXuj9+taBOYARLnntgDuPr5nKXx+MwAiHxtxEuR/sfvP6r2" +
            "9+WRRx/3Og/JDDuPzre8HhvOIh4mQJs/MZJvTvxu02ez130Do7eI4k1gBkic4KvHle2ffnEyd7+f+q8TUXGRD2CA0TeeVx3PxZ73" +
            "vyQi2QAutDkCcgOYYP2Flbnb9bzZTUTF1wnMAInjnQNI8/J5Px9ZK9quQ3v3E5E+8qvO6ouGn78rN1jMCSgzAX4nPhqJUUVuAvy/" +
            "+JrADJA4wb0AV9a/1M/3y/ZjI//Kb7NR+5cF/l0/jGV/e7deaPmcmwDGBFLFcPrsHiJaPp9AixkgcdTthbbGL1X4yo78pvUCOIh8" +
            "DjcB4L0DwE3APz8+lZlEmwuYARInOAdwjevXle03LQdYjPy1H+V+fnVqHxG5cwLXTCPXHEUJM0DiOA2grfWj7dfOzi2rnz/y+c+l" +
            "HNcXqc2XuDrVT0RyTsAjXeoV7N6a5Q7Hp0hVFzADJI53DuDK+oHU9pcV+cjW0RvYdWY66DgnBvuIiGjduudyP7++cF11nCd2ZpU/" +
            "rQmwPWcpF8ifTwAThOYCZoDEEQ3gO86vzfrn5+fbfu7Lyq780bNYtOfpMsLa7dlxLp/eJ3x+RfU92l4B0OYCZoDEUecA2rZfouve" +
            "YiO1rMj3BefhNkEW6ZdPr2l5zcHvtHBDl2vE5gJmgMRZ1i741vxdbX/VkT8zk/Wjz2/aGHT8TecvEhFRT09/0P7aXoIWyQTSWIGE" +
            "NEZgBkic6FnBVdGUNt+FNidoCmaAxHEaIDb7j6VTIp/TKSYwAyROcA5QdfbvAtl/0ccL7Q0UhVQX8K0MSpgBEmfRAL61/7LR9vcB" +
            "Rv8wmnfsSGCucnt/fjzga4Sm5ALS2IAZIHE6pg4ApMiXXoO9R/JX9OSmkI4HEzQlNygKM0DiNM4AUtuPyHPN9JEi3Xd7lxlgBK0J" +
            "mpILcMwAiaM2gLYCWHT/3xX5vhGvhR9XMoKvCULxnSegxQyQOI3LAUBdkS+B76vbBEVjBkgcpwH4ql5l46rpVx350vdLlca66wT8" +
            "ziy+zgDHDJA4jc0B0Lbu37i65f2bdZxMDtwE0thB0zEDJI73jKCymPsnmyfvqvT17t5ZxekEU3evwNXmc8wAidPYHEBidsfrRER0" +
            "84VnVNt3b1ij2m7uku4ePc5eGiOiiPkHNWMGSBy1AfAcPNeYAGrVRY0JINJXfPG1137ayOfbh5qgbIoeAwBmgMQJzgGkJ2pWBYzA" +
            "cwHfyOeUZQLXPIALn2YV1/6Xq+l1ATNA4jS2F8Br/qG5QFW4xggkzjzWRUREfx+62PJ68NeFAs9OxgyQOIsGwDzx1X27Kr0/QFsB" +
            "jOWBHTtaXv976lSp38crgt0PtuYmaPMR+ZyicwJbH8DIJTgHwL1ouDeNPxVLWw9AZJxgd+RIaCuAdcMjH6YDfQPZa2klE2n9/xVd" +
            "2e/tu0KIhBkgcUQDSKOA2opgLMimNww967XfoFAH8G3zz1+5RkREr45/0PL+xNCB3O0vjX+V+z4i/+Tb63I/n6EbRLT0DCA8E+jk" +
            "9vztXzr8y+2/2Wvc8xeKGSBxGlsHCOXM+DkiIhoc2hK1fyh8RhCPfKnNnjzX3qhY/w/HgwmQ3YeawAyQOOJa8lgvAE+l4vAcAFco" +
            "7w0AV29AqgdocwCprdaaIDbyD8xlq31LbT0i/+OpsOO/tjX7Kz0nAEbgJnA9Q8gMkDjBOYBvbyB0ngCya9/eAIiNbBeIfA5v60Mj" +
            "f/n+7Z8i5psTmAESx/lsuU7LBapGavtj23wXUk6AXADYM4OMtgQbABUrID3NytcEvGZelQm0FT9QV+RzXCYwAxhtcfYCcAX1DYy2" +
            "zQW0z7UDUq9AGj0Dsb2CWBZr/qziV3XkA947cP3uHDNA4gTXAfjoFcc1XwC4TCDNEyjaBK42Xxrt63TMAImjNoCUC3AT8FygKhOA" +
            "ooxwp0Y8xwyQOME5AOasuXoFm4cOEtHSfetFmQC4jAAkM2gjvdNW/gCo49hooJGLtwFwJeHKAjwXmBmZIyKiiZFhIiJaT1lET5Jf" +
            "TgBgBF4n0M4mDm3TeeS76hRNwyqBRluCcwCpV4A2H5HPwTp22pwA8NyA32mjbaN9V/Pi33OnYQZInOhZwctN0H57vq4ArxMAbW4A" +
            "tJEq3auXKmaAxHHOB/CFzx/AWsPSiiJ87px2PoEvvnMRXWvy3FzIztvmAxgdTeEGANqZRJyqjFAUdZkgNvKBGSBxSjMAcM0qds0n" +
            "4EgzXqo2A+7P57NwYYKi7wsAiHyA38N3NjAwAyRO6QYAfOwARsB9Ba65bK6VMHznwsXCzwd35NR9b6A28oEZIHEqMwDgJpDuYZOu" +
            "9Ng1ccoGJgDa9QFcxN4BJGEGSJzKDcDxNUJRBvB9upYvLhOEUlTkAzNA4tRuAI7WCLGUbQDATRBLbMRzzACJ0zgDcKoyQlHwiNdG" +
            "rGv2blmYARKn8QbgcCNwyjaEq02vOoJjMQMkTkddrRpchoil0yLchRnAMAwjWf4H95jTkvLadj4AAAAASUVORK5CYII="
        case .pause: return "iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAYAAACqaXHeAAACWklEQVR4nO2bu0oDQRSGf8VCYhAJQbRSIWUKsbKwEOIzWFiJ+BJq" +
            "kyaxt7IIYmUhPoKChYWVWKQMqJUiIYjEkC5WJ7jHnZ3ZmV2Hdc9XZed6MuefmZ3LAkK+mUi7goW5wigq/rVzDgBYrOyGxr99DFK1" +
            "cTLNwrNAYq3LPd252Y9M3z16CA0vN9ZCwyu1VuA5KWXkXgFTrgWQ53Uebx5fAgAapycAgC7CFTCztAEA+Hq5C4Tz8iu11ghwV0Lu" +
            "FRC79XR9nTzNubgvBZ5vq6XQdJvtHgBgZ70XGn94sB14dh0bRAGmCXV9nTzPPa3j6bEOAFhZrRulJ2VwJRCkCFMliAJ0CVSe5309" +
            "rudd4WMEKYLsOrv+BKBXgihAl4ArwLfnOarZQhRgiLJ1dH1f5flh/zmywunicmS8bX5bJYgCeICt5wnyIK3z6Z2e5ufyfDUyf/e9" +
            "HZlfp6C4Ssi9ArSrQds3PF+QnSolcEQBPEC3rs8qe1uzAIDm1SAQLgqgH7rdWx3FQhEAMOw7WmRYT39gVxH9T5oNRAGqiKyN/hzT" +
            "2SD3CpAG8G2Ab6QBfBvgG2kA3wb4RhrAtwG+kQbwbYBvlGuB8dlbRtcEsiNkyFgBP3ZLrfYFbNfnf12P7Aozfo0BtP/+3/YG6VyA" +
            "IwrQJcjabGA6+hO5V4CcDkfWlgPkhkjyJmUL57vC5AHft8Rsyb0CYt8UpVNWFWkrQed5075PiALiZuCnyDpFEHGVYdrH+Tu+3BaP" +
            "ifN3N6ZjQ9LE7esqRAFJFWQ7Npji2tdViALSrsD17pF8OSoIqfINGzQVSNjbgcgAAAAASUVORK5CYII="
        case .joystickBase: return "iVBORw0KGgoAAAANSUhEUgAAAMAAAADACAYAAABS3GwHAAAMWElEQVR4nO2dT6hd1RWHd0KIyVPCg5YStbEgKYhkEAQ7KKUJmEGo" +
            "M9HgwEEIDhx3pjwykEc7c+xAgoMOQivOlAwiRJEELJQ3CCIYBJO2hlLhEfQZgyQdvC7z7vasu/+ttf+c9fsm4b737rnn3pv9+/Ze" +
            "e599nAMAAGCTXa1PYC4cXF25V/P1bm5u4bsTYHfrEwCgJUiRALHJfu2Dl7VPZYHDz7wV9XcwxXJgAGAapMP/4ZK+drJLw5kCZtgG" +
            "BgCmMZcC0kn/pz//teh8Snnt1VNZz4MZtoEBgGlm39r9xE9N+tYJX0qsITauXHbOOff82qcLP5+7EWAAYJrZte7cxM9N+j8c/2XW" +
            "86R4/9I/s55HZqDk55i7EWAAYJrhW3Nq4qcmfWrC+4kpzTvrTyb9faohQu93bkaAAYBphm29lPxSiZ+afKV8de1t55xzDx8+LXpc" +
            "ImSKWDPEfi6jmgAGAKYZptXG9vVDia+d9Hv2LT/+javrkz8/dGQt6vg/3M6r+hClZuA+v1HHBjAAME33rbS0ry+V+KFkD7GysuKc" +
            "c+4ff/v95O+feuGjhcdbW1tFrxdrilwjzGVsAAMA03TXOrX7+qHEj016SvRYuOT38U0QS6wxQmbgjDDXsQEMAEzTTWssTX6txE9N" +
            "eg5tA3CEzCBthNFMAAMA0zRvhaEqT2pfPzfxpZLeJzb5faRN4MOZIdUIpWOD1iaAAYBpmrW+3ORP7evXTnxi3wP7nXPOXf7L01nP" +
            "/+1Lf194fPv774rPaRmpRpAeG7QyAQwATFO91Uklf+vEp4TvBWlDlBphFBPAAMA01Vpb7eSXSvzekj4VKTP4RpiLCWAAYBr1VjZK" +
            "8o+e9KnkmmFuJoABgGnUWldobU9u8ktVebQT/+DPHhU93s2v/yV6PJ9UI8RWiXJNUGvtEAwATKNuAKnkpyR5cf2Wc659X1864UuR" +
            "MkTp2OD82gHn3E+/vzMnDkQdh/t/AAMAoIB4q5JO/hO7H5p83ierj0SdT2nixya9dh/dp9Z5xRrhN5v/nvz5xbvfLDzuzQQwADCN" +
            "WGtKrffH9vnfPHt98nivvP6Yc865M2/8MPn73OQPJWvtpE9F6/w5E5z74x7nXPh7Sh0T1JofgAGAadQNkJr8fp3/+J3NydfjxgCp" +
            "yc8lZu9Jn4rU++RMwI0BLu1dXXjszxOkmgAGAECQ4laUW/UJre3x6/zU15Tq81tJfh9tE3DfE80TcGuHWpkABgCm2ZP7xNg9O4nQ" +
            "XpKh/Xm0kn/uie/jv1/6POjf2M+DPnffBNz3RND3LLXL9fNrn95zLt8EMAAwTXb/SavqE7vGJzb5a/X1V/Y/KHq8EFvffSt6vNLP" +
            "KXbGOHQ9Qe2xAAwATJPcaqSqPrWTf/TED6FthLmaAAYApsmuAoWIvb/uKMnfW+L7+OdXagT63FKrRFx1yIe+99w74aTe/5gDBgCm" +
            "ie4vtar6tEr+3hM/lVIjaI0JSscCPucubl8xGDsWgAGAadTGACG0dmdunfwHVlaLnh/i1tZm1vPofeWawB8TSFE6FigFBgCmCfaT" +
            "tPr+IWL7/o8f+vXC4y9ufJ70OrmJf/Dny69Jvvnf6fXxuWi9XqoRcj/v1N0mao0FYABgmmZjAI5Rk1868UPH98+DHqeeR+rYgD5n" +
            "+vzp39DnHzs/UBsYAJhG3AClff8QtZO/VeKH4Izgn2/sedYyQSz+dQPUp08dC4SAAYBpWAPkVn9y6W1//twkbUXICL2cf62xAJni" +
            "3EW39IoxGACYRmwMMJe+/2jJz0HnnWoCa2MBGACYprt5gBCjJf9/bm4UPf8XB48WPb+VCUYBBgCm+YkBeqv+aCeKdPKHEv/OveV9" +
            "1727bi09Xq4Rck2QS2gs0Es1CAYApikeA2hXf3JJnfHNTUIu8UNJz8E9j8xQagTfBCFKryOQQqsaBAMA0wxTBZKqKxOxCcjhJ3Fs" +
            "4u97YPmVcLe/n74yyj++b4TcsYH0WGC0ahAMAEzTzABa1Z9Q37+06hOb/KGk5+Ce55uBXjfXBKlVodyxQC/VIA4YAJgmaACt+v9o" +
            "aCd/CDqutAmsAwMA0/xogNQ7vtQitvpTq+5fO/m51wmZIBateYHeqkHcjDAMAEyTXQXqdQaYI7fuH1rbUyv5udfl5g1yxwK9XUHm" +
            "Iz0jDAMA01SfB2i9+lOq798q+X18E9QaC6TS63wADABMU80An713cuHx0ec+rPXSWZReydULvc8LbLx7bOHxE89eqPr6MAAwjZoB" +
            "/MQHIAb//422EWAAYBoxA9y4uu6cc+7bLz+WOmQX9Fr98ZGqBvUGGeHBX/3OOefcoSNroseHAYBpig3w1bW3BU4DgDiop/Hw4dMi" +
            "x4MBgGmKDUAtESYANcAYAABBxKpAfsvEPACQ4P48gM58AAwATKM2E+zP4I1qBKqjU12d6uy9zQf41wWMWv/HWiAAKlJtNSi17N7u" +
            "BQba0npVMAwATDPM3qC1ofXzo18X0Ot1AL0AAwDTVDcAXfPJjQW095PJ3fWg12qQVPVH61pgIrS/E/YGBaAB2QZ4Z/1J59z9/YFo" +
            "n5Ze9wfK3fUgNBZoZQJuPyCi9F5ivUL/zwjcIQaAAn40AO2VePiZt7raIzT2zuO0V2XqfYFLxwJELRNwyV+r7x97f4Be9gQlaAc5" +
            "3CUSgB0ExwCvvXrKOXf/PgHvX9rug1m7T4A/FqhtgtjkR90/DRgAmKbZTLDWfEBoLFB6x/RUE/jk3iXSpzT5U++Vlnuf4F7r/wQM" +
            "AEwzzFqg2GpQLKW7IXMmILg7ycQmvA9X5Snt80vX/Xur/oSAAYBpig3Q64xwrXkBP4E5IxChO8qH6vmlia9V99dGegaYgAGAaXZx" +
            "v+DuGsndN7j0nmGxd45JHQOkGoCQ6huXXk8gVdfPfX/Sd4YnUqs/uQbgZoAJGACYZpgqEJFqgtixQOn8AEfrmdnayT8aMAAwjZgB" +
            "tKtB/szwaCaoTavkl5qnIbSqPwQMAEzDGoC7PkBrdWhobVBtOBP4v+8Frr7f23nWWvsTqv4QMAAwTfIYYOPK5aW/n8tYgPATtBcj" +
            "SCe+tb4/AQMA00QbIJT8UsSOBWqbgOBWkWobIbSGp/fkb73unwMGAKZZOkLeCa0Noj4+QVUgwq8Gaa8RIqSuF0g1go/2DmulZild" +
            "3Zn6Odda80PEVn8IGACYZri1QCFKTZA7NiB6q7sTUsk/N2AAYJroMQAxyliAkKpPl44NaiN1JVetqk/tvj8BAwDTqI0BpHeQqzU/" +
            "wOEnam9GkL52d271fg4YAJgmeQxAtBoLELljAkJ67UptI2gnPqGd/K36/gQMAEwjbgCiNxMQ2qsYR6P082iV/AQMAEAB2QYgYscC" +
            "BLePEMGZ4PzadkK8uD69c1qpCYi5G0HqfXPJH/qe/OQnavf9CRgAmKbYAIRWVej4nc3J17u0d3Xy5zDBNNrJH/s9ta76+MAAwDTq" +
            "BiBSTUDHefPs9cnjvfL6Y845uTEBEVr12LsZtM4/1OcPfU/+99uq6uMDAwDTiBmAyK0KEX5SnNj90OTzuDGAT+k+Q7Hr4GubodZ5" +
            "xdb5uTHAxbvfLDzuJfkJGACYRtwAhLQJ6Dhcnz8WqZ3nertCSspApas5aUzQa5/fBwYAplE3ABFrAh9KAEJqhzntPUilDaE9xpBa" +
            "xy+9xoeAAQBQQM0AROr8AIefCMQoRugNrcQnSvfy1O77EzAAMI26AYhRTOAzuhm0rtEdPfkJGACYppoBiFFN4BNrho13j2Ud/+hz" +
            "Hyb9fa3dGOaS/AQMAExT3QCElAmI1kbwIUNIGaDVfjtaiU+0Sn4CBgCmaWYAopYJiFZG+Oy9k1F/98SzF5TPZDlc4hNzSX4CBgCm" +
            "aW4AIrR2iBjVCL0aoHbiE62Tn4ABgGm6aIU70TIB0doInAlqJX+txCd6TX4CBgCm6ao1ThGqEhFaRiCkzHDj6vrkzw8dWRM5PhFK" +
            "ekLrDuy9VHlCwADANF23zp1ojw2IWCNwxJqCTJCa/LHJzqGd+ETvyU/AAMA0Q7TSKaRnkEOUmqE2WknvM0pfnwMGAKYZstXuhBsb" +
            "SBsgFm1T1Ep2jlH7+hwwADDN0K13Ct8IrRNzdOaW+D4wADDNrFrzFDBCGnNPfB8YAJhm1q17Ct8IhDUzcNWquSe+DwwATGOqtS9j" +
            "rmZA0i8HBgCmQQoE4MzgU9sUsTPOSPrlwADANEgHIWJNIQWSXQYYAAAAAAAG+R/cgu8rDTCOxgAAAABJRU5ErkJggg=="
        case .joystickKnob: return "iVBORw0KGgoAAAANSUhEUgAAAGAAAABgCAYAAADimHc4AAAF4klEQVR4nO2dT4hVVRzHf0ZJ6DANMcQUgUMN0sJCTALFVUq4EkEZ" +
            "ooWUhNimhUXS2FYjSaEWFSEaLkTEYBACBXMlCjHIoC4GcVMEtZB4CtWihS6e33me372/d86555z7u5O/z8a5d+77M97v55zfOe/c" +
            "+4gM43FmmfYbkJgYW3E/5/P92funk3/rE9pv4HFHPRU86bu3jBZ9veMX7znb2maYAcq0fvaR+NJJjwVmtG2EGaDMk6VfoFTiT14e" +
            "c7Z3beolPd/tn9/Hj/eJiKY2HyOi8kaYAcpkP7upVQ1Pto8VT49EHb9z/e+1+2c+na7dDxNAbiPMAGWync3Ytj426ZzY5PvgZviM" +
            "yGWCGaBM8llc6snntG2CGaBM47MXmvzUxIPSyQdjo88621tWX3e2uRGpJpgBykSftbaSf/qz+sSv3bCxdv/81StBx6/bUX8cTz6n" +
            "lAlmgDLBZ6t08hd+esvZDk100+PBm+8tBLy7AblNMAOUyTYb6kv+ydkLzvbyuR1EJCcU+6ttdn3SZfrHX/vRfR0Yc3SPe/S+74f3" +
            "BRdvvUZEVROaYgYo422nfG1/aPKReA434Jf/PiIior1v1x+fCqqdo3v+Cno/vj4CJjTtC8wAZbx9QOnPbv99+St3x8JvRV6H1/m8" +
            "rZeMCOXQ52eIaGACPmEbef3roY8zA5QRDfCtTAut99946kj/B9a2VpJfCN8IF8CISxvc/ZdOvEJEcl/gq4rw/yj1BWaAMmIPPbNz" +
            "otaA0OTzkS3wJf/Gwz4gtQoKTb4Eks9H2NI4YeK5F4iIaM3YeSIiOvid2/YvG582A7pIpQ9IXZUszWKivn9VeNyNTNVPavIB2nw+" +
            "Uka1BBOQfB9SX2AGKFNsZVxldnJ93wBf0pu2/bmSL8FHyBOz94Qj+xzY+yERVfsCjhmgTKVnblr9oOrhyd/9ZdO3Fkbp5ANURZx3" +
            "9tebEFoNmQHKLPYBua7Jkufx84Lk+0aquUDST32RNjfGqyEzQJni1wfkhicflDKB1/nVz57XJD2/GaBMsgFtr1iTqhGQy4TQEa4P" +
            "33jADFCmsQE8+dK6nFSk5K+8u8nZ/vuZy852UxNyJT8UM0AZrwF8BNy1Nh/cOXCNiIjGD65z9oeakDv5N3tbiWgwIpYwA5QJ7gOk" +
            "5B//2N1OnfsJTf6vh4fPMnIkE2KTX1nJJ8yKTk6+1P+hN/z5zABlvAbgCvSzc2FtP9Zgxs4F8VlNJDW0D/CRmvxQkPyR3jdBx5sB" +
            "yiSPhNHm89XHofjm8yUTeLXjezwonfxYzABl1GZDYz/Jiu0TSiWfj/gnJ7cNPd4+E+44rRuQ+hmuz4S22vxcmAHKLBowWLE12uiz" +
            "Yd9saO7VC9yEpZJ8WxnXMSp9AO4eyK+MwV1Ezs69GPTEmCPyXXWYSlvJH6yG6I93JOOlEfDzU+/W7jcDlMlWBWFEzGdH21q3Uz75" +
            "Lmfm0+p/YAYoUzEgtRry3ZshN6XnduavnnP2N/377BqxjiJeI4Y1jI/cUZaIBtfD8mqI1/l8pIqqIVdVVDr502vP1f5eavtR/fC2" +
            "H9WPGdBRxCrokTNW2xdgXIDrZDmDa6zcK9D5NVaxdDX5EnaviI4TfLcUqS+QDOBwE1BNhI4PSif/0Ad3an8/8+340Mc3bfuBGaCM" +
            "dySMMzi1+ZhjwuL9cSJN4PBqqa25nU+233z4E/6Nq+9Tkw/MAGWyzQXhbiGSCbzq4XclAbyvODybx4BB4ocT2ubnwgxQpvGdc6Wq" +
            "CMT2Cb47VuW6Xyg/3jerCXjyU9t+YAYok3z39Fwm8GqHt9m5DPC18ZxSyQdmgDLZvkGDmwB8RnRtraYv8SA1+cAMUCb7tyiFmoBr" +
            "qHKzVJIPzABlin+TXqgRoKkZocmXRrK+xAP7Jr3/GcW/O1fqG1aucq90xz0VQoEpsddkAd+6ndxtvYQZoIzaN2r/cfuHqMfFGhK6" +
            "Mg20lXiOGaBM6wZweNUUa0YspauaWMwAZdQNkMh1F0egnXQJM8AwDEUeAJfEYzhSr3gvAAAAAElFTkSuQmCC"
        }
    }
}

func controlUIImage(_ asset: ControlUIAsset) -> UIImage? {
    guard let data = Data(base64Encoded: asset.base64) else { return nil }
    return UIImage(data: data)
}

/// SwiftUI image with nearest-neighbor (pixel art) interpolation.
func controlUIImageView(_ asset: ControlUIAsset) -> Image {
    if let ui = controlUIImage(asset) {
        return Image(uiImage: ui).interpolation(.none)
    }
    return Image(systemName: "circle")
}
