import CrestTap
import Foundation
import XCTest

final class FileAnalyzerTests: XCTestCase {
    func testReportsFirstChannelPeaksAndPartialTail() throws {
        // Stereo signed 16-bit PCM. Channel 1 is always at full scale.
        var pcm = Data()
        for frame in 0..<600 {
            let left: Int16 = frame == 300 ? .min : (frame == 599 ? 16_384 : 0)
            append(left, to: &pcm)
            append(Int16.min, to: &pcm)
        }

        let file = try temporaryWAV(pcm)
        defer { try? FileManager.default.removeItem(at: file) }
        let original = try Data(contentsOf: file)
        var starts: [Int64] = []
        var readings: [PeakReading] = []
        var sampleRates: [Double] = []
        try FileAnalyzer.analyze(file, onSampleRate: { sampleRates.append($0) }) { start, reading in
            XCTAssertEqual(sampleRates, [48_000])
            starts.append(start)
            readings.append(reading)
        }

        XCTAssertEqual(starts, [0, 256, 512])
        XCTAssertEqual(readings.map(\.frames), [256, 256, 88])
        XCTAssertEqual(readings.map(\.peak), [0, 1, 0.5])
        XCTAssertEqual(readings.map(\.reachesFullScale), [false, true, false])
        XCTAssertEqual(try Data(contentsOf: file), original)
    }

    func testUnreadableHeaderThrowsBeforeReportingAnyBlocks() throws {
        let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".wav")
        try Data("invalid WAV".utf8).write(to: file)
        defer { try? FileManager.default.removeItem(at: file) }
        XCTAssertThrowsError(try FileAnalyzer.analyze(file) { _, _ in
            XCTFail("A corrupt header yielded an audio block")
        })
    }

    private func temporaryWAV(_ pcm: Data) throws -> URL {
        var wav = Data("RIFF".utf8)
        append(UInt32(36 + pcm.count), to: &wav)
        wav.append(contentsOf: "WAVEfmt ".utf8)
        append(UInt32(16), to: &wav)
        append(UInt16(1), to: &wav) // PCM
        append(UInt16(2), to: &wav) // channels
        append(UInt32(48_000), to: &wav)
        append(UInt32(192_000), to: &wav) // bytes per second
        append(UInt16(4), to: &wav) // bytes per frame
        append(UInt16(16), to: &wav) // bits per sample
        wav.append(contentsOf: "data".utf8)
        append(UInt32(pcm.count), to: &wav)
        wav.append(pcm)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".wav")
        try wav.write(to: url)
        return url
    }

    private func append<T: FixedWidthInteger>(_ value: T, to data: inout Data) {
        withUnsafeBytes(of: value.littleEndian) { data.append(contentsOf: $0) }
    }
}
