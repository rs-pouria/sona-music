<div align="center">

<img src="assets/icon_512.png" width="96" alt="Sona Logo" />

# Sona · سُنا

### Semi-Jelly Liquid Glass Music Player for Android & Xiaomi HyperOS 3+

<p>
  <a href="README.md">فارسی</a> · <strong>English</strong>
</p>

<p>
  <a href="https://github.com/poryarastegar813-boop/sona-music/releases/download/v3.0.0/Sona-v3.0.0-signed.apk">
    <img src="https://img.shields.io/badge/Download_APK-v3.0.0-FFFFFF?style=for-the-badge&logo=android&logoColor=000000" alt="Download Sona v3.0.0 APK" />
  </a>
  <a href="https://github.com/poryarastegar813-boop/sona-music/actions/workflows/ci.yml">
    <img src="https://img.shields.io/github/actions/workflow/status/poryarastegar813-boop/sona-music/ci.yml?branch=main&style=for-the-badge&label=CI" alt="CI Status" />
  </a>
  <a href="LICENSE">
    <img src="https://img.shields.io/badge/License-MIT-9BE6FF?style=for-the-badge" alt="MIT License" />
  </a>
</p>

<p>
  <img src="https://img.shields.io/badge/HyperOS_3+-Android_7→17-2CE3B5?style=flat-square" alt="HyperOS 3+ & Android" />
  <img src="https://img.shields.io/badge/Liquid_Shader-120_FPS-FF9F0A?style=flat-square" alt="GLSL Shader 120 FPS" />
  <img src="https://img.shields.io/badge/Flutter_3.50-Kotlin-69D2FF?style=flat-square&logo=flutter&logoColor=white" alt="Flutter & Kotlin" />
  <img src="https://img.shields.io/badge/Bilingual-FA_RTL_%7C_EN_LTR-F5A9B8?style=flat-square" alt="Bilingual" />
</p>

<br />

<img src="docs/screenshots/hero_banner.png" alt="Sona v3.0 Preview Banner" width="100%" />

</div>

<br />

---

## Highlights (`v3.0.0`)

- **Zero-Crash Entry/Exit Lifecycle:** Rebuilt `MainActivity.kt` & `SonaPlaybackService.kt` with `WeakReference`, `isAlive` guards, proper `setOnPreparedListener` ordering before `prepareAsync()`, `abandonAudioFocusRequest`, calm cold-start (`_isPlaying = false`), matched obsidian `LaunchTheme`/`NormalTheme`, `WidgetsBindingObserver`, and `PopScope`.
- **120 FPS GLSL Liquid Glass Engine:** Custom `shaders/liquid_glass.frag` shader caustics + **zero `BackdropFilter` inside scrolling lists** (live blur isolated to persistent chrome only inside `RepaintBoundary`).
- **6 Curated Wallpapers:** Switch instantly between *Silver Aurora*, *Orbital Dawn*, *Sapphire Dunes*, *Velvet Dusk*, *Milky Way*, and *Event Horizon* right from Home or Settings.
- **Native Xiaomi HyperOS 3+ Engine:** Real `mediaPlayback` foreground service, monochrome status icon (`ic_sona_stat.xml`), full `MediaSession` metadata, startup dual permissions after first frame settles, and HyperOS battery/notification shortcuts.
- **iOS 26 Semi-Jelly UX:** Anisotropic squish-stretch press physics, mathematically centered Morphing Jelly Dock, LRCLIB synced auto-scrolling lyrics, drag-to-dismiss player, library swipe actions, reorderable queue, and sleep timer.

## Preview (`v3.0.0`)

| Now Playing (EN) | Now Playing (FA) | Synced Lyrics | Settings & Themes |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/10_player_en.png" width="205" alt="English Player" /> | <img src="docs/screenshots/01_player_fa.png" width="205" alt="Persian Player" /> | <img src="docs/screenshots/03_lyrics_online_fa.png" width="205" alt="Lyrics" /> | <img src="docs/screenshots/08_smart_guard_fa.png" width="205" alt="Settings" /> |

## Install & Verify

Download **[`Sona-v3.0.0-signed.apk`](https://github.com/poryarastegar813-boop/sona-music/releases/download/v3.0.0/Sona-v3.0.0-signed.apk)** and **[`SHA256SUMS.txt`](https://github.com/poryarastegar813-boop/sona-music/releases/download/v3.0.0/SHA256SUMS.txt)** from **[Releases](https://github.com/poryarastegar813-boop/sona-music/releases/tag/v3.0.0)**.

```text
41a9b9e8014996a15f051b9c0b030e3d9b38d202704cdd8b31f1fda35aa186c1  Sona-v3.0.0-signed.apk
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
