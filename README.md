<p align="center"><img src="Docs/Assets/cresttap.svg" width="72" alt="CrestTap waveform with a highlighted sample peak"></p>
<h1 align="center">CrestTap</h1>
<p align="center"><a href="https://github.com/enjelhutasoit/CrestTap/actions/workflows/verify.yml"><img src="https://github.com/enjelhutasoit/CrestTap/actions/workflows/verify.yml/badge.svg?branch=main" alt="CrestTap verification on main"></a> <a href="Package.swift"><img src="https://img.shields.io/badge/Swift%20tools-6.2-orange" alt="Swift tools 6.2"></a> <a href="Package.swift"><img src="https://img.shields.io/badge/platforms-iOS%2017%2B%20%7C%20macOS%2014%2B-blue" alt="iOS 17 and macOS 14 or later"></a></p>

Find which parts of a local audio file reach digital full scale, or measure a mono PCM block in Swift.

```swift
import CrestTap

let reading = Meter.read([-0.25, -1.0, 0.5])
print(reading.peak, reading.reachesFullScale) // 1.0 true
```

Pass linear Float32 PCM. Empty input yields a valid zero peak. Any NaN or infinity invalidates the whole block and preserves its frame count. Values above 1.0 remain measurable. Each call accepts up to `UInt32.max` samples, and the buffer overload borrows storage only for that call.

### Analyze a file on macOS

```sh
xcrun swift run -j 2 cresttap analyze "/path/to/recording.wav"
xcrun swift run -j 2 cresttap --self-test
```

The CLI writes one tab-separated row per block of up to 256 frames. Columns are zero-based start frame, frame count, linear sample peak, and status (`below`, `full-scale`, or `invalid`). For multichannel files it measures only the first channel. A decoding error goes to stderr and returns a nonzero exit status. Rows emitted before the error describe the decoded prefix.

Swift clients can stream the same readings with `try FileAnalyzer.analyze(url) { startFrame, reading in … }`. Analysis runs synchronously on the calling thread.

### Open a recording on iOS

Open `CrestTap.xcodeproj` in Xcode 26.3, select the **CrestTapDemo** scheme and run on an iOS 17+ device or installed simulator. Tap **Choose audio file**. The report shows the first channel’s maximum linear sample peak, total full-scale block count and the latest 100 hit positions in frames and seconds. Each timestamp marks the start of its block.

To compile for iPhone without a simulator or signing:

```sh
xcodebuild -project CrestTap.xcodeproj -scheme CrestTapDemo -configuration Debug \
  -destination 'generic/platform=iOS' -jobs 2 CODE_SIGNING_ALLOWED=NO build
```

### Integrate

Link the **CrestTap** Swift package product. In an Xcode consumer select **C++ / Objective-C++** interoperability and the **C++20** language dialect. In a Swift package use `.interoperabilityMode(.Cxx)` on the importing target and `cxxLanguageStandard: .cxx20` on the package.

A C consumer can link **CrestC**, include `CrestC.h`, and call `crest_measure_v1`. The implementation links against the platform C++ runtime.

### Test

With Xcode 26.3 selected, run these commands from the repository root on macOS:

```sh
xcrun swift test -j 2
sh Scripts/test-c-abi.sh
```

The Swift tests exercise the public API. The second command compiles an independent C11 caller and links it to the C++20 implementation. Both run on the host without an iOS simulator.

GitHub Actions also runs the CLI against a generated stereo WAV and a corrupt file, then compiles the iOS demo for a generic iPhone destination. To run the same CLI check locally:

```sh
xcrun swift build -j 2 --product cresttap
python3 Scripts/test-cli.py "$(xcrun swift build --show-bin-path)/cresttap"
```

The standalone Swift package in `Hosts/CTestHost` links only the `CrestC` product and uses the default Swift importer. Run it against the same readings exercised by the Swift API tests:

```sh
xcrun swift run --package-path Hosts/CTestHost -j 2 CrestTapCTestHost "$PWD/Tests/CrestTapTests/Fixtures/meter-cases.txt"
```
