import CrestTap
import XCTest

final class MeterTests: XCTestCase {
    func testSharedConsumerFixtures() throws {
        let url = try XCTUnwrap(Bundle.module.url(forResource: "meter-cases", withExtension: "txt", subdirectory: "Fixtures"))
        let text = try String(contentsOf: url, encoding: .utf8)
        for row in text.split(whereSeparator: \.isNewline) {
            let fields = row.components(separatedBy: "|")
            guard fields.count == 4 else { return XCTFail("Invalid fixture: \(row)") }
            let samples = try fields[0].split(separator: ",").map { try XCTUnwrap(Float($0)) }
            let reading = Meter.read(samples)
            XCTAssertEqual(reading.peak, try XCTUnwrap(Float(fields[1])), String(row))
            XCTAssertEqual(reading.frames, try XCTUnwrap(UInt32(fields[2])), String(row))
            XCTAssertEqual(reading.isValid, fields[3] == "0", String(row))
        }
    }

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
