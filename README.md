<div align="center">

<img src="assets/icon_512.png" width="96" alt="لوگوی سُنا" />

# سُنا · Sona

### موزیک‌پلیر نیمه‌ژله‌ای و شیشه مایع (Liquid Glass) برای اندروید و شیائومی HyperOS 3+

<p>
  <strong>فارسی</strong> · <a href="README.en.md">English</a>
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
  <img src="https://img.shields.io/badge/Bilingual-فارسی_RTL_%7C_EN_LTR-F5A9B8?style=flat-square" alt="Bilingual" />
</p>

<br />

<img src="docs/screenshots/hero_banner.png" alt="پیش‌نمایش سُنا v2.0" width="100%" />

</div>

<br />

---

## چرا سُنا متفاوت است؟

<table>
  <tr>
    <td width="50%" valign="top">
      <h3>✨ شیشه مایع و فیزیک نیمه‌ژله‌ای</h3>
      رابط کاربری الهام‌گرفته از <strong>iOS 26 Liquid Glass</strong> با بازتاب نوری لبه‌ی بالا (<code>Specular Catchlight</code>)، حاشیه‌ی شکست نور دو‌لایه، حرکت الاستیک غیرهمسان (<code>Squish &amp; Stretch</code>) و داک شناور <strong>Morphing Jelly</strong> با حباب لغزان مرکزی.
    </td>
    <td width="50%" valign="top">
      <h3>📱 بومی برای شیائومی HyperOS 3+</h3>
      سرویس واقعی پس‌زمینه (<code>SonaPlaybackService</code> با <code>mediaPlayback</code>)، آیکون مونوکروم شفاف نوار وضعیت (<code>ic_sona_stat.xml</code>)، کاور ۵۱۲px، متادیتای کامل <code>MediaSession</code> و دسترسی مستقیم به تنظیمات اعلان و باتری.
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <h3>🎤 متن آهنگ همگام (LRCLIB)</h3>
      دریافت آنلاین متن همگام‌شده با <strong>اسکرول خودکار مرکزی</strong>، محوشدگی نرم بالا/پایین (<code>ShaderMask</code>)، مکث هنگام اسکرول دستی و لمس هر خط برای پرش دقیق به همان لحظه.
    </td>
    <td width="50%" valign="top">
      <h3>🧠 کتابخانه هوشمند و بی‌صدا</h3>
      اسکن چندحجمی <code>MediaStore</code> و پوشه‌های گوشی (<code>Music</code>، <code>Download</code>، <code>Telegram</code>، <code>WhatsApp Audio</code>)، استخراج خودکار رنگ غالب کاور (HSV)، پلی‌لیست‌های پویا و حذف بی‌صدای فایل‌های تکراری در پس‌زمینه.
    </td>
  </tr>
</table>

---

## گالری رابط کاربری (`v2.0.0`)

### پخش‌کننده مداری، متن همگام و کشف مشابه

| پخش‌کننده اصلی | هاله‌ی پویای آلبوم | متن همگام با اسکرول | کشف مداری (`مشابه`) |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/01_player_fa.png" width="205" alt="پخش‌کننده اصلی" /> | <img src="docs/screenshots/02_player_aurora_fa.png" width="205" alt="هاله آلبوم" /> | <img src="docs/screenshots/03_lyrics_online_fa.png" width="205" alt="متن آنلاین" /> | <img src="docs/screenshots/04_orbital_similar_fa.png" width="205" alt="کشف مداری" /> |

### خانه، کتابخانه هوشمند و تنظیمات iOS 26 / HyperOS 3+

| خانه و میکس روزانه | کتابخانه هوشمند | نمای آلبوم‌ها | تنظیمات iOS 26 |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/05_home_fa.png" width="205" alt="خانه" /> | <img src="docs/screenshots/06_library_tracks_fa.png" width="205" alt="کتابخانه" /> | <img src="docs/screenshots/07_library_albums_fa.png" width="205" alt="آلبوم‌ها" /> | <img src="docs/screenshots/08_smart_guard_fa.png" width="205" alt="تنظیمات" /> |

<details>
<summary><strong>مشاهده پیش‌نمایش ویجت HyperOS 3+ و نسخه‌ی انگلیسی (LTR)</strong></summary>

<br />

| کنترل اعلان و ویجت | نسخه‌ی انگلیسی (LTR) |
| :---: | :---: |
| <img src="docs/screenshots/09_widget_settings_fa.png" width="250" alt="ویجت و اعلان" /> | <img src="docs/screenshots/10_player_en.png" width="250" alt="English Player" /> |

</details>

---

## نصب سریع و تأیید اصالت

