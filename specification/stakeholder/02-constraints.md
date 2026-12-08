# §2 Constraints

1. The app runs on macOS 14 or later on Macs with Apple Silicon.
2. It is built with Swift and the Swift Package Manager (the toolbox's `swift-spm` profile); no
   language that the project toolbox does not cover.
3. Its macOS builds run on my own Mac as a self-hosted GitHub runner: hosted macOS runners are
   not available for this private repository. Pull request checks and releases wait until that
   runner is online.
4. The app works offline: no network access; audio is analysed while it is recorded and never
   saved; only the settings are kept.
5. Its texts are in English.
6. I build the app on my Mac for my own use; releases publish only the documentation, not the
   app.
