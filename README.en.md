<div align="center">

<img src="assets/icon_512.png" width="88" alt="Sona Logo" />

# Sona · سُنا

### Open-Source Android Music Player with Optical `Liquid Glass` &amp; `Soft Opal` Architecture

<p>
  <a href="README.md">فارسی</a> · <strong>English</strong> · <a href="CHANGELOG.md">Changelog</a>
</p>

<p>
  <a href="https://github.com/poryarastegar813-boop/sona-music/releases/latest">
    <img src="https://img.shields.io/badge/Download_APK-v3.1.1-FFFFFF?style=for-the-badge&logo=android&logoColor=000000" alt="Download Sona APK" />
  </a>
  <a href="https://github.com/poryarastegar813-boop/sona-music/actions/workflows/ci.yml">
    <img src="https://img.shields.io/github/actions/workflow/status/poryarastegar813-boop/sona-music/ci.yml?branch=main&style=for-the-badge&label=CI" alt="CI Status" />
  </a>
  <a href="LICENSE">
    <img src="https://img.shields.io/badge/License-MIT-B69CFF?style=for-the-badge" alt="MIT License" />
  </a>
</p>

<p>
  <img src="https://img.shields.io/badge/Platform-Android_(Flutter_·_Kotlin)-2CE3B5?style=flat-square" alt="Android Platform" />
  <img src="https://img.shields.io/badge/Optics-GLSL_Fragment_Shader-69D2FF?style=flat-square" alt="GLSL Shader" />
  <img src="https://img.shields.io/badge/Color-HSV_Adaptive_Palette-FF9F0A?style=flat-square" alt="HSV Palette" />
  <img src="https://img.shields.io/badge/i18n-FA_(RTL)_·_EN_(LTR)-F5A9B8?style=flat-square" alt="Bilingual RTL LTR" />
</p>

<br />

<img src="docs/screenshots/hero_banner.png" alt="Sona Overview Banner" width="100%" />

</div>

<br />

> **Sona** is an offline-first, open-source music player for Android combining a **Flutter** optical rendering layer with a **Kotlin** native media engine. Every subsystem is engineered for layered glass optics, predictable physics, low thermal footprint, and native bilingual ergonomics.

---

## Contents

