# Wiremit: Flutter practical

A Flutter app (Android and iOS) covering three parts of Wiremit: the **dashboard**,
**adding the Wiremit card to Apple Wallet / Google Wallet** (flow A) and **identity verification
with a document and a liveness check** (flow B). There is no backend: data, wallet provisioning and
face checks are mocked inside the app.

* [DECISIONS.md](DECISIONS.md): dated log of decisions and changes of mind
* [AI_USAGE.md](AI_USAGE.md): what AI was used for
---

## 1. Run it

Requirements: Flutter **3.29.3 stable** (Dart 3.7), Android SDK 23+ or Xcode 15+ / iOS 13+.

```bash
git clone <this repo>
cd wiremit_app
flutter pub get
flutter run            # pick an emulator, simulator or device
```

iOS on a Mac: `cd ios && pod install && cd ..` runs automatically with `flutter run`. The `ios/Podfile`
enables only the camera permission for `permission_handler`.

### Tests

```bash
flutter analyze && flutter test                    # app: unit + widget tests
cd packages/wm_ui && flutter analyze && flutter test   # components + golden tests
flutter test --update-goldens                      # (in packages/wm_ui) regenerate goldens
```

CI (`.github/workflows/ci.yml`) 
CI (.github/workflows/ci.yml) runs on every push, in three jobs: analyze-and-test (Linux): formatting check, flutter analyze, and the app tests test-components (Windows): the `wm_ui` tests, including the golden tests. The goldens were generated on Windows, so they're compared on Windows. build-ios (macOS): builds the iOS app without signing. All three jobs pass.

### Tested on

| Device | Result |
|---|---|
| `flutter test` `flutter test --plain-name "200% text" -r expanded` (Windows 11, Flutter 3.29.3) | 51 app tests + 5 component tests pass, incl. 200 % text at 360 dp in light and dark |
| Android 11 emulator (1080×2280, 440 dpi) | Flows A and B end to end in light and dark: wrong and valid code, Card added, live camera, liveness, submit. Card details block screenshots and re-mask after 30 s. Captures stored as `.enc` (no JPEG header) and deleted on submit |
| iOS simulator (e.g. iPhone 15) | Not tested on iOS: I develop on Windows. |

### Debug switches (Profile tab → Developer options)

| Switch | What it does |
|---|---|
| Dashboard fails to load | The mock repository throws. Pull to refresh on Home (or "Reload dashboard") to see the error state; with data already on screen you get an inline "Couldn't refresh" banner instead. |
| Liveness: a check fails | The 3rd check fails → **Liveness failed** screen. |
| Liveness: a check times out | The 2nd check never completes → times out after 8 s → **Liveness failed**. |
| Wallet: card not eligible | Provisioning fails after a correct code → "can't be added yet" screen. |
| Skip biometrics | For emulators with no screen lock, so "Show details" can be demoed. |
| Approve identity review / Reset identity and wallet | Move identity status to *verified*, or reset both flows. |

Wallet codes: **any 6 digits work except `000000`**. Three wrong codes lock the flow.
On a simulator with no camera, the shutter uses a generated **SAMPLE** image so flow B can be completed.

---

## 2. What's in the app

| Wireframe | Where |
|---|---|
| 1 Dashboard | `lib/features/dashboard/` |
| 2 Card details | `lib/features/card/card_details_screen.dart` |
| 3 Add to wallet: confirm | `lib/features/wallet/wallet_flow_screen.dart` (`_ConfirmStep`) |
| *Card added* (undrawn) | same file, `_AddedStep` (+ adding progress and two failure states) |
| 4 Verify identity: document | `lib/features/identity/document_screen.dart` |
| 5 Liveness check | `lib/features/identity/liveness_screen.dart` |
| *Liveness failed* (undrawn) | same file, `_FailedBody` |
| 6 Review and submit → Submitted | `review_screen.dart`, `submitted_screen.dart` |
| Component gallery | Profile → Component gallery (`lib/features/gallery/`) |

---

## 3. Architecture and patterns

```
lib/
  app/        services (dependency wiring), routes, MaterialApp
  core/       formatters, validators, presentation mapping, debug flags   ← pure, unit-tested
  domain/     models (Dashboard, CardInfo, Activity, …)                    ← no Flutter, no JSON
  data/       DTO, repositories and services (mocked), encrypted store, platform adapters
  features/   one folder per area: controller(s) + screens + widgets
packages/wm_ui/   design tokens, theme and every reusable component
```

Screens only draw state and forward taps; decisions live in controllers and services.

