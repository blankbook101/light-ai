# Light.ai — offline, on-device LLM/VLM chat

Privacy-first local AI chat. No accounts, no servers, no analytics. Loads
GGUF models (LLM and VLM) directly off the device's own storage and runs
inference entirely on-device via [llama.cpp](https://github.com/ggml-org/llama.cpp)
through the [`llamafu`](https://pub.dev/packages/llamafu) Dart FFI bindings.

UI is a direct Flutter port of the original HTML/CSS/JS mockup — same color
tokens, fonts, layout, and ambient-orb background (see `lib/theme/design_tokens.dart`).

## Why Flutter + llamafu

One codebase, native performance on both Android and iOS, and no platform
channel overhead — `llamafu` calls into llama.cpp's C API through Dart FFI
directly. **Heads up: `llamafu` is brand new on pub.dev (0.1.0, essentially
untested by the community).** If `flutter pub get` or a build fails on it
with no clear fix, the mature fallback is
[`llama_cpp_dart`](https://pub.dev/packages/llama_cpp_dart) — different API
shape (`LlamaParent`/`LlamaLoad` instead of `Llamafu.init`), so swapping
means rewriting `model_manager.dart`'s calls, not just the dependency line.

## Setup

1. Install the [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable channel, 3.27+).
2. `flutter create .` in this folder once, to generate the platform `android/` and `ios/` directories (not checked into this repo on purpose — they're regenerated and then patched per the steps below).
3. Fonts are already bundled in `assets/fonts/` (real OFL-licensed variable fonts, pulled from Google's [fonts repo](https://github.com/google/fonts) — see `*-OFL.txt` for license text). Nothing to download here.
4. `flutter pub get`
5. Apply the platform patches below.
6. `flutter run`

## Required platform patches

**`android/app/build.gradle`** — llama.cpp's native libs need a higher minSdk
than Flutter's default, and you should restrict ABIs to keep the APK small:

```gradle
android {
    defaultConfig {
        minSdkVersion 24
        ndk { abiFilters "arm64-v8a", "armeabi-v7a" }
    }
}
```

**`ios/Runner/Info.plist`** — image picker for VLM input needs a usage string,
and llama.cpp benefits from extended virtual addressing on iOS:

```xml
<key>NSPhotoLibraryUsageDescription</key>
<string>Attach an image to ask the on-device model about it.</string>
```
Then in Xcode: Runner target → Signing & Capabilities → add **Extended Virtual Addressing**.

## Crash-risk guardrails already built in (`lib/services/model_manager.dart`)

- Rejects files that don't start with the GGUF magic bytes before handing them to native code.
- Refuses models above a conservative RAM budget instead of letting the OS OOM-kill the app mid-load.
- Clamps thread count to the device's core count.
- Always releases the previous llama.cpp context before loading a new one.

None of this can catch a genuine native-side segfault — Dart's `try/catch`
stops at the FFI boundary — so the real safety net is steering users toward
small, well-tested quantizations (Q4_K_M, 1B–4B parameters) as the default
recommendation in-app, not promising zero crashes on every device.

## Distribution: "install directly from the repo"

- **Android**: works as described. Push a tag (`git tag v0.1.0 && git push --tags`) and the included `.github/workflows/build.yml` builds split-per-ABI release APKs and attaches them to a GitHub Release. Users tap the `.apk` link on a phone with "install unknown apps" enabled.
- **iOS**: cannot work the same way — Apple requires every install to be cryptographically signed (App Store, TestFlight, or an ad-hoc profile tied to specific device UDIDs). There's no tap-to-install-from-a-link path on iOS the way there is on Android. The CI workflow builds an unsigned `.ipa` as a starting point; you'd still need an Apple Developer account and either TestFlight or ad-hoc signing to get it onto an iPhone.

## What's stubbed vs. real

- Chat, model import, model switching, theming, and persistence (`sqflite`) are fully wired.
- The actual GGUF inference calls in `model_manager.dart` follow `llamafu`'s
  documented usage as of mid-2026 — **verify against the installed version's
  API** before relying on it, since this whole package category gets
  renamed/restructured between minor versions.
- Token-count meter from the original mockup was left out rather than faked —
  a real one needs the model's tokenizer loaded, which only exists after a
  model is loaded, so it'd need to move into `ModelManager`.
- **Fonts are variable fonts (single file, weight is an axis, not separate
  files).** Flutter renders these correctly out of the box, but `fontWeight`
  alone picks the nearest registered instance rather than precisely
  interpolating the axis. If a specific weight (e.g. the SemiBold brand
  name) looks slightly off once running, the fix is adding
  `fontVariations: [FontVariation('wght', 600)]` to that specific
  `TextStyle` — not re-bundling fonts.
