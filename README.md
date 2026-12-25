<div align="center">

<img src="assets/icon_512.png" width="96" alt="لوگوی سُنا" />

# سُنا · Sona

### موزیک‌پلیر نیمه‌ژله‌ای و شیشه مایع (Liquid Glass) برای اندروید و شیائومی HyperOS 3+

<p>
  <strong>فارسی</strong> · <a href="README.en.md">English</a>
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
  <img src="https://img.shields.io/badge/Bilingual-فارسی_RTL_%7C_EN_LTR-F5A9B8?style=flat-square" alt="Bilingual" />
</p>

<br />

<img src="docs/screenshots/hero_banner.png" alt="پیش‌نمایش سُنا v3.0" width="100%" />

</div>

<br />

---

## بازسازی کامل نسخه‌ی `v3.0.0`

<table>
  <tr>
    <td width="50%" valign="top">
      <h3>🛡️ ورود و خروج بدون باگ و کرش</h3>
      بازنویسی چرخه‌ی حیات <code>MainActivity.kt</code> و <code>SonaPlaybackService.kt</code> با <code>WeakReference</code>، گارد <code>isAlive</code>، تصحیح ترتیب <code>setOnPreparedListener</code>، آزادسازی ایمن <code>AudioFocus</code>، شروع آرام بدون سرویس شبح و مدیریت کامل <code>PopScope</code> و <code>WidgetsBindingObserver</code>.
    </td>
    <td width="50%" valign="top">
      <h3>⚡ شیدر GPU و نرمی واقعی ۱۲۰ FPS</h3>
      افزودن شیدر اختصاصی GLSL (<code>shaders/liquid_glass.frag</code>) با کائوستیک‌های نوری روان و <strong>حذف کامل <code>BackdropFilter</code> از داخل لیست‌های اسکرول‌شونده</strong> تا برنامه روی تمام گوشی‌های اندروید بدون کوچک‌ترین لگ یا داغی اجرا شود.
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <h3>🌌 ۶ پس‌زمینه‌ی لوکس قابل تعویض</h3>
      شفق نقره‌ای (<code>Aurora</code>)، افق مدار (<code>Earth</code>)، کویر لاجوردی (<code>Sapphire</code>)، گرگ‌ومیش مخملی (<code>Twilight</code>)، راه شیری (<code>Milky Way</code>) و افق رویداد (<code>Gargantua</code>) — قابل تعویض آنی از خانه و تنظیمات.
    </td>
    <td width="50%" valign="top">
      <h3>📱 شیائومی HyperOS 3+ و متن همگام</h3>
      سرویس واقعی <code>mediaPlayback</code> با آیکون تک‌رنگ مونوکروم نوار وضعیت، درخواست هم‌زمان مجوز موسیقی و اعلان پس از تثبیت فریم اول، متن همگام <strong>LRCLIB</strong> با اسکرول خودکار و کتابخانه هوشمند دوزبانه.
    </td>
  </tr>
</table>

---

## گالری رابط کاربری (`v3.0.0`)

### پخش‌کننده مداری، متن همگام و کشف مشابه

| شفق نقره‌ای (پخش) | کویر لاجوردی (پخش) | راه شیری (متن همگام) | گرگ‌ومیش مخملی (مداری) |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/01_player_fa.png" width="205" alt="پخش‌کننده اصلی" /> | <img src="docs/screenshots/02_player_aurora_fa.png" width="205" alt="کویر لاجوردی" /> | <img src="docs/screenshots/03_lyrics_online_fa.png" width="205" alt="متن آنلاین" /> | <img src="docs/screenshots/04_orbital_similar_fa.png" width="205" alt="کشف مداری" /> |

### خانه، کتابخانه هوشمند و تنظیمات iOS 26 / HyperOS 3+

| افق مدار (خانه) | کتابخانه هوشمند | افق رویداد (آلبوم‌ها) | گالری تم و تنظیمات |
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

1. فایل رسمی **[`Sona-v3.0.0-signed.apk`](https://github.com/poryarastegar813-boop/sona-music/releases/download/v3.0.0/Sona-v3.0.0-signed.apk)** را از بخش **[Releases](https://github.com/poryarastegar813-boop/sona-music/releases/tag/v3.0.0)** دانلود و نصب کنید.
2. پس از ورود و نمایش فریم اول، **هر دو مجوز دسترسی به موسیقی و نمایش اعلان** را تأیید کنید.
3. در گوشی‌های **شیائومی HyperOS 3+**، از بخش **تنظیمات → شیائومی HyperOS 3+ و اعلان‌ها**، باتری برنامه را روی **بدون محدودیت** قرار دهید.

<details>
<summary><strong>بررسی چک‌سام SHA-256 و امضای دیجیتال</strong></summary>

```text
41a9b9e8014996a15f051b9c0b030e3d9b38d202704cdd8b31f1fda35aa186c1  Sona-v3.0.0-signed.apk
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
