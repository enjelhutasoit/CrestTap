import CrestTap
import XCTest

final class MeterTests: XCTestCase {
    func testFiniteBlocksPreserveMagnitudeAndUseAnInclusiveThreshold() {
        let cases: [([Float], Float, Bool)] = [
            ([], 0, false),
            ([-0.0, 0.0], 0, false),
            ([0.25, -0.75], 0.75, false),
            ([-1], 1, true),
            ([1], 1, true),
            ([-1.25, 0.5], 1.25, true)
        ]
        for (samples, peak, reachesFullScale) in cases {
            let reading = Meter.read(samples)
            XCTAssertTrue(reading.isValid)
            XCTAssertEqual(reading.frames, UInt32(samples.count))
            XCTAssertEqual(reading.peak, peak)
            XCTAssertEqual(reading.reachesFullScale, reachesFullScale)
        }
    }

    func testNonfiniteSampleInvalidatesEvenAnEarlierFullScalePeak() {
        for badSample in [Float.nan, .infinity, -.infinity] {
            let reading = Meter.read([1.25, badSample])
            XCTAssertFalse(reading.isValid)
            XCTAssertFalse(reading.reachesFullScale)
            XCTAssertEqual(reading.peak, 0)
            XCTAssertEqual(reading.frames, 2)
        }
    }

    func testBorrowedSliceUsesOnlyItsOwnSamples() {
        let input: [Float] = [2, -0.5, 0.25, -3]
        let reading = input.withUnsafeBufferPointer {
            Meter.read(UnsafeBufferPointer(rebasing: $0[1..<3]))
        }
        XCTAssertEqual(reading, Meter.read([-0.5, 0.25]))
    }
}
