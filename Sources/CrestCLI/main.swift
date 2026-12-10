import CrestTap
import Darwin
import Foundation

func fail(_ message: String, code: Int32) -> Never {
    FileHandle.standardError.write(Data((message + "\n").utf8))
    exit(code)
}

let arguments = Array(CommandLine.arguments.dropFirst())
if arguments == ["--self-test"] {
    let reading = Meter.read([-1.0, 0.5])
    guard reading.frames == 2, reading.peak == 1, reading.reachesFullScale else {
        fail("Meter self-test failed", code: 1)
    }
    print("Meter self-test passed")
} else if arguments.count == 2, arguments[0] == "analyze" {
    let url = URL(fileURLWithPath: arguments[1])
    do {
        try FileAnalyzer.analyze(url) { start, reading in
            let status: String
            if !reading.isValid {
                status = "invalid"
            } else {
                status = reading.reachesFullScale ? "full-scale" : "below"
            }
            print("\(start)\t\(reading.frames)\t\(reading.peak)\t\(status)")
        }
    } catch {
        fail("\(url.path): \(error.localizedDescription)", code: 1)
    }
} else {
    fail("Usage: cresttap analyze <path> | cresttap --self-test", code: 64)
}
