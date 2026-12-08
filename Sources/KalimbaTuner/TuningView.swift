import SwiftUI
import TunerCore

/// The main view: the kalimba picture and the panel (TS-3.2).
struct TuningView: View {
  @ObservedObject var model: AppModel
  let picture: NSImage
  let geometry: TineGeometry

  var body: some View {
    HStack(spacing: 0) {
      KalimbaPictureView(model: model, picture: picture, geometry: geometry)
        .padding()
      Divider()
      TuningPanel(model: model)
        .frame(width: 320)
        .padding()
    }
  }
}

/// The picture with an area per tine: marks, clicks and the hint arrow.
struct KalimbaPictureView: View {
  @ObservedObject var model: AppModel
  let picture: NSImage
  let geometry: TineGeometry

  var body: some View {
    GeometryReader { proxy in
      let scale = min(
        proxy.size.width / geometry.imageWidth, proxy.size.height / geometry.imageHeight)
      ZStack(alignment: .topLeading) {
        Image(nsImage: picture)
          .resizable()
          .frame(width: geometry.imageWidth * scale, height: geometry.imageHeight * scale)
        ForEach(geometry.tines) { tine in
          TineMark(
            tine: tine, scale: scale, status: model.results[tine.position - 1].status,
            isCurrent: tine.position == model.currentPosition && !model.isFinished,
            hint: tine.position == model.currentPosition ? model.hint : .none
          )
          .onTapGesture {
            if tine.position == model.currentPosition {
              model.playTone()
            } else {
              model.selectKey(tine.position)
            }
          }
        }
      }
      .frame(width: geometry.imageWidth * scale, height: geometry.imageHeight * scale)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
  }
}

/// The overlay of one tine.
struct TineMark: View {
  let tine: TineGeometry.Tine
  let scale: Double
  let status: KeyStatus
  let isCurrent: Bool
  let hint: AdjustmentHint

  var body: some View {
    let width = tine.width * scale
    let height = (tine.tip - tine.top) * scale
    ZStack(alignment: .bottom) {
      RoundedRectangle(cornerRadius: 4)
        .stroke(isCurrent ? Color.orange : Color.clear, lineWidth: 3)
        .background(isCurrent ? Color.orange.opacity(0.15) : Color.clear)
      if status != .pending {
        Circle()
          .fill(status == .tuned ? Color.green : Color.gray)
          .frame(width: width * 0.5, height: width * 0.5)
          .padding(.bottom, 4)
      }
      if hint != .none {
        Image(systemName: hint == .lengthen ? "arrow.down.circle.fill" : "arrow.up.circle.fill")
          .font(.system(size: max(width * 1.6, 28), weight: .bold))
          .foregroundStyle(.white, .orange)
          .shadow(radius: 3)
          .frame(maxHeight: .infinity, alignment: .center)
      }
    }
    .frame(width: width, height: height)
    .contentShape(Rectangle())
    .offset(x: tine.left * scale, y: tine.top * scale)
  }
}

/// The panel: label, deviation, hint, waveform and buttons.
struct TuningPanel: View {
  @ObservedObject var model: AppModel

  var body: some View {
    VStack(alignment: .leading, spacing: 20) {
      KeyLabelView(key: model.currentKey)
      DeviationMeterView(
        deviation: model.deviation, inTune: model.inTune,
        tolerance: model.configuration.toleranceCents)
      Text(status)
        .font(model.hint == .none ? .callout : .title3.weight(.semibold))
        .foregroundStyle(model.hint == .none ? Color.secondary : Color.orange)
        .fixedSize(horizontal: false, vertical: true)
      WaveformView(samples: model.waveform)
        .frame(height: 90)
      if model.isFinished {
        HStack {
          Button("Show summary", action: model.showSummary)
          Button("Tune again", action: model.tuneAgain)
        }
      }
      HStack {
        Button("Previous", action: model.previous)
          .keyboardShortcut(.leftArrow, modifiers: [])
        Button("Play tone", action: model.playTone)
          .keyboardShortcut(.space, modifiers: [])
          .disabled(model.isTonePlaying)
        Button("Skip", action: model.skip)
          .keyboardShortcut(.rightArrow, modifiers: [])
      }
      Spacer()
    }
  }

  private var status: String {
    if model.microphoneDenied {
      return "The microphone is not allowed. Allow it in System Settings > Privacy & Security > "
        + "Microphone and start the app again."
    }
    if model.isFinished { return "All keys are done." }
    if model.isTonePlaying { return "Playing the reference tone…" }
    if let hint = Texts.hint(model.hint) { return hint }
    if model.deviation == nil { return "Pluck the marked tine." }
    return model.inTune ? "In tune: keep it ringing." : ""
  }
}

/// The label of a key as engraved: letter, number with octave dots, note name (FR-3.2).
struct KeyLabelView: View {
  let key: Key

  var body: some View {
    HStack(alignment: .center, spacing: 16) {
      Text(key.letter)
        .font(.system(size: 56, weight: .semibold))
      VStack(spacing: 0) {
        Text(Texts.dots(key.dotsAbove)).font(.title3)
        Text("\(key.number)").font(.system(size: 40, weight: .medium))
        Text(Texts.dots(key.dotsBelow)).font(.title3)
      }
      Text(key.note.name)
        .font(.title)
        .foregroundStyle(.secondary)
    }
  }
}

/// A bar from -50 to +50 cents with the tolerance band and the deviation.
struct DeviationMeterView: View {
  let deviation: Double?
  let inTune: Bool
  let tolerance: Double
  private let range = 50.0

  var body: some View {
    VStack(alignment: .leading, spacing: 6) {
      GeometryReader { proxy in
        let width = proxy.size.width
        ZStack(alignment: .leading) {
          Capsule().fill(Color.secondary.opacity(0.2))
          Rectangle()
            .fill(Color.green.opacity(0.35))
            .frame(width: width * tolerance / range)
            .offset(x: width / 2 - width * tolerance / (2 * range))
          if let deviation {
            let clamped = min(max(deviation, -range), range)
            Rectangle()
              .fill(inTune ? Color.green : Color.red)
              .frame(width: 4)
              .offset(x: width / 2 + width * clamped / (2 * range) - 2)
          }
        }
      }
      .frame(height: 18)
      if let deviation {
        Text("\(Texts.cents(deviation)) – \(Texts.verdict(deviation, inTune: inTune))")
          .font(.title3.monospacedDigit())
          .foregroundStyle(inTune ? Color.green : Color.primary)
      } else {
        Text("–").font(.title3)
      }
    }
  }
}

/// The waveform of the last samples (FR-3.4).
struct WaveformView: View {
  let samples: [Float]

  var body: some View {
    Canvas { context, size in
      guard samples.count > 1 else { return }
      var path = Path()
      let step = size.width / Double(samples.count - 1)
      let middle = size.height / 2
      for (index, sample) in samples.enumerated() {
        let point = CGPoint(
          x: Double(index) * step, y: middle - Double(max(-1, min(1, sample))) * middle)
        if index == 0 { path.move(to: point) } else { path.addLine(to: point) }
      }
      context.stroke(path, with: .color(.accentColor), lineWidth: 1)
    }
    .background(Color.secondary.opacity(0.08))
    .clipShape(RoundedRectangle(cornerRadius: 6))
  }
}
