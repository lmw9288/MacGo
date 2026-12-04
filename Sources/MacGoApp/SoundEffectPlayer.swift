import AVFoundation
import Foundation
#if os(iOS)
import UIKit
#endif

@MainActor
final class SoundEffectPlayer {
    static let shared = SoundEffectPlayer()

    private let engine = AVAudioEngine()
    private let playerNode = AVAudioPlayerNode()
    private let format: AVAudioFormat
    private var clackBuffer: AVAudioPCMBuffer?
    private var captureBuffer: AVAudioPCMBuffer?
    private var tickBuffer: AVAudioPCMBuffer?
    private var isStarted = false

    private init() {
        let sampleRate: Double = 44100
        self.format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1)!
        self.clackBuffer = Self.makeWoodClackBuffer(format: format)
        self.captureBuffer = Self.makeCaptureBuffer(format: format)
        self.tickBuffer = Self.makeByoyomiTickBuffer(format: format)
        engine.attach(playerNode)
        engine.connect(playerNode, to: engine.mainMixerNode, format: format)
    }

    func playByoyomiTick(urgent: Bool) {
        #if os(iOS)
        if urgent {
            UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        }
        #endif
        playBuffer(tickBuffer)
    }

    func playStoneSound() {
        #if os(iOS)
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        #endif
        playBuffer(clackBuffer)
    }

    func playCaptureSound() {
        #if os(iOS)
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        #endif
        playBuffer(captureBuffer ?? clackBuffer)
    }

    func playSuccessHaptic() {
        #if os(iOS)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        #endif
    }

    func playWarningHaptic() {
        #if os(iOS)
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
        #endif
    }

    private func playBuffer(_ buffer: AVAudioPCMBuffer?) {
        guard let buffer else { return }
        if !isStarted {
            do {
                try engine.start()
                isStarted = true
            } catch {
                return
            }
        }
        playerNode.stop()
        playerNode.scheduleBuffer(buffer, at: nil, options: [], completionHandler: nil)
        playerNode.play()
    }

    private static func makeCaptureBuffer(format: AVAudioFormat) -> AVAudioPCMBuffer? {
        let sampleRate = format.sampleRate
        let duration = 0.14
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else {
            return nil
        }
        buffer.frameLength = frameCount
        guard let channelData = buffer.floatChannelData?[0] else { return nil }
        for i in 0..<Int(frameCount) {
            let t = Double(i) / sampleRate
            let env1 = exp(-t * 85.0)
            let tap1 = (sin(2.0 * .pi * 460.0 * t) * 0.5 + sin(2.0 * .pi * 1550.0 * t) * 0.35) * env1
            let t2 = max(0, t - 0.055)
            let env2 = t >= 0.055 ? exp(-t2 * 70.0) : 0.0
            let tap2 = (sin(2.0 * .pi * 620.0 * t2) * 0.45 + sin(2.0 * .pi * 1920.0 * t2) * 0.3) * env2
            channelData[i] = Float((tap1 + tap2) * 0.65)
        }
        return buffer
    }

    private static func makeWoodClackBuffer(format: AVAudioFormat) -> AVAudioPCMBuffer? {
        let sampleRate = format.sampleRate
        let duration = 0.065
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else {
            return nil
        }
        buffer.frameLength = frameCount
        guard let channelData = buffer.floatChannelData?[0] else { return nil }

        for i in 0..<Int(frameCount) {
            let t = Double(i) / sampleRate
            let env = exp(-t * 95.0)
            let body = sin(2.0 * .pi * 420.0 * t) * 0.55
            let click = sin(2.0 * .pi * 1380.0 * t) * exp(-t * 180.0) * 0.45
            let noise = Double.random(in: -0.15...0.15) * exp(-t * 240.0)
            channelData[i] = Float((body + click + noise) * env * 0.65)
        }
        return buffer
    }

    private static func makeByoyomiTickBuffer(format: AVAudioFormat) -> AVAudioPCMBuffer? {
        let sampleRate = format.sampleRate
        let duration = 0.055
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else {
            return nil
        }
        buffer.frameLength = frameCount
        guard let channelData = buffer.floatChannelData?[0] else { return nil }
        for i in 0..<Int(frameCount) {
            let t = Double(i) / sampleRate
            let env = exp(-t * 90.0)
            let tone = sin(2.0 * .pi * 980.0 * t) * 0.45
            channelData[i] = Float(tone * env)
        }
        return buffer
    }
}
