import Foundation
import SwiftUI
import UniformTypeIdentifiers

struct MeterView: View {
    private enum Phase {
        case idle
        case reading(URL)
        case complete(String, FileReport)
        case failed(String)
    }

    @State private var phase: Phase = .idle
    @State private var showingImporter = false

    private var fileToRead: URL? {
        if case .reading(let url) = phase { return url }
        return nil
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Button("Choose audio file", systemImage: "waveform") {
                        showingImporter = true
                    }
                    .disabled(fileToRead != nil)
                } footer: {
                    Text("Measures the first audio channel on this device.")
                }

                switch phase {
                case .idle:
                    Text("Choose a recording to locate blocks that reach digital full scale.")
                case .reading(let url):
                    ProgressView("Reading \(url.lastPathComponent)")
                case .failed(let message):
                    Text(message).foregroundStyle(.red)
                case .complete(let name, let report):
                    Section(name) {
                        LabeledContent("Frames", value: report.frames.formatted())
                        LabeledContent("Peak (linear)", value: report.peak.map { String($0) } ?? "No valid samples")
                        LabeledContent("Full-scale blocks", value: report.fullScaleBlocks.formatted())
                        if report.invalidBlocks > 0 {
                            LabeledContent("Invalid blocks", value: report.invalidBlocks.formatted())
                        }
                    }
                    if !report.recentStarts.isEmpty {
                        Section("Latest full-scale blocks (\(report.recentStarts.count))") {
                            ForEach(report.recentStarts.reversed(), id: \.self) { frame in
                                let seconds = Double(frame) / report.sampleRate
                                LabeledContent("Frame \(frame)", value: "\(seconds.formatted(.number.precision(.fractionLength(3)))) s")
                            }
                        }
                    }
                }
            }
            .navigationTitle("CrestTap")
            .fileImporter(isPresented: $showingImporter, allowedContentTypes: [.audio]) { result in
                switch result {
                case .success(let url):
                    phase = .reading(url)
                case .failure(let error):
                    if (error as NSError).domain == NSCocoaErrorDomain,
                       (error as NSError).code == CocoaError.userCancelled.rawValue { return }
                    phase = .failed(error.localizedDescription)
                }
            }
            .task(id: fileToRead) {
                guard let url = fileToRead else { return }
                do {
                    let report = try await FileReport.read(url)
                    try Task.checkCancellation()
                    phase = .complete(url.lastPathComponent, report)
                } catch {
                    if !Task.isCancelled { phase = .failed(error.localizedDescription) }
                }
            }
        }
    }
}