1. [Optical Glass Engine &amp; GLSL Shader](#1-optical-glass-engine--glsl-shader)
2. [Atmospheric Themes &amp; HSV Palette Extraction](#2-atmospheric-themes--hsv-palette-extraction)
3. [Native Audio Pipeline, Notifications &amp; Widget](#3-native-audio-pipeline-notifications--widget)
4. [Smart Library Indexing &amp; Deduplication](#4-smart-library-indexing--deduplication)
5. [Orbital Discovery Geometry &amp; Interaction Physics](#5-orbital-discovery-geometry--interaction-physics)
6. [Synced Lyrics Engine (LRCLIB)](#6-synced-lyrics-engine-lrclib)
7. [Bilingual RTL / LTR Architecture](#7-bilingual-rtl--ltr-architecture)
8. [Render Budget &amp; Lifecycle Engineering](#8-render-budget--lifecycle-engineering)
9. [Architecture, Installation &amp; Permissions](#9-architecture-installation--permissions)

---

## 1. Optical Glass Engine &amp; GLSL Shader

The visual surface layer in [glass_widgets.dart](lib/theme/glass_widgets.dart) pairs a **single-pass GLSL fragment shader** for atmospheric lighting with a lightweight **`OpticalGlassRimPainter`** for cards, capsules, and controls.

<p align="center">
  <img src="docs/promo/glass_modes.png" alt="Liquid Prism, Hybrid Glass, and Soft Opal material comparison" width="100%" />
</p>

### Shader Pipeline — [`shaders/liquid_glass.frag`](shaders/liquid_glass.frag)
- **Uniforms:** inverse target dimensions (`uInvSize`), CPU-precomputed light pool centers (`uPoolA`, `uPoolB`) and wave phases (`uCausticPhase`, `uCausticWave2`), primary/secondary track tones (`uPrimary`, `uSecondary`), intensity (`uStrength`), and material selector (`uMode`: `0.0` Soft, `0.5` Hybrid, `1.0` Liquid).
- **Async Offscreen Low-Res Target (`max 420px`):** executes asynchronously via `picture.toImage` on a compact GPU texture and upscales full-screen with hardware bilinear filtering (`FilterQuality.medium`), slashing fragment fill-rate across mid-range and entry-level GPUs with zero perceptible quality loss.
- **Zero Per-Pixel `sqrt` & Sin-Free Noise:** replaces `length()` with squared-distance `dot(d, d)` falloff, moves sinusoidal phase math to CPU once per frame, uses uniform-mode branching (zero warp divergence), and replaces `sin` noise with `fastHash` (precision-safe on Mali, Adreno, and PowerVR at `mediump`).
- **Optics & Anti-Banding:** dual phase-shifted caustics composited via `BlendMode.screen` (`alpha ≤ 0.34`), horizontal RGB dispersion up to `disp = 0.032` in Liquid mode, and subtle OLED dithering grain.
- **Zero Widget Churn:** cached `_LiquidImagePainter` reuses a single `Paint` instance and paces background shader updates to ~`30fps`, keeping foreground scrolling and controls locked to `60/120Hz`.

### Material Profiles (`GlassMaterialStyle`)

| Profile | Rim &amp; Highlight Construction | Interior Alpha Range | Visual Role |
| :--- | :--- | :--- | :--- |
| **`Liquid Prism`** | 5-stop chromatic rim (`1.15px`) + curved zenith meniscus arc + bottom cyan bounce | `0.32–0.52` | High-clarity glossy crystal |
| **`Hybrid Glass`** | 4-stop rim (`0.95px`) + refined top sheen (`0.85px`) | `0.42–0.60` | Balanced daily legibility |
| **`Soft Opal`** | Gaussian outer bloom (`blur: 2.2`) + feathered pearl hairline (`0.75px`) | `0.48–0.66` | Diffused, borderless silk |

---

## 2. Atmospheric Themes &amp; HSV Palette Extraction

`WallpaperGlassStage` isolates the full-bleed background inside a `RepaintBoundary`, offering 6 optimized themes (`900×1950` in `assets/wallpapers/`).

<p align="center">
  <img src="docs/promo/wallpapers_showcase.png" alt="Six curated atmospheric wallpaper themes" width="100%" />
</p>

- **Adaptive Artwork Sampling:** [MainActivity.kt](android/app/src/main/kotlin/com/sona/music/MainActivity.kt) scores album art pixels in **HSV** space and clamps saturation (`0.42..0.78`) and value (`0.48..0.72`) to derive legible `primary / secondary` accent pairs.
- **Ambient Glaze:** the extracted palette blends into a calibrated vertical scrim over the chosen theme so artwork, dock, mini-player, and system media notification stay visually unified.

---

## 3. Native Audio Pipeline, Notifications &amp; Widget

Audio playback and OS integration run natively in **Kotlin**, communicating with Flutter through `com.sona.music/engine` (`MethodChannel`) and `com.sona.music/events` (`EventChannel`).

- **Playback Engine (`MediaPlayer`):** `AudioFocusRequest` (`AUDIOFOCUS_GAIN` / `USAGE_MEDIA`), `content://` and direct path decoding, millisecond `seekTo`, `350ms` progress events, and Bluetooth/headset transport callbacks.
- **Media Service &amp; `MediaSession` ([SonaPlaybackService.kt](android/app/src/main/kotlin/com/sona/music/SonaPlaybackService.kt)):**
  - `mediaPlayback` foreground service using a monochrome status-bar icon (`ic_sona_stat.xml`).
  - **Velvety Notification Tint (`tuneAmbientBackgroundColor`):** clamps artwork accents in `HSV` (`S: 0.38..0.62`, `V: 0.22..0.36`) for guaranteed white text and icon contrast.
  - **Styled Artwork (`buildStyledArtwork`):** renders a `512×512` rounded (`48px`) cover card with a soft vignette and luminous rim off the UI thread (`ioExecutor`).
- **Home Widget ([SonaWidgetProvider.kt](android/app/src/main/kotlin/com/sona/music/SonaWidgetProvider.kt)):** `4×1` glass `AppWidget` backed by immutable `PendingIntent` actions (`prev`, `toggle`, `next`).
- **Equalizer Presets:** 4 five-band presets (`Studio Glass`, `Deep Bass`, `Vocal Clarity`, `Night Ambient`) rendered via live `Cubic Bezier` curves in Settings *(currently implemented as visual/persisted profile selection)*.

---

## 4. Smart Library Indexing &amp; Deduplication

<p align="center">
  <img src="docs/promo/features_editorial.png" alt="Orbital discovery, smart library, and velvety notification showcase" width="100%" />
</p>

- **Multi-Volume Discovery:** combines `MediaStore.Audio.Media`, `MediaStore.Files`, and direct folder traversal across internal and removable storage volumes.
- **Supported Formats:** `mp3`, `m4a`, `aac`, `flac`, `wav`, `ogg`, `opus`, `wma`, `amr`, `m4b`, `aiff`, `alac` while filtering system clips (`/ringtones/`, `/notifications/`, `/alarms/`, `/call_rec/`).
- **Metadata Parsing:** reads embedded `ID3` tags and falls back to filename sanitization (stripping `[320]`, `(Official Audio)`, splitting `Artist - Title`) plus heuristic genre mapping.
- **Silent Deduplication:** computes a fast **`SHA-256`** digest (file size + first `16KB`) alongside a canonical signature (`normalized_artist|normalized_title|duration_bucket_3s`, normalizing Arabic/Persian `ي/ك` and diacritics).
- **Library Views ([library_screen.dart](lib/screens/library_screen.dart)):** 5 views (**Tracks**, **Artists**, **Albums**, **Genres**, **Playlists**), live multi-field search, custom playlists, and swipe actions for Favorites and Up Next.

---

## 5. Orbital Discovery Geometry &amp; Interaction Physics

- **Parametric Arc ([orbital_similar_screen.dart](lib/screens/orbital_similar_screen.dart)):** discs are laid out along a mirrored `Quadratic Bezier` curve (`t ∈ [-0.18..1.18]`).
- **Continuous Keyed Motion:** each node holds a persistent `ValueKey('orbit_disc_${track.id}')`; tap or vertical swipe (`|Δy| > 40` or `> 380px/s`) animates position (`440ms`, `easeOutCubic`), scale (`420ms`, `easeOutBack`), and opacity (`300ms`) simultaneously with `AnimatedSwitcher` metadata transitions.
- **Now Playing ([now_playing_screen.dart](lib/screens/now_playing_screen.dart)):** scrubbable circular progress ring, vinyl rotation synchronized to playback state, horizontal track-switch swipe, drag-to-dismiss gesture, `ReorderableListView` queue, and sleep timer (`15/30/45/60` min).
- **Semi-Jelly Physics (`IosPressScale`):** anisotropic X/Y squish-and-rebound curve (`sin(3πt) · e^(-6.4t)`) scaled live by the Settings elasticity slider.
- **Morphing Dock (`FloatingGlassDock`):** exact centered bubble alignment across 5 equal slots (`widthFactor: 0.20`), mirrored automatically for RTL/LTR.

---

## 6. Synced Lyrics Engine (LRCLIB)

- **Open API Integration:** queries **LRCLIB** natively using track title, artist, and duration — no API key, no account, no tracking.
- **Timestamp Parsing:** maps responses to `LyricLine(text, timeMs?)`, handling both time-synced `LRC` and plain lyrics.
- **Reading UX:** soft top/bottom `ShaderMask` fade, automatic center-tracking scroll, 3-second user-scroll yield, and **tap-to-seek** on any line.

---

## 7. Bilingual RTL / LTR Architecture

<p align="center">
  <img src="docs/promo/bilingual_showcase.png" alt="Native English LTR and Persian RTL architecture" width="100%" />
</p>

- **Central Dictionary ([app_strings.dart](lib/l10n/app_strings.dart)):** isolated English and Persian tables including genre localization.
- **Complete Directional Mirroring:** live toggling in Settings flips `Directionality`, skip icons, orbital arc geometry, and dock alignment.
- **Typography:** bundled **`Vazirmatn`** (5 weights), `FontFeature.tabularFigures()` for jitter-free timers, and optional Persian numerals (`۱۲۳`).
- **Minimal Home ([home_screen.dart](lib/screens/home_screen.dart)):** time-aware greeting, daily mix hero, quick theme strip, auto-generated `2×2` playlist mosaics, and recent discoveries.

---

## 8. Render Budget &amp; Lifecycle Engineering

| Engineering Technique | Primary Location | Design Goal |
| :--- | :--- | :--- |
| **Isolated `BackdropFilter` Budget** | [glass_widgets.dart](lib/theme/glass_widgets.dart) | Live blur strictly on persistent dock/mini-player inside `RepaintBoundary` (`sigma ∈ [6, 14]`); zero blur inside scroll items or rings |
| **Lazy Asset Precaching** | [main.dart](lib/main.dart) | Decodes only the active wallpaper and cover on frame 1; warms remaining themes after `2.6s` idle |
| **Foreground Ticker Gating** | [main.dart](lib/main.dart) · [glass_widgets.dart](lib/theme/glass_widgets.dart) | `TickerMode` + `SonaGlassConfig.isForeground` halt shaders, EQ bars, and rotation immediately when backgrounded |
| **Lightweight Transitions &amp; Debounce** | [main.dart](lib/main.dart) · [app_controller.dart](lib/state/app_controller.dart) | `190ms` `FadeTransition` between tabs, deferred initial scan (`1.8s`), and `220ms` debounced disk persistence |
| **Leak-Safe &amp; Non-Blocking Exit** | [MainActivity.kt](android/app/src/main/kotlin/com/sona/music/MainActivity.kt) | `WeakReference<MainActivity>`, `isAlive` guards, and async daemon-thread `MediaPlayer` / `AudioFocus` release in `onDestroy()` |

---

## 9. Architecture, Installation &amp; Permissions

```mermaid
flowchart LR
    UI["Flutter UI Layer<br/>Liquid · Hybrid · Soft Opal<br/>GLSL Shader + Orbital Engine"] <-->|MethodChannel / EventChannel| BRIDGE["NativeAudioBridge<br/>com.sona.music/*"]
    BRIDGE <--> CORE["MainActivity.kt<br/>MediaPlayer · MediaStore · HSV · LRCLIB"]
    CORE --> SVC["SonaPlaybackService.kt<br/>Foreground mediaPlayback<br/>Velvety Notification Artwork"]
    CORE --> WID["SonaWidgetProvider.kt<br/>4×1 Glass AppWidget"]
    CORE --> FS[("Device Storage<br/>Multi-Volume Audio + Covers")]
```

### Download &amp; Verify Integrity

Signed release builds (**APK Signature Scheme v2**) are distributed via **[Releases](https://github.com/poryarastegar813-boop/sona-music/releases/latest)**:

- APK: **[`Sona-v3.1.1-signed.apk`](https://github.com/poryarastegar813-boop/sona-music/releases/download/v3.1.1/Sona-v3.1.1-signed.apk)**
- Checksum: **[`SHA256SUMS.txt`](https://github.com/poryarastegar813-boop/sona-music/releases/download/v3.1.1/SHA256SUMS.txt)**

```text
120817fa530cce4db227d60c0934cb4800853cde1208f1883552f1c989068d83  Sona-v3.1.1-signed.apk
```

```bash
sha256sum -c SHA256SUMS.txt
```

### Build from Source &amp; Android Permissions

```bash
git clone https://github.com/poryarastegar813-boop/sona-music.git
cd sona-music
flutter pub get
flutter analyze --no-fatal-infos
flutter test
flutter build apk --release
```

| Permission | Purpose |
| :--- | :--- |
| `READ_MEDIA_AUDIO` / `READ_EXTERNAL_STORAGE` | Read-only discovery and playback of local audio files |
| `POST_NOTIFICATIONS` | Media controls and artwork in notification shade &amp; lockscreen (Android 13+) |
| `FOREGROUND_SERVICE_MEDIA_PLAYBACK` | Continuous background playback |
| `INTERNET` | Fetching synced lyrics from **LRCLIB** on demand only |
| `WAKE_LOCK` | Uninterrupted playback while screen is off |

---

<div align="center">

<p>
  <a href="https://github.com/poryarastegar813-boop/sona-music/releases/latest">Latest Release</a> ·
  <a href="CHANGELOG.md">Changelog</a> ·
  <a href="CONTRIBUTING.md">Contributing</a> ·
  <a href="SECURITY.md">Security</a> ·
  <a href="LICENSE">MIT License</a>
</p>

<sub>Open Graph card (<code>1280×640</code>): <a href="docs/promo/social_preview.png"><code>docs/promo/social_preview.png</code></a></sub><br />
<sub><strong>Sona · سُنا</strong> — Optical glass UI &amp; native audio architecture for Android</sub>

</div>
