<div align="center">

<img src="assets/icon_512.png" width="96" alt="Sona Logo" />

# Sona · سُنا

### Liquid & Soft Opal Glass Open-Source Music Player for Android

<p>
  <a href="README.md">فارسی</a> · <strong>English</strong>
</p>

<p>
  <a href="https://github.com/poryarastegar813-boop/sona-music/releases/download/v3.1.0/Sona-v3.1.0-signed.apk">
    <img src="https://img.shields.io/badge/Download_APK-v3.1.0-FFFFFF?style=for-the-badge&logo=android&logoColor=000000" alt="Download Sona v3.1.0 APK" />
  </a>
  <a href="https://github.com/poryarastegar813-boop/sona-music/actions/workflows/ci.yml">
    <img src="https://img.shields.io/github/actions/workflow/status/poryarastegar813-boop/sona-music/ci.yml?branch=main&style=for-the-badge&label=CI" alt="CI Status" />
  </a>
  <a href="LICENSE">
    <img src="https://img.shields.io/badge/License-MIT-9BE6FF?style=for-the-badge" alt="MIT License" />
  </a>
</p>

<p>
  <img src="https://img.shields.io/badge/Android-7→17-2CE3B5?style=flat-square" alt="Android 7 to 17" />
  <img src="https://img.shields.io/badge/Liquid_%26_Soft_Glass-Zero_Lag-FF9F0A?style=flat-square" alt="Liquid & Soft Glass" />
  <img src="https://img.shields.io/badge/Flutter_3.50-Kotlin-69D2FF?style=flat-square&logo=flutter&logoColor=white" alt="Flutter & Kotlin" />
  <img src="https://img.shields.io/badge/Bilingual-FA_RTL_%7C_EN_LTR-F5A9B8?style=flat-square" alt="Bilingual" />
</p>

<br />

<img src="docs/screenshots/hero_banner.png" alt="Sona v3.1 Preview Banner" width="100%" />

</div>

<br />

---

## Highlights (`v3.1.0`)

- **3-Way Liquid & Soft Opal Glass Engine:** Switch instantaneously in Settings between **Liquid** (chromatic prism rim + curved meniscus arc), **Hybrid** (velvety cushion + refined zenith glint), and **Soft Opal** (feathered pearl-mist bloom), backed by GPU GLSL shader `shaders/liquid_glass.frag`.
- **Zero-Lag App Entry & Exit:** Active-only first-frame image precaching (no 16-image spike), `TickerMode` + `SonaGlassConfig.isForeground` pausing all shader/EQ/vinyl loops instantly on backgrounding, lightweight `FadeTransition` tab switching, zero nested `BackdropFilter` on rings/lists, and non-blocking async `MediaPlayer` teardown in `onDestroy()`.
- **Fixed Orbital Similar Animations:** Every track disc uses a stable `ValueKey` so discs travel smoothly along the bezier orbit on tap or vertical swipe, paired with `AnimatedSwitcher` editorial metadata transitions.
- **Clean Open-Source Architecture:** Removed simulated/fake duplicate testing UI, removed cluttered sections from Settings (language toggle lives cleanly in Settings only; Home keeps its minimal time-based greeting).
- **Rich Velvety Notification Background:** HSV-tuned ambient colorization and rounded luminous-rimmed 512px artwork generated off the UI thread (`ioExecutor`).

## Preview (`v3.1.0`)

| Now Playing (EN · Soft Opal) | Now Playing (FA · Liquid) | Synced Lyrics (Hybrid) | Settings & Glass Styles |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/10_player_en.png" width="205" alt="English Player" /> | <img src="docs/screenshots/01_player_fa.png" width="205" alt="Persian Player" /> | <img src="docs/screenshots/03_lyrics_online_fa.png" width="205" alt="Lyrics" /> | <img src="docs/screenshots/08_smart_guard_fa.png" width="205" alt="Settings" /> |

## Install & Verify

Download **[`Sona-v3.1.0-signed.apk`](https://github.com/poryarastegar813-boop/sona-music/releases/download/v3.1.0/Sona-v3.1.0-signed.apk)** and **[`SHA256SUMS.txt`](https://github.com/poryarastegar813-boop/sona-music/releases/download/v3.1.0/SHA256SUMS.txt)** from **[Releases](https://github.com/poryarastegar813-boop/sona-music/releases/tag/v3.1.0)**.

```text
d9bf09ea5e2701393fe4c1b41d072bacca11f5b16508bf263aa7c740d8f6f5d2  Sona-v3.1.0-signed.apk
```

```bash
sha256sum -c SHA256SUMS.txt
```

## Build from Source

```bash
git clone https://github.com/poryarastegar813-boop/sona-music.git
cd sona-music
flutter pub get
flutter analyze --no-fatal-infos
flutter test
flutter build apk --release
```

---

<div align="center">

[Changelog](CHANGELOG.md) · [Contributing](CONTRIBUTING.md) · [Security](SECURITY.md) · [MIT License](LICENSE)

</div>
