import Foundation
import TunerAudio
import TunerCore

/// Connects the sound, the tuning session and the views (TS-3.1).
@MainActor
final class AppModel: ObservableObject {
  @Published private(set) var currentPosition = 1
  @Published private(set) var deviation: Double?
  @Published private(set) var inTune = false
  @Published private(set) var hint = AdjustmentHint.none
  @Published private(set) var results: [KeyResult]
  @Published private(set) var isFinished = false
  @Published private(set) var summaryVisible = false
  @Published private(set) var waveform: [Float] = []
  @Published private(set) var isTonePlaying = false
  @Published private(set) var showSplash = true
  @Published private(set) var microphoneDenied = false
  @Published private(set) var referencePitch: Double
  @Published private(set) var inputDevices: [AudioInputDevice] = []
  @Published private(set) var inputDeviceUID: String?

  let layout: KalimbaLayout
  let configuration: TunerConfiguration
  private let session: TuningSession
  private let settings: AppSettings
  private let tonePlayer: TonePlaying
  private let makeSource: (String?) -> SampleSource
  private let listDevices: () -> [AudioInputDevice]
  private let requestPermission: () async -> Bool
  private let analysisQueue: DispatchQueue?
  private let analyzer: Analyzer
  private var source: SampleSource?
  private var lastTime = 0.0
  private var mutedUntil = -Double.infinity

  /// The model; a nil analysis queue analyses synchronously on the caller (tests).
  init(
    layout: KalimbaLayout, configuration: TunerConfiguration, settings: AppSettings,
    tonePlayer: TonePlaying, makeSource: @escaping (String?) -> SampleSource,
    listDevices: @escaping () -> [AudioInputDevice],
    requestPermission: @escaping () async -> Bool,
    analysisQueue: DispatchQueue? = DispatchQueue(label: "kalimba-tuner.analysis")
  ) {
    self.layout = layout
    self.configuration = configuration
    self.settings = settings
    self.tonePlayer = tonePlayer
    self.makeSource = makeSource
    self.listDevices = listDevices
    self.requestPermission = requestPermission
    self.analysisQueue = analysisQueue
    session = TuningSession(
      layout: layout, configuration: configuration, referencePitch: settings.referencePitch)
    analyzer = Analyzer(configuration: configuration)
    results = session.results
    referencePitch = settings.referencePitch
  }

  /// The key the owner tunes now.
  var currentKey: Key { session.currentKey }

  /// Shows the splash screen for its time, asks for the microphone and starts listening.
  func start() async {
    Task { [weak self, splash = configuration.splashSeconds] in
      try? await Task.sleep(for: .seconds(splash))
      self?.showSplash = false
    }
    refreshDevices()
    guard await requestPermission() else {
      microphoneDenied = true
      return
    }
    startSource()
  }

  /// Hands samples to the analysis; called by the source's handler.
  func ingest(_ samples: [Float]) {
    publish(analyzer.append(samples), waveform: analyzer.waveform)
  }

  func selectKey(_ position: Int) {
    apply(session.select(position))
  }

  func previous() {
    apply(session.previous())
  }

  func skip() {
    apply(session.skip())
  }

  func tuneAgain() {
    apply(session.restart())
  }

  /// Hides the summary; the results stay until "Tune again".
  func closeSummary() {
    summaryVisible = false
  }

  func showSummary() {
    summaryVisible = isFinished
  }

  /// Plays the reference tone of the current key; no reading counts until shortly after it.
  func playTone() {
    isTonePlaying = true
    deviation = nil
    hint = .none
    tonePlayer.play(frequency: session.targetFrequency) { [weak self] in
      guard let self else { return }
      isTonePlaying = false
      mutedUntil = lastTime + configuration.toneMuteSeconds
    }
  }

  func setReferencePitch(_ hertz: Double) {
    settings.referencePitch = hertz
    referencePitch = settings.referencePitch
    session.referencePitch = referencePitch
    updateTarget()
  }

  func setInputDevice(_ uid: String?) {
    settings.inputDeviceUID = uid
    inputDeviceUID = uid
    if source != nil {
      startSource()
    }
  }

  func refreshDevices() {
    inputDevices = listDevices()
    inputDeviceUID =
      AudioInputDevices.preferred(savedUID: settings.inputDeviceUID, among: inputDevices)?.uid
  }

  private func startSource() {
    source?.stop()
    let source = makeSource(inputDeviceUID)
    self.source = source
    let analyzer = analyzer
    let handler: @Sendable ([Float]) -> Void
    if let analysisQueue {
      handler = { [weak self] samples in
        analysisQueue.async {
          let analyses = analyzer.append(samples)
          let wave = analyzer.waveform
          Task { @MainActor in self?.publish(analyses, waveform: wave) }
        }
      }
    } else {
      handler = { [weak self] samples in
        MainActor.assumeIsolated { self?.ingest(samples) }
      }
    }
    do {
      try source.start(handler)
    } catch {
      return
    }
    let sampleRate = source.sampleRate
    let target = session.targetFrequency
    onAnalysis {
      analyzer.sampleRate = sampleRate
      analyzer.target = target
    }
  }

  private func publish(_ analyses: [Analyzer.Analysis], waveform: [Float]) {
    self.waveform = waveform
    for analysis in analyses {
      lastTime = analysis.time
      guard !isTonePlaying, analysis.time >= mutedUntil else { continue }
      apply(session.handle(frequency: analysis.frequency, at: analysis.time))
    }
  }

  private func apply(_ events: [SessionEvent]) {
    if events.contains(where: { if case .currentKeyChanged = $0 { true } else { false } }) {
      updateTarget()
    }
    currentPosition = session.currentPosition
    deviation = session.lastDeviation
    inTune = session.inTune
    hint = session.hint
    results = session.results
    if session.isFinished != isFinished {
      summaryVisible = session.isFinished
    }
    isFinished = session.isFinished
  }

  private func updateTarget() {
    let target = session.targetFrequency
    let analyzer = analyzer
    onAnalysis { analyzer.target = target }
  }

  /// Runs on the analysis queue, or at once without one.
  private func onAnalysis(_ work: @escaping @Sendable () -> Void) {
    if let analysisQueue {
      analysisQueue.async(execute: work)
    } else {
      work()
    }
  }
}

extension Analyzer: @unchecked Sendable {}
