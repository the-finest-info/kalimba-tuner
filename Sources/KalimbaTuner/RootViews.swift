import SwiftUI
import TunerAudio
import TunerCore

/// The window: the splash screen, then the tuning view with the summary (TS-3.4).
struct RootView: View {
  @ObservedObject var model: AppModel
  let picture: NSImage
  let geometry: TineGeometry
  let splash: NSImage?

  var body: some View {
    ZStack {
      TuningView(model: model, picture: picture, geometry: geometry)
        .opacity(model.showSplash ? 0 : 1)
      if model.showSplash, let splash {
        SplashView(image: splash)
          .transition(.opacity)
      }
    }
    .animation(.easeOut(duration: 0.4), value: model.showSplash)
    .sheet(isPresented: summaryBinding) {
      SummaryView(model: model)
    }
  }

  private var summaryBinding: Binding<Bool> {
    Binding(
      get: { model.summaryVisible && !model.showSplash }, set: { if !$0 { model.closeSummary() } })
  }
}

/// The splash screen (FR-3.5).
struct SplashView: View {
  let image: NSImage

  var body: some View {
    ZStack {
      Color.black
      Image(nsImage: image)
        .resizable()
        .scaledToFit()
        .frame(maxWidth: 640, maxHeight: 400)
    }
  }
}

/// The summary after the last key (FR-1.4).
struct SummaryView: View {
  @ObservedObject var model: AppModel

  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      Text("Summary").font(.title)
      Text("\(tunedCount) of \(model.layout.keys.count) keys tuned")
        .foregroundStyle(.secondary)
      Grid(alignment: .leading, horizontalSpacing: 18, verticalSpacing: 6) {
        GridRow {
          Text("Tine")
          Text("Key")
          Text("Status")
          Text("Deviation")
        }
        .font(.headline)
        Divider()
        ForEach(rows) { row in
          GridRow {
            Text("\(row.key.position)").monospacedDigit()
            Text("\(row.key.letter) \(row.key.number)\(dots(row.key))  \(row.key.note.name)")
            Text(Texts.status(row.result.status))
              .foregroundStyle(row.result.status == .tuned ? Color.green : Color.secondary)
            Text(row.result.lastDeviation.map(Texts.cents) ?? "–").monospacedDigit()
          }
        }
      }
      .frame(maxWidth: .infinity, alignment: .leading)
      HStack {
        Spacer()
        Button("Close") { model.closeSummary() }
          .keyboardShortcut(.cancelAction)
        Button("Tune again") { model.tuneAgain() }
          .keyboardShortcut(.defaultAction)
      }
    }
    .padding()
    .frame(minWidth: 520)
  }

  private struct Row: Identifiable {
    let key: Key
    let result: KeyResult
    var id: Int { key.position }
  }

  private var rows: [Row] {
    zip(model.layout.keys, model.results).map { Row(key: $0, result: $1) }
  }

  private var tunedCount: Int { model.results.filter { $0.status == .tuned }.count }

  private func dots(_ key: Key) -> String {
    key.dotsAbove > 0
      ? " (\(Texts.dots(key.dotsAbove)) above)"
      : key.dotsBelow > 0 ? " (\(Texts.dots(key.dotsBelow)) below)" : ""
  }
}

/// The settings window (TS-3.4): reference pitch and audio input.
struct SettingsView: View {
  @ObservedObject var model: AppModel

  var body: some View {
    Form {
      Section("Reference pitch") {
        Stepper(value: pitchBinding, in: model.configuration.referencePitchRange, step: 1) {
          TextField(
            "A4 in hertz", value: pitchBinding, format: .number.precision(.fractionLength(0...1))
          )
          .frame(width: 80)
          Text("Hz (A4)")
        }
        Text("The targets of all keys follow it; 440 Hz is concert pitch.")
          .font(.caption)
          .foregroundStyle(.secondary)
      }
      Section("Audio input") {
        Picker("Microphone", selection: inputBinding) {
          Text("System default").tag(String?.none)
          ForEach(model.inputDevices) { device in
            Text(device.isBuiltIn ? "\(device.name) (built-in)" : device.name).tag(
              String?.some(device.uid))
          }
        }
        Button("Refresh list") { model.refreshDevices() }
      }
    }
    .formStyle(.grouped)
    .frame(width: 440)
    .padding()
  }

  private var pitchBinding: Binding<Double> {
    Binding(get: { model.referencePitch }, set: { model.setReferencePitch($0) })
  }

  private var inputBinding: Binding<String?> {
    Binding(get: { model.inputDeviceUID }, set: { model.setInputDevice($0) })
  }
}
