<div align="center">

<img src="assets/icon_512.png" width="96" alt="Sona Logo" />

# Sona · سُنا

### Semi-Jelly Liquid Glass Music Player for Android & Xiaomi HyperOS 3+

<p>
  <a href="README.md">فارسی</a> · <strong>English</strong>
</p>

<p>
  <a href="https://github.com/poryarastegar813-boop/sona-music/releases/download/v2.0.0/Sona-v2.0.0-signed.apk">
    <img src="https://img.shields.io/badge/Download_APK-v2.0.0-FFFFFF?style=for-the-badge&logo=android&logoColor=000000" alt="Download Sona v2.0.0 APK" />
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
  <img src="https://img.shields.io/badge/Flutter_3.50-Dart_3.14-69D2FF?style=flat-square&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Native_Engine-Kotlin-B36CFF?style=flat-square&logo=kotlin&logoColor=white" alt="Kotlin" />
  <img src="https://img.shields.io/badge/Bilingual-FA_RTL_%7C_EN_LTR-F5A9B8?style=flat-square" alt="Bilingual" />
</p>

<br />

<img src="docs/screenshots/hero_banner.png" alt="Sona v2.0 Preview Banner" width="100%" />

</div>

<br />

---

## Highlights

- **iOS 26 Semi-Jelly Liquid Glass UI:** Uniform translucent frosted glass surfaces with curved top specular catchlights, dual-edge refraction rims, anisotropic **Squish & Stretch** press physics (tunable via Settings), and a **Morphing Jelly Dock** with a centered sliding bubble lens.
- **Native Xiaomi HyperOS 3+ Media Engine:** First-class `SonaPlaybackService` (`foregroundServiceType="mediaPlayback"`), monochrome transparent status icon (`ic_sona_stat.xml`), full `MediaSession` metadata (`512px` artwork, seekable state), and direct HyperOS notification & battery shortcuts.
- **Startup Dual Permissions:** Automatically requests both **Audio Storage** and **`POST_NOTIFICATIONS`** permissions on first launch.
- **Synced Lyrics (LRCLIB):** Auto-centered scrolling lyrics with `ShaderMask` vertical edge fade, tap-to-seek, and offline caching.
- **Smart Auto-Discovery & Silent Deduplication:** Multi-volume `MediaStore` + direct folder sweep (`Music`, `Download`, `Telegram`, `WhatsApp Audio`, `SHAREit`, `Zapya`), native HSV cover palette extraction, dynamic smart playlists, and silent background duplicate protection.
- **Bilingual (Persian RTL & English LTR):** Instant switching with Vazirmatn typography, tabular durations, drag-to-dismiss player, library swipe actions, reorderable queue, and sleep timer.

## Preview (`v2.0.0`)

| Now Playing (EN) | Now Playing (FA) | Synced Lyrics | Settings (iOS 26) |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/10_player_en.png" width="205" alt="English Player" /> | <img src="docs/screenshots/01_player_fa.png" width="205" alt="Persian Player" /> | <img src="docs/screenshots/03_lyrics_online_fa.png" width="205" alt="Lyrics" /> | <img src="docs/screenshots/08_smart_guard_fa.png" width="205" alt="Settings" /> |

## Install & Verify

Download **[`Sona-v2.0.0-signed.apk`](https://github.com/poryarastegar813-boop/sona-music/releases/download/v2.0.0/Sona-v2.0.0-signed.apk)** and **[`SHA256SUMS.txt`](https://github.com/poryarastegar813-boop/sona-music/releases/download/v2.0.0/SHA256SUMS.txt)** from **[Releases](https://github.com/poryarastegar813-boop/sona-music/releases/tag/v2.0.0)**.

```text
b7af6461ba8fc717c8ffed4dd45db8b12543e28f059421ade1133aad9a55b54c  Sona-v2.0.0-signed.apk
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
