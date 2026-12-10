import CrestC
import Foundation

#if hasFeature(CxxInterop)
#error("This consumer verifies the C import path with C++ interoperability disabled.")
#endif

// Each row contains samples, expected linear peak, frame count and invalid flag.
guard CommandLine.arguments.count == 2 else { fatalError("Usage: CrestTapCTestHost <fixture-path>") }
let fixture = URL(fileURLWithPath: CommandLine.arguments[1])
let text = try String(contentsOf: fixture, encoding: .utf8)
for row in text.split(whereSeparator: \.isNewline) {
    let fields = row.components(separatedBy: "|")
    precondition(fields.count == 4, "Invalid fixture: \(row)")
    let samples = fields[0].split(separator: ",").map { Float($0)! }
    let reading = samples.withUnsafeBufferPointer {
        crest_measure_v1($0.baseAddress, UInt32($0.count))
    }
    precondition(reading.peak == Float(fields[1]) && reading.frames == UInt32(fields[2])
                 && reading.invalid == UInt32(fields[3]), "Unexpected reading: \(row)")
}
print("Swift consumer verified CrestC fixture readings.")
