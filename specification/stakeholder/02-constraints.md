# §2 Constraints

1. The app runs on macOS 14 or later on Macs with Apple Silicon.
2. It is built with Swift and the Swift Package Manager (the toolbox's `swift-spm` profile); no
   language that the project toolbox does not cover.
3. Its macOS builds run on GitHub-hosted macOS runners (the account's paid plan).
4. The app works offline: no network access; audio is analysed while it is recorded and never
   saved; only the settings are kept.
5. Its texts are in English.
6. The release pipeline builds the app and publishes it with the release, next to the
   documentation (§1.17). I can still build it on my Mac for myself. For now the published app
   has no Developer ID signature: macOS asks once to allow it (System Settings > Privacy &
   Security > Open Anyway).
