import AVFAudio
import Foundation

public enum FileAnalyzer {
    /// Synchronously reports the first channel's linear sample peak in blocks of up to
    /// 256 frames. Each position is a zero-based frame offset in the source audio.
    /// Reading or callback errors stop analysis and propagate to the caller.
    public static func analyze(
        _ url: URL,
        onBlock: (_ startFrame: Int64, _ reading: PeakReading) throws -> Void
    ) throws {
        try analyze(url, onSampleRate: { _ in }, onBlock: onBlock)
    }

    /// Reports the decoded sample rate before the first block so clients can
    /// convert frame offsets to seconds using the same open file.
    public static func analyze(
        _ url: URL,
        onSampleRate: (Double) -> Void,
        onBlock: (_ startFrame: Int64, _ reading: PeakReading) throws -> Void
    ) throws {
        let file = try AVAudioFile(forReading: url, commonFormat: .pcmFormatFloat32, interleaved: false)
        let blockSize: AVAudioFrameCount = 256
        guard let buffer = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: blockSize) else {
            throw CocoaError(.fileReadUnknown)
        }

        onSampleRate(file.processingFormat.sampleRate)
        var startFrame: Int64 = 0
        let totalFrames = file.length
        while startFrame < totalFrames {
            let remaining = totalFrames - startFrame
            let requested = AVAudioFrameCount(min(Int64(blockSize), remaining))
            try file.read(into: buffer, frameCount: requested)
            let count = Int(buffer.frameLength)
            guard count > 0 else { throw CocoaError(.fileReadCorruptFile) }
            guard let firstChannel = buffer.floatChannelData?[0] else {
                throw CocoaError(.fileReadUnknown)
            }
            let samples = UnsafeBufferPointer(start: firstChannel, count: count)
            try onBlock(startFrame, Meter.read(samples))
            startFrame += Int64(count)
        }
    }
}
