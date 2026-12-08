# kalimba-tuner

kalimba-tuner is a macOS app that guides the tuning of a 21-key kalimba, key by key, on a picture of the instrument.

## Download

Every [release](https://github.com/the-finest-info/kalimba-tuner/releases) carries the app as
`KalimbaTuner-<version>.zip` (Apple Silicon, macOS 14 or later). Unpack it and move
`KalimbaTuner.app` to Applications. The app has no Developer ID signature: on the first start
macOS refuses it; allow it once under System Settings > Privacy & Security > Open Anyway.

## Build and Start

On a Mac with Apple Silicon, macOS 14 or later and Xcode (Swift 6):

```sh
make dist
open dist/KalimbaTuner.app
```

On the first start, macOS asks for the microphone. The app shows the splash screen, then the
picture of the kalimba with the first tine (left) marked. Pluck the marked tine: the panel shows
the deviation in cents and which way to slide the tine; after about a second within ±5 cents the
next tine is marked. Click any tine to tune it, click the marked tine (or press Space) for the
reference tone; ← and → go back and skip. The reference pitch and the microphone are set in
Kalimba Tuner > Settings.

## Development

Development follows [AGENTS.md](AGENTS.md) and the vendored
[agent-skills](https://github.com/the-finest-info/agent-skills) library in `.agents/skills/`
(`make check` is the quality gate, `make blackbox` the blackbox tests). The specification starts
at [SPEC.md](SPEC.md) and the masters `specification-web.adoc`, `architecture-web.adoc`,
`tech-specification-web.adoc` and `backlog-web.adoc`; releases publish them rendered.