1. فایل رسمی **[`Sona-v2.0.0-signed.apk`](https://github.com/poryarastegar813-boop/sona-music/releases/download/v2.0.0/Sona-v2.0.0-signed.apk)** (`51.77 MB`) را از بخش **[Releases](https://github.com/poryarastegar813-boop/sona-music/releases/tag/v2.0.0)** دانلود و نصب کنید.
2. هنگام اولین ورود، **هر دو مجوز دسترسی به موسیقی و نمایش اعلان** را تأیید کنید.
3. در گوشی‌های **شیائومی HyperOS 3+**، از بخش **تنظیمات → شیائومی HyperOS 3+ و اعلان‌ها**، باتری برنامه را روی **بدون محدودیت** قرار دهید تا کنترل لاک‌اسکرین و جزیره‌ی پویا همیشه فعال بماند.

<details>
<summary><strong>بررسی چک‌سام SHA-256 و امضای دیجیتال</strong></summary>

```text
b7af6461ba8fc717c8ffed4dd45db8b12543e28f059421ade1133aad9a55b54c  Sona-v2.0.0-signed.apk
```

```bash
sha256sum -c SHA256SUMS.txt
```

امضاشده با **APK Signature Scheme v2** (تأییدشده با `apksigner`). کلید خصوصی امضا خارج از مخزن نگهداری می‌شود.
</details>

---

## معماری سیستم

```mermaid
flowchart LR
    UI["Flutter 3.50 UI<br/>Semi-Jelly Liquid Glass"] <-->|MethodChannel / EventChannel| BRIDGE["NativeAudioBridge<br/>com.sona.music/*"]
    BRIDGE <--> CORE["MainActivity.kt<br/>MediaStore · HSV Palette · LRCLIB"]
    CORE --> SVC["SonaPlaybackService.kt<br/>Foreground mediaPlayback<br/>HyperOS 3+ & MediaSession"]
    CORE --> WID["SonaWidgetProvider.kt<br/>4×1 Glass AppWidget"]
    CORE --> FS[("Device Audio<br/>Multi-Volume + Folders")]
```

<details>
<summary><strong>ساختار پوشه‌ها</strong></summary>

```text
sona-music/
├── .github/
│   ├── ISSUE_TEMPLATE/           # قالب گزارش باگ و پیشنهاد قابلیت
│   └── workflows/
│       ├── ci.yml                # بررسی خودکار flutter analyze و flutter test
│       └── publish-release-assets.yml
├── android/app/src/main/
│   ├── kotlin/com/sona/music/
│   │   ├── MainActivity.kt       # موتور اسکن، استخراج کاور/رنگ، LRCLIB و کنترل مجوزها
│   │   ├── SonaPlaybackService.kt# سرویس واقعی Foreground ویژه HyperOS 3+
│   │   └── SonaWidgetProvider.kt # ویجت شیشه‌ای صفحه اصلی 4×1
│   └── res/drawable/ic_sona_stat.xml # آیکون تک‌رنگ مونوکروم نوار وضعیت
├── lib/
│   ├── data/                     # کتابخانه نمونه دمو
│   ├── l10n/app_strings.dart     # دیکشنری دوزبانه فارسی (RTL) و انگلیسی (LTR)
│   ├── models/music_models.dart  # مدل‌های داده آهنگ، پلی‌لیست، اکولایزر و متن همگام
│   ├── screens/                  # خانه، کتابخانه، پخش‌کننده مداری، مشابه و تنظیمات
│   ├── services/native_bridge.dart
│   ├── state/app_controller.dart
│   └── theme/glass_widgets.dart  # GlassCard، JellyPressScale، LivingAurora و Dock
├── docs/screenshots/             # بنر و ۱۰ اسکرین‌شات رسمی
├── CHANGELOG.md
├── CONTRIBUTING.md
├── LICENSE                       # MIT
└── SECURITY.md
```
</details>

<details>
<summary><strong>ساخت از روی سورس‌کد و مجوزها</strong></summary>

```bash
git clone https://github.com/poryarastegar813-boop/sona-music.git
cd sona-music
flutter pub get
flutter analyze --no-fatal-infos
flutter test
flutter build apk --release
```

| مجوز | دلیل استفاده |
| :--- | :--- |
| `READ_MEDIA_AUDIO` / `READ_EXTERNAL_STORAGE` | شناسایی و پخش فایل‌های صوتی گوشی |
| `POST_NOTIFICATIONS` | نمایش کنترل پخش و کاور در اعلان و لاک‌اسکرین (اندروید ۱۳+) |
| `FOREGROUND_SERVICE_MEDIA_PLAYBACK` | پایداری پخش پس‌زمینه و پشتیبانی از **HyperOS 3+** |
| `INTERNET` | فقط برای دریافت متن همگام آهنگ از سرویس آزاد **LRCLIB** |
| `WAKE_LOCK` | جلوگیری از قطع صدا هنگام خاموش‌شدن صفحه |

</details>

---

<div align="center">

<p>
  <a href="CHANGELOG.md">تغییرات نسخه‌ها</a> ·
  <a href="CONTRIBUTING.md">راهنمای مشارکت</a> ·
  <a href="SECURITY.md">سیاست امنیت</a> ·
  <a href="LICENSE">مجوز MIT</a>
</p>

<sub>ساخته‌شده با وسواس در طراحی و مهندسی صدا — <strong>سُنا (Sona v2.0.0)</strong></sub>

</div>
