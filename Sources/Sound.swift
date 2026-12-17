import AVFoundation
import QuartzCore

/// 音源ファイルなし。波形をすべてコードで生成する。
@MainActor final class Sound {
    static let shared = Sound()
    enum SFX: CaseIterable { case attack, hit, hurt, kill, level, button }

    private let engine = AVAudioEngine()
    private let music = AVAudioPlayerNode()
    private let voices = (0..<8).map { _ in AVAudioPlayerNode() }
    private let format = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 1)!
    private var sfx: [SFX: AVAudioPCMBuffer] = [:]
    private var loops: [Int: AVAudioPCMBuffer] = [:]
    private var next = 0
    private var track = -1          // -1 は拠点
    private var last: [SFX: TimeInterval] = [:]
    var muted = UserDefaults.standard.bool(forKey: "muted") {
        didSet {
            UserDefaults.standard.set(muted, forKey: "muted")
            if muted { music.stop(); voices.forEach { $0.stop() } } else { bgm(track) }
        }
    }

    private init() {
        try? AVAudioSession.sharedInstance().setCategory(.ambient)
        for n in voices + [music] {
            engine.attach(n)
            engine.connect(n, to: engine.mainMixerNode, format: format)
        }
        music.volume = 0.35
        for s in SFX.allCases { sfx[s] = make(s) }
    }

    /// 中断などで止まっていたら再開し、BGMを鳴らし直す
    private func ready() -> Bool {
        if engine.isRunning { return true }
        try? AVAudioSession.sharedInstance().setActive(true)
        do { try engine.start() } catch { return false }
        startLoop()
        return true
    }

    func play(_ s: SFX) {
        let now = CACurrentMediaTime()
        guard !muted, now - (last[s] ?? 0) > 0.05, let b = sfx[s], ready() else { return }
        last[s] = now
        let v = voices[next]
        next = (next + 1) % voices.count
        v.stop()
        v.scheduleBuffer(b, at: nil, options: [], completionHandler: nil)
        v.play()
    }

    func bgm(_ t: Int) {
        let changed = t != track
        track = t
        guard !muted else { return }
        if !engine.isRunning { _ = ready() } else if changed || !music.isPlaying { startLoop() }
    }

    private func startLoop() {
        guard !muted, engine.isRunning else { return }
        let b = loops[track] ?? compose(track)
        loops[track] = b
        music.stop()
        music.scheduleBuffer(b, at: nil, options: .loops, completionHandler: nil)
        music.play()
    }

    private func buffer(_ sec: Double, _ f: (Double) -> Double) -> AVAudioPCMBuffer {
        let n = Int(sec * 44100)
        let b = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(n))!
        b.frameLength = AVAudioFrameCount(n)
        let p = b.floatChannelData![0]
        for i in 0..<n { p[i] = Float(max(-1, min(1, f(Double(i) / 44100)))) }
        return b
    }

    private func sine(_ hz: Double, _ t: Double) -> Double { sin(2 * .pi * hz * t) }

    private func make(_ s: SFX) -> AVAudioPCMBuffer {
        var low = 0.0
        func noise(_ k: Double) -> Double { low += (Double.random(in: -1...1) - low) * k; return low }
        switch s {
        case .attack: return buffer(0.14) { t in noise(0.35) * sin(.pi * t / 0.14) * 0.5 }
        case .hit: return buffer(0.12) { t in (noise(0.6) * 0.5 + self.sine(180 - 600 * t, t) * 0.5) * exp(-t * 30) * 0.8 }
        case .hurt: return buffer(0.25) { t in (self.sine(140 - 200 * t, t) > 0 ? 0.35 : -0.35) * exp(-t * 10) }
        case .kill: return buffer(0.35) { t in (noise(0.2) + self.sine(320 - 500 * t, t) * 0.4) * exp(-t * 9) * 0.7 }
        case .level: return buffer(0.8) { t in
            let notes = [523.25, 659.25, 783.99, 1046.5]
            let i = min(3, Int(t / 0.12))
            return (self.sine(notes[i], t) + self.sine(notes[i] * 2, t) * 0.3) * 0.3 * min(1, (0.8 - t) * 3)
        }
        case .button: return buffer(0.06) { t in self.sine(880, t) * exp(-t * 60) * 0.25 }
        }
    }

    /// 8小節のループ。エリアごとに調・テンポ・音階を変える
    private func compose(_ t: Int) -> AVAudioPCMBuffer {
        let i = min(max(t + 1, 0), 7)
        let root = [130.8, 110.0, 146.8, 98.0, 103.8, 123.5, 92.5, 87.3][i]
        let bpm = [84.0, 104, 92, 132, 96, 124, 76, 112][i]
        let minor = [0, 2, 3, 5, 7, 8, 10]
        let scales = [[0, 2, 4, 5, 7, 9, 11], minor, [0, 2, 3, 5, 7, 9, 10], [0, 1, 4, 5, 7, 8, 10],
                      [0, 1, 3, 5, 7, 8, 10], minor, [0, 2, 3, 5, 7, 8, 11], [0, 1, 3, 5, 6, 8, 10]]
        let sc = scales[i]
        let chords = [0, 5, 3, 4, 0, 5, 6, 4]
        let arp = [0, 2, 4, 7, 4, 2, 4, 2]
        let beat = 60 / bpm
        func freq(_ d: Int) -> Double { root * pow(2, Double(sc[d % 7] + 12 * (d / 7)) / 12) }
        return buffer(beat * 32) { time in
            let c = chords[Int(time / (beat * 4)) % 8]
            let step = Int(time / (beat / 2))
            let st = time.truncatingRemainder(dividingBy: beat / 2)
            let bt = time.truncatingRemainder(dividingBy: beat)
            let bar = time.truncatingRemainder(dividingBy: beat * 4)
            let fade = min(1, bar * 8) * min(1, (beat * 4 - bar) * 8)
            let pad = (self.sine(freq(c), time) + self.sine(freq(c + 2), time) + self.sine(freq(c + 4), time)) * 0.07 * fade
            let bass = self.sine(freq(c) / 2, bt) * exp(-bt * 3) * 0.3
            let lead = self.sine(freq(c + arp[step % 8]) * 2, st) * exp(-st * 9) * min(1, st * 200) * 0.16
            let kick = t < 0 ? 0 : self.sine(90 - 160 * min(bt, 0.25), bt) * exp(-bt * 18) * 0.35
            return pad + bass + lead + kick
        }
    }
}
