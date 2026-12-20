# Korean Language Learning App

A personal, cross-platform Korean language learning app built with **Flutter**. Designed with a **web-first** approach for instant daily use, with a zero-cost **GitHub Actions** pipeline ready to compile a native **macOS desktop app** whenever native features are needed.

---

## Goals & Features

- **Web-First Accessibility:** Launch and practice right in the browser with zero installation overhead.
- **Native macOS Ready:** Compile the exact same Dart codebase into a standalone macOS `.app` bundle via cloud CI.
- **Korean Pronunciation:** Built-in Korean (`ko-KR`) text-to-speech with adjustable playback speed via `flutter_tts`.
- **Consistent Hangul Rendering:** Uses `Noto Sans KR` to ensure clean, uniform typography across Windows, Web, and macOS.

### Planned Native Enhancements (macOS)
- Offline audio caching and fast local storage
- On-device speech recognition / pronunciation feedback
- Menu bar quick-review widget or global vocabulary lookup hotkey

---

## Tech Stack

- **Framework:** Flutter (Dart)
- **Typography:** `google_fonts` (`Noto Sans KR`)
- **Audio / TTS:** `flutter_tts`
- **Storage:** `shared_preferences` (abstracted behind a service interface for Web/macOS compatibility)
- **CI/CD:** GitHub Actions (`macos-latest` runner)

---

## Development Workflow

Since development happens on **Windows** and testing/usage happens on **macOS**:

1. **Develop Locally (Windows / Web):**
   ```bash
   flutter pub get
   flutter run -d chrome
   # or for desktop testing:
   flutter run -d windows
   ```
2. **Build for macOS (Cloud CI):**
   Push changes to the `main` branch (or trigger the workflow manually in GitHub Actions). The workflow compiles an unsigned macOS release bundle and uploads it as a downloadable artifact (`MyApp-macOS.zip`).
3. **Run on macOS:**
   Download and unzip the artifact on the Mac. Because the CI build is unsigned, bypass Gatekeeper on first launch by **Right-clicking the `.app` → Open**, or run:
   ```bash
   xattr -cr /path/to/YourApp.app
   ```

---

## Enabling macOS Support

If the project was initialized without desktop targets, run:
```bash
flutter create --platforms=macos .
```
Then add the GitHub Actions workflow under `.github/workflows/macos.yml` to automate macOS builds.