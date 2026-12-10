import CrestTap
import Foundation

struct FileReport: Sendable {
    private(set) var frames: Int64 = 0
    private(set) var peak: Float?
    private(set) var invalidBlocks = 0
    private(set) var fullScaleBlocks = 0
    private(set) var recentStarts: [Int64] = []
    private(set) var sampleRate: Double = 0

    @concurrent
    static func read(_ url: URL) async throws -> FileReport {
        try Task.checkCancellation()
        let hasAccess = url.startAccessingSecurityScopedResource()
        defer {
            if hasAccess { url.stopAccessingSecurityScopedResource() }
        }

        var report = FileReport()
        try FileAnalyzer.analyze(url, onSampleRate: { report.sampleRate = $0 }) { start, reading in
            try Task.checkCancellation()
            report.frames += Int64(reading.frames)
            guard reading.isValid else {
                report.invalidBlocks += 1
                return
            }
            report.peak = max(report.peak ?? 0, reading.peak)
            if reading.reachesFullScale {
                report.fullScaleBlocks += 1
                if report.recentStarts.count == 100 {
                    report.recentStarts.removeFirst()
                }
                report.recentStarts.append(start)
            }
        }
        return report
    }
}
