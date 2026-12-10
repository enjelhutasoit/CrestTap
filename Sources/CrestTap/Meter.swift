import CrestCore

public struct PeakReading: Equatable, Sendable {
    /// Maximum absolute sample amplitude, in linear full-scale units.
    public let peak: Float
    public let frames: UInt32
    public let isValid: Bool

    public var reachesFullScale: Bool { isValid && peak >= 1 }
}

public enum Meter {
    /// Measures one mono PCM block. Any nonfinite sample invalidates the whole block.
    /// An empty block is valid and has a peak of zero.
    /// - Precondition: The block contains at most UInt32.max samples.
    public static func read(_ samples: UnsafeBufferPointer<Float>) -> PeakReading {
        guard let frames = UInt32(exactly: samples.count) else {
            preconditionFailure("A PCM block must fit in a 32-bit frame count.")
        }
        let value = crest.measure(samples.baseAddress, frames)
        return PeakReading(peak: value.peak, frames: value.frames, isValid: value.valid)
    }

    /// Measures a single block of up to UInt32.max samples.
    public static func read(_ samples: [Float]) -> PeakReading {
        samples.withUnsafeBufferPointer { read($0) }
    }
}