| Pattern | Where | Why |
|---|---|---|
| **State management: Provider + ChangeNotifier** | `*_controller.dart` | Allowed by the brief, smallest API, easy to explain and test. App-wide controllers are provided in `app.dart`; flow controllers are created per flow, so state resets when the flow closes. |
| **Repository** | `DashboardRepository` / `MockDashboardRepository` | Screens ask for "a dashboard", not for JSON. A real API client can replace the mock without touching UI. Flow results (wallet, identity) are stored there so pull to refresh doesn't undo them. |
| **DTO → domain mapping** | `DashboardDto` | The JSON uses `snake_case` like a real API; the DTO absorbs that and validates the shape (bad JSON → `FormatException` → error state). |
| **Strategy** | `FaceCheckDetector`, `WalletService`, `Authenticator` | The liveness sequence doesn't know whether checks are mocked or real ML; the wallet flow doesn't know about PassKit. Swappable and easy to fake in tests. |
| **Adapter** | `KeyValueStore`, `CameraAccess`, `PrivacyGuard` | Wrap plugins behind small interfaces so tests run without platform channels. |
| **Service locator via Provider** | `AppServices` | One place that wires every dependency; tests build it with fakes (`test/helpers/test_app.dart`). |

### Design tokens

All tokens live in `packages/wm_ui/lib/src/tokens.dart` (spacing, radius, sizes, motion, type scale,
colours). Every component reads from them; nothing hard-codes a size or colour. Poppins is bundled in
`assets/fonts` (no runtime fetching). Amounts use tabular figures.

---

## 4. Palette

Wiremit's brand is green, so the palette is built on a deep, trustworthy green rather than a bright
"success" green. That way the primary action never reads as a status, and success and primary can share
a hue without confusion.

| Token | Light | Dark |
|---|---|---|
| primary | `#1B7A3D` | `#4CC97A` |
| primary pressed | `#145C2E` | `#3DAF67` |
| on primary | `#FFFFFF` | `#0B1F12` |
| background | `#F7F8F7` | `#0F1412` |
| surface | `#FFFFFF` | `#1A211D` |
| surface muted | `#EEF1EF` | `#232B26` |
| text primary | `#121614` | `#EEF2EF` |
| text secondary | `#5A645E` | `#A9B4AD` |
| border | `#D5DAD7` | `#2E3832` |
| success | `#1B7A3D` | `#5BD68A` |
| warning | `#8A5A00` | `#F2B544` |
| error | `#B3261E` | `#FF8A80` |

**Contrast check (WCAG 2.1 relative luminance):** every text colour was computed against every
background it is used on (background, surface, surface muted):

| Theme | Lowest text pair | Button text on primary |
|---|---|---|
| Light | 4.73 : 1 (primary on surface muted) | 5.4 : 1 (8.1 : 1 pressed) |
| Dark | 6.36 : 1 (error on surface muted) | 8.2 : 1 (6.2 : 1 pressed) |

All pairs pass AA (4.5 : 1). Warning is a dark amber in light mode, because yellow text on white fails.
In dark mode, colours are lighter and slightly less saturated, so they don't vibrate on near-black.
The card artwork stays dark green in both themes (white on it: 15.4 : 1).

---

## 5. Wallet flow (Task 3)

