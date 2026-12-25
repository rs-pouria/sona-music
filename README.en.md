<div align="center">

<img src="assets/icon_512.png" width="88" alt="Sona Logo" />

# Sona · سُنا

### Open-Source Liquid Glass &amp; Soft Opal Music Player for Android

<p>
  <a href="README.md">فارسی</a> · <strong>English</strong> · <a href="CHANGELOG.md">Changelog</a>
</p>

<p>
  <a href="https://github.com/poryarastegar813-boop/sona-music/releases/download/v3.1.0/Sona-v3.1.0-signed.apk">
    <img src="https://img.shields.io/badge/Download_APK-v3.1.0-FFFFFF?style=for-the-badge&logo=android&logoColor=000000" alt="Download Sona v3.1.0 Signed APK" />
  </a>
  <a href="https://github.com/poryarastegar813-boop/sona-music/releases/tag/v3.1.0">
    <img src="https://img.shields.io/badge/Release-Latest-7CE8FF?style=for-the-badge&logo=github&logoColor=000000" alt="Latest Release" />
  </a>
  <a href="https://github.com/poryarastegar813-boop/sona-music/actions/workflows/ci.yml">
    <img src="https://img.shields.io/github/actions/workflow/status/poryarastegar813-boop/sona-music/ci.yml?branch=main&style=for-the-badge&label=CI" alt="CI Status" />
  </a>
  <a href="LICENSE">
    <img src="https://img.shields.io/badge/License-MIT-B69CFF?style=for-the-badge" alt="MIT License" />
  </a>
</p>

<p>
  <img src="https://img.shields.io/badge/Android-7_→_17-2CE3B5?style=flat-square" alt="Android 7 to 17" />
  <img src="https://img.shields.io/badge/Glass_Modes-Liquid_·_Hybrid_·_Soft_Opal-69D2FF?style=flat-square" alt="Glass Modes" />
  <img src="https://img.shields.io/badge/Shader-GLSL_GPU-FF9F0A?style=flat-square" alt="GLSL Shader" />
  <img src="https://img.shields.io/badge/Performance-Zero_Lag_120fps-4ADE80?style=flat-square" alt="Performance" />
  <img src="https://img.shields.io/badge/Stack-Flutter_·_Kotlin-8BB8FF?style=flat-square" alt="Flutter and Kotlin" />
</p>

<br />

<img src="docs/screenshots/hero_banner.png" alt="Sona v3.1.0 Hero Showcase" width="100%" />

</div>

<br />

> **Sona** is a genuine, open-source music player crafted for pure clarity, optical glass depth, and effortless 60/120 FPS motion — zero gimmicks, zero fake logs, just your music.

---

## 3-Way Optical Glass System

Switch instantly in Settings between three distinct materials driven by a shared GPU GLSL shader (`shaders/liquid_glass.frag`):

<p align="center">
  <img src="docs/promo/glass_modes.png" alt="Sona Liquid, Hybrid, and Soft Opal Glass comparison" width="100%" />
</p>

| Mode | Optical Character | Best For |
| :--- | :--- | :--- |
| **Liquid Prism** | Chromatic prism edge (white → icy cyan → soft violet), curved top meniscus arc & crisp mirror clarity | High-contrast glossy look |
| **Hybrid Glass** | Velvety cushion body paired with subtle top specular glint and optimal text legibility | Everyday listening |
| **Soft Opal** | Feathered pearl-mist bloom, zero sharp borders, silk-smooth calm diffusion | Late-night & soft artwork |

---

## 6 Curated Wallpapers

<p align="center">
  <img src="docs/promo/wallpapers_showcase.png" alt="6 Curated Sona Wallpaper Themes" width="100%" />
</p>

Switch seamlessly between **Silver Aurora**, **Orbital Dawn**, **Sapphire Dunes**, **Velvet Dusk**, **Milky Way**, and **Event Horizon** from Home or Settings.

---

## Crafted Details &amp; Key Features

<p align="center">
  <img src="docs/promo/features_editorial.png" alt="Sona v3.1.0 Editorial Feature Showcase" width="100%" />
</p>

- **Fixed Orbital Similar Discovery:** Stable `ValueKey`s let every album disc glide smoothly along the luminous bezier orbit on tap or vertical swipe, synced with `AnimatedSwitcher` editorial metadata transitions.
- **Smart Auto-Categorized Library:** Multi-volume Android scan organizing music by **Artist, Album, Genre & Playlists** with instant search and swipe actions.
- **Synced LRCLIB Lyrics & Tactile Playback:** Auto-scrolling centered lyrics, tap-to-seek lines, drag-to-dismiss player, reorderable queue, sleep timer, and elastic Semi-Jelly physics.
- **Velvety Media Notification & Widget:** HSV-tuned high-contrast ambient background + rounded 512px luminous-rimmed artwork generated off the UI thread (`ioExecutor`), plus a 4×1 glass home widget and live equalizer presets.

---

## True Bilingual UX (English LTR ⇄ Persian RTL)

<p align="center">
  <img src="docs/promo/bilingual_showcase.png" alt="Sona bilingual RTL and LTR showcase" width="100%" />
</p>

---

## Zero-Lag Lifecycle Engineering

- **Active-only first-frame precache:** Eliminates the 16-image cold-start decode spike.
- **Instant background freeze:** `TickerMode` + `SonaGlassConfig.isForeground` immediately halt GPU shaders, EQ bars, and disc rotation when minimized or exiting.
- **No nested `BackdropFilter`s:** Scroll lists, orbital ring, and Similar screen use lightweight [`OpticalGlassRimPainter`](lib/theme/glass_widgets.dart).
- **Non-blocking exit & lightweight transitions:** Crisp 190ms `FadeTransition` between tabs, debounced state persistence, and async `MediaPlayer` teardown in `onDestroy()`.

---

## Download, Verify &amp; Build

Download **[`Sona-v3.1.0-signed.apk`](https://github.com/poryarastegar813-boop/sona-music/releases/download/v3.1.0/Sona-v3.1.0-signed.apk)** (55.0 MB) and **[`SHA256SUMS.txt`](https://github.com/poryarastegar813-boop/sona-music/releases/download/v3.1.0/SHA256SUMS.txt)** from **[Releases](https://github.com/poryarastegar813-boop/sona-music/releases/tag/v3.1.0)**.

```text
d9bf09ea5e2701393fe4c1b41d072bacca11f5b16508bf263aa7c740d8f6f5d2  Sona-v3.1.0-signed.apk
```

```bash
sha256sum -c SHA256SUMS.txt
```

```bash
git clone https://github.com/poryarastegar813-boop/sona-music.git
cd sona-music
flutter pub get
flutter analyze --no-fatal-infos
flutter test
flutter build apk --release
```

> **Tip:** Upload [`docs/promo/social_preview.png`](docs/promo/social_preview.png) (`1280×640`) under **Settings → Social preview** for rich Open Graph cards when sharing the repository.

---

<div align="center">

<p>
  <a href="https://github.com/poryarastegar813-boop/sona-music/releases/latest">Latest Release</a> ·
  <a href="CHANGELOG.md">Changelog</a> ·
  <a href="CONTRIBUTING.md">Contributing</a> ·
  <a href="SECURITY.md">Security</a> ·
  <a href="LICENSE">MIT License</a>
</p>

<sub>Crafted with obsession for glass optics and audio engineering — <strong>Sona v3.1.0</strong></sub>

</div>
