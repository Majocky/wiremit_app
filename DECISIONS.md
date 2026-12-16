# Decisions

Short, dated log of decisions, dead ends and changes of mind.

## 2026-12-14

* **Android and iOS only** (`flutter create --platforms android,ios`): the brief rejects web or desktop builds on their own.
* **Components in `packages/wm_ui`**, a separate Dart package, as Task 2 asks.
* **Provider for state management:** the smallest of the allowed options (Bloc, Riverpod, Provider).
* **Flow controllers live with their flow,** so closing a flow resets it and deletes identity photos.
* **No `intl`:** money and date formatting are a few small, testable functions.
* **Settings in secure storage,** instead of adding `shared_preferences`.
* **`permission_handler` pinned to `^12.0.1`:** 13.x doesn't build with Flutter 3.29's Gradle setup.
* **Dead end:** the first `flutter run` failed because `flutter_secure_storage` needs minSdk 23. Set minSdk 23 and compileSdk 36.
* **`FLAG_SECURE` only while card details are shown,** not for the whole app.
* **Added a `build-ios` CI job,** because I develop on Windows and can't build iOS locally.

## 2026-12-15

*  **CI running again** after the billing issue was fixed. The golden tests failed on Linux (anti-aliasing differs from Windows, where the goldens were made, by more than the 0.5% tolerance), so the `wm_ui` tests now run in a separate `windows-latest` job.

## 2026-12-16

* **DevTools:** IndexedStack built all 4 tabs at startup. Tabs are now built on first visit; first frame went from 1,238 ms to 980 ms (single profile run).
* **Set `ndkVersion = "27.0.12077973"`** to fix the NDK version warning from the plugins.