* **Platform button:** "Add to Apple Wallet" on iOS, "Add to Google Wallet" on Android
  (`WmWalletButton`). It follows the shape and wording rules of
  [Apple's Add to Apple Wallet guidelines](https://developer.apple.com/wallet/add-to-apple-wallet-guidelines/)
  (black badge, rounded rectangle, exact wording, not recoloured, outline on dark backgrounds) and the
  [Google Wallet brand guidelines](https://developers.google.com/wallet/generic/resources/brand-guidelines)
  (black pill, exact wording). The glyph is a placeholder: the official badge artwork should be
  dropped in before release, as both vendors require.
* **Card shown safely:** masked number; "Show details" asks for biometrics or the device passcode
  (`local_auth`, `biometricOnly: false`), shows a countdown and hides again after 30 s. Details are
  hidden whenever the app leaves the foreground, a cover is drawn over the screen in the app switcher,
  and on Android `FLAG_SECURE` is set while details are visible (`MainActivity.kt`), so they can't be
  screenshotted or appear in Recents.
* **Never logged:** no `print`/`debugPrint` in the app; `CardInfo.toString()` only prints the last 4 and
  `CardSecrets.toString()` prints "redacted" (covered by a test).
* **Full flow:** card summary, terms (checkbox and readable terms sheet), 6-digit code with resend
  timer, adding progress, **Card added**, failure after 3 wrong codes, and "not eligible".
* **Result shown:** the dashboard tile and card screen show "In Google/Apple Wallet", and the add button
  is no longer offered.

## 6. Identity flow (Task 4)

* **Document:** Passport / National ID / Licence (frame shape changes per type), camera capture inside
  a framing guide, tips, retake, or upload JPG/PNG/PDF up to 5 MB (validated, with clear messages).
* **Permissions just in time:** the camera is only requested after an explanation panel. "Denied"
  offers to ask again or upload instead; "permanently denied" offers **Open Settings** and re-checks
  when the app resumes.
* **Liveness mock:** a face oval over the front camera, 5 checks in random order, a ring that fills as
  each pose is held, chips that tick off, an 8 s timeout per check, **Liveness failed** with advice
  specific to the check that failed, and retry.
* **Accessible:** each prompt is announced to screen readers ("Step 2 of 5. Blink slowly"), with a
  light haptic per step and a stronger one on success. With reduce motion on, the ring only moves when
  a step completes and nothing scales or slides.
* **Simulator support:** if there is no camera, a placeholder explains it and the shutter / liveness
  use a generated SAMPLE image.

### Privacy note

* Captures are encrypted with **AES-256-GCM** (`cryptography` package) **before** they are written:
  `EncryptedImageStore` writes `nonce ‖ ciphertext ‖ MAC` to the app-private support directory.
  A fresh random nonce is used per file; the GCM tag detects tampering (tested).
* The 256-bit key is generated once and kept in **flutter_secure_storage** (iOS Keychain / Android
  Keystore-backed storage), never on disk next to the files.
* The camera plugin writes a plain temporary JPEG; we read it and **delete it immediately**, then keep
  only the encrypted copy. Thumbnails are shown from memory, never from a plain file.
* Captures are deleted **on submit**, **when the flow is abandoned** (the flow controller deletes on
  dispose, and leaving asks for confirmation first) and **on app start** (in case the app was killed
  mid-flow).

---

## 7. Dashboard, data and performance (Task 5)

* JSON (`assets/data/dashboard.json`) → `DashboardDto` → `Dashboard`, through `MockDashboardRepository`
  with a 1.2 s simulated delay. Skeletons on first load, full error state with retry, pull to refresh
  (a failed refresh keeps the data and shows an inline banner).
* Hide balance is remembered between launches (secure storage). The theme override is remembered too.
* Identity status (not started / in review / verified) and wallet status show on the dashboard and are
  updated by flows A and B.
* 1,000 activity items generated from a fixed seed (`seed_activities.dart`); the first row matches the
  wireframe. The list uses `ListView.builder` (only visible rows are built; a test checks this), and rows
  have no shadows, images or `Opacity`.

### Startup and DevTools note

**Startup** (`flutter run --profile --trace-startup` on [phone model], single run each):
first frame rasterized went from **1,238 ms** to **980 ms** after the change below.

**What I observed in DevTools and changed:** Rebuild Stats (debug mode, since the tracker only works
there) showed that `IndexedStack` built all four tabs at startup. The Cards screen was built and
rebuilt 5 times before anyone opened it. I changed `HomeShell` so a tab is only built the first time
it is opened; it then stays alive to keep its scroll position. After the change, only the dashboard is
built at startup, and the time after framework init dropped from 665 ms to 449 ms.

Before: ![Rebuild stats before](docs/devtools-before.png)
After: ![Rebuild stats after](docs/devtools-after.png)
(ActivityScreen appears once in "after" because I opened that tab during the recording.)

**Also observed:** the 1,000-item activity list scrolls at 60 fps in profile mode with no janky frames,
and the skeleton pulse is the most rebuilt widget while loading (one animation controller per block).
Sharing one controller is a next step.

Then open DevTools → Performance, scroll the Activity tab quickly and record frame times. Add a
screenshot to `docs/` and describe one thing you observed and changed. Candidates to look at: the
skeleton pulse (now one `AnimationController` per block), raster time on the activity list, and the
`Future.wait` that restores settings and cleans up captures before the first frame.

---

## 8. Packages

| Package | What it does | Why this one | Cost to remove |
|---|---|---|---|
| `provider` | State management | Allowed by the brief; smallest API of the three | High: every controller is consumed through it (would move to InheritedNotifier by hand) |
| `flutter_secure_storage` | Keychain / Keystore key-value store | Holds the AES key; also used for theme and hide-balance so no second storage package is needed | Medium: swap the `SecureKeyValueStore` adapter |
| `local_auth` | Biometrics / device passcode | Required for "Show details" | Low: one adapter (`LocalAuthenticator`) |
| `camera` | Preview and capture | Required for document and selfie | Medium: `CameraGate` and two capture calls |
| `file_picker` | Pick JPG, PNG or **PDF** | `image_picker` cannot pick PDFs | Low: one call in the document screen |
| `permission_handler` (pinned `^12.0.1`) | Permission status incl. *permanently denied*, open Settings | The camera plugin alone can't tell "denied" from "permanently denied". 13.x needs a newer Android toolchain than Flutter 3.29 (see DECISIONS.md) | Low: one adapter (`PluginCameraAccess`) |
| `cryptography` | AES-GCM in Dart | Audited, pure Dart, no native setup | Low: `EncryptedImageStore` only |
| `path_provider` | App-private directory | Where encrypted files are written | Very low: one call |

No UI kits, no `intl` (a few formatter functions do the job), no `google_fonts`.

---

## 9. UX rationale (Task 7)

**Principles applied, and where**

* **Fitts's law:** primary actions are full-width 52 pt pills pinned to the bottom, in thumb reach;
  the whole checkbox row and the whole switch row are tap targets, not just the control.
* **Hick's law / progressive disclosure:** the dashboard shows only three activity items; card numbers
  are hidden until asked for; flow B shows one task per screen with a 3-step indicator.
* **Jakob's law:** the wallet buttons use Apple's and Google's own button style so customers
  recognise them; bottom navigation follows platform convention.
* **Nielsen: error prevention and recovery:** "Verify and add card" stays disabled until code and
  terms are complete; a wrong code says how many tries are left; a failed refresh keeps the last good
  data visible instead of replacing the screen with an error.
* **Gestalt (proximity / common region):** card summary, code and terms are grouped in the order the
  customer reads them; status chips always pair colour with a word.

**Designing for trust**

* Say what happens before it happens: the camera explanation comes *before* the system prompt, and
  "Stop verifying?" tells you photos will be deleted.
* Reassure at failure points: "Your money is safe", "Nothing was added and no money has moved",
  "Your document photo is saved; you only need to redo this step".
* Show security in plain words where it matters: "Shops never see your card number", "Your photos
  are encrypted on this phone and deleted once submitted".
* Liveness failure is calm (warning tone, not red), never blames the user, and gives advice specific
  to the check that failed.

**One deliberate deviation from the wireframes:** 
The wireframe puts the "card terms for digital wallets" link inside the checkbox sentence. I moved it to a separate "Read the terms" button, because I noticed a user could easily tap the checkbox by mistake and think they had already read the terms. With its own button, the terms are easy to see and open before agreeing. This follows Nielsen's heuristic of error prevention: it's harder to agree to something by accident.

**Form vs function:** 
The wallet button is black, which doesn't match the Wiremit colours. I kept it black because Google's and Apple's own rules say it must look like this, and people already know this button from other apps. I decided that people recognising the button quickly matters more than it matching the palette. This follows Jakob's law: users expect it to look the way it does everywhere else.

**Apps I aspire to match:**
EcoCash Super App: I like that it lets me hide my balance with an eye icon, which matters when people around can see my phone. My app's dashboard has the same hide-balance eye, and the choice is remembered.

InnBucks: I like that the main sections are always in the bottom navigation bar, so I can move around the app with one tap from anywhere. My app uses the same idea with four bottom tabs (Home,Cards, Activity, Profile). Keeping it to four follows Hick's law: fewer choices make it faster to find what you need.

---

## 10. Assumptions

* "Any 6-digit code except 000000" applies per attempt; three wrong attempts end the flow.
* "Not eligible" is a separate debug switch, since the brief gives no rule for it.
* The liveness timeout is per check (8 s), not for the whole sequence.
* The card's full number shown after biometrics is a fictional test number ending 4417.
* Freeze, contactless and online payment switches are local UI state (not part of the flows).
* Identity stays "in review" until approved from Developer options (there is no backend).

## 11. Not finished / next steps

* Official Apple / Google wallet badge artwork (placeholder glyph used).
* On-device face detection (e.g. ML Kit) behind the existing `FaceCheckDetector` interface.
* Widget tests for flow B screens (the logic is unit-tested; the camera path needs a fake controller).
* iOS has no `FLAG_SECURE`; the app-switcher cover is drawn by Flutter on `inactive`.
* Icons use Material *outlined* at 24 px; their stroke is 2 px, not the 1.5 px in the brief. A custom
  icon font would match exactly.
* Page transitions are a custom 200 ms fade/slide, which drops the iOS edge-swipe back gesture.
