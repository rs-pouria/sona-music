<div align="center">

<img src="assets/icon_512.png" width="88" alt="لوگوی سُنا" />

# سُنا · Sona

### موزیک‌پلیر متن‌باز اندروید با شیشه‌ی مایع (`Liquid Glass`) و شیشه‌ی نرم مخملی (`Soft Opal`)

<p>
  <strong>فارسی</strong> · <a href="README.en.md">English</a> · <a href="CHANGELOG.md">تاریخچه‌ی تغییرات</a>
</p>

<p>
  <a href="https://github.com/poryarastegar813-boop/sona-music/releases/download/v3.1.0/Sona-v3.1.0-signed.apk">
    <img src="https://img.shields.io/badge/دانلود_مستقیم_APK-v3.1.0-FFFFFF?style=for-the-badge&logo=android&logoColor=000000" alt="Download Sona v3.1.0 Signed APK" />
  </a>
  <a href="https://github.com/poryarastegar813-boop/sona-music/releases/tag/v3.1.0">
    <img src="https://img.shields.io/badge/انتشار_رسمی-Latest_Release-7CE8FF?style=for-the-badge&logo=github&logoColor=000000" alt="Latest Release" />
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

<img src="docs/screenshots/hero_banner.png" alt="پیش‌نمایش سینمایی سُنا v3.1.0" width="100%" />

</div>

<br />

> **سُنا** برای کسانی ساخته شده که می‌خواهند یک موزیک‌پلیر واقعی، سریع و بدون شلوغی‌های مصنوعی روی گوشی خود داشته باشند — جایی که **شفافیت شیشه، لطافت انیمیشن و خوانایی موسیقی** در اولویت اول است.

---

## فهرست بخش‌ها

- [سه‌گانه‌ی جنس شیشه](#سه‌گانه‌ی-جنس-شیشه)
- [۶ پس‌زمینه‌ی لوکس و هماهنگ](#۶-پس‌زمینه‌ی-لوکس-و-هماهنگ)
- [جزئیات طراحی و قابلیت‌ها](#جزئیات-طراحی-و-قابلیت‌ها)
- [دوزبانه‌ی واقعی فارسی و انگلیسی](#دوزبانه‌ی-واقعی-فارسی-و-انگلیسی)
- [چرا سُنا روان و بی‌لگ اجرا می‌شود؟](#چرا-سُنا-روان-و-بی‌لگ-اجرا-می‌شود)
- [دانلود، نصب و تأیید اصالت](#دانلود-نصب-و-تأیید-اصالت)
- [معماری فنی و ساختار پروژه](#معماری-فنی-و-ساختار-پروژه)
- [پرسش‌های متداول](#پرسش‌های-متداول)

---

## سه‌گانه‌ی جنس شیشه

با یک لمس در تنظیمات، شخصیت بصری کل برنامه را بین سه متریال اختصاصی تغییر دهید — همگی هماهنگ با شیدر GPU اختصاصی (`shaders/liquid_glass.frag`):

<p align="center">
  <img src="docs/promo/glass_modes.png" alt="مقایسه‌ی سه‌حالته‌ی جنس شیشه در سُنا" width="100%" />
</p>

| حالت | ظاهر و فیزیک نور | مناسب برای |
| :--- | :--- | :--- |
| **لیکوئید (`Liquid Prism`)** | لبه‌ی منشوری کروماتیک (سفید ← فیروزه‌ای ← یاسی)، قوس منیسک نوری بالا و شفافیت آینه‌ای | طرفداران سبک کریستالی و براق |
| **ترکیبی (`Hybrid Glass`)** | بدنه‌ی نرم و عمیق همراه با برق نوری ظریف در لبه‌ی بالایی و بیشترین خوانایی متن‌ها | استفاده‌ی روزمره و طولانی‌مدت |
| **نرم مخملی (`Soft Opal`)** | هاله‌ی مرواریدی محو بدون خطوط تیز، حس لطیف و آرامش‌بخش ابریشم | شب‌نشینی و کاورهای لطیف |

---

## ۶ پس‌زمینه‌ی لوکس و هماهنگ

هر تم پس‌زمینه به‌صورت هوشمند با رنگ غالب کاور آهنگ و جنس شیشه ترکیب می‌شود و بدون تأخیر از **خانه** یا **تنظیمات** قابل تعویض است:

<p align="center">
  <img src="docs/promo/wallpapers_showcase.png" alt="گالری ۶ تم پس‌زمینه‌ی سُنا" width="100%" />
</p>

---

## جزئیات طراحی و قابلیت‌ها

<p align="center">
  <img src="docs/promo/features_editorial.png" alt="قابلیت‌های کلیدی سُنا v3.1.0" width="100%" />
</p>

<table>
  <tr>
    <td width="50%" valign="top">
      <h3>🪐 کشف مشابه با انیمیشن مداری واقعی</h3>
      هر دیسک با <code>ValueKey</code> پایدار روی منحنی نوری جابه‌جا می‌شود؛ با ضربه یا سوایپ عمودی، آهنگ انتخاب‌شده نرم و دقیق به مرکز مدار می‌لغزد و اطلاعات کناری با <code>AnimatedSwitcher</code> به‌روز می‌شوند.
    </td>
    <td width="50%" valign="top">
      <h3>📚 کتابخانه‌ی هوشمند و فوق‌سریع</h3>
      اسکن چندحجمی حافظه و پوشه‌های موسیقی، مرتب‌سازی خودکار بر اساس <strong>خواننده، آلبوم، سبک و پلی‌لیست</strong>، جستجوی آنی و ژست‌های سوایپ برای لایک یا افزودن به صف پخش بعدی.
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <h3>🎵 متن همگام و کنترل لمسی پخش</h3>
      دریافت متن همگام‌سازی‌شده از سرویس آزاد <strong>LRCLIB</strong> با اسکرول خودکار مرکزی، پرش لمسی به هر مصرع، تایمر خواب، صف پخش قابل جابه‌جایی (Drag &amp; Drop) و فیزیک نیمه‌ژله‌ای (Elastic).
    </td>
    <td width="50%" valign="top">
      <h3>🎨 پس‌زمینه‌ی مخملی نوتیفیکیشن</h3>
      تنظیم رنگ HSV مخملی با کنتراست بالا برای متن سفید و ساخت کاور ۵۱۲px گرد با قاب شیشه‌ای نرم روی ترد پس‌زمینه (<code>ioExecutor</code>)، به‌همراه ویجت شیشه‌ای صفحه اصلی <code>4×1</code> و اکولایزر استودیویی.
    </td>
  </tr>
</table>

---

## دوزبانه‌ی واقعی فارسی و انگلیسی

تغییر زبان فقط در **تنظیمات** قرار دارد تا صفحه‌ی **خانه** مینیمال و تمیز بماند و فقط با پیام خوشامدگویی زمانی و پیشنهادهای هوشمند پذیرای شما باشد:

<p align="center">
  <img src="docs/promo/bilingual_showcase.png" alt="پشتیبانی دوزبانه‌ی واقعی فارسی RTL و انگلیسی LTR در سُنا" width="100%" />
</p>

---

## چرا سُنا روان و بی‌لگ اجرا می‌شود؟

- **شروع سبک در فریم اول:** پیش‌بارگذاری *فقط پس‌زمینه و کاور فعال* هنگام ورود (به‌جای دیکود هم‌زمان ۱۶ تصویر سنگین).
- **توقف کامل در پس‌زمینه:** استفاده از `TickerMode` و `SonaGlassConfig.isForeground` تا شیدر GPU، اکولایزر و چرخش وینیل دقیقاً لحظه‌ی خروج متوقف شوند.
- **حذف بلورهای تودرتو:** `BackdropFilter` تنها روی عناصر شناور دائمی و با سقف بهینه اعمال می‌شود؛ کارت‌های اسکرول، حلقه‌ی مداری و صفحه‌ی مشابه با [`OpticalGlassRimPainter`](lib/theme/glass_widgets.dart) رندر می‌شوند.
- **انتقال سبک و خروج بدون مکث:** جایگزینی `ScaleTransition` سنگین با `FadeTransition` ۱۹۰ms و آزادسازی ناهم‌زمان `MediaPlayer` در `onDestroy()`.
- **اسکن غیرمسدودکننده و ذخیره‌سازی هوشمند:** اسکن اولیه پس از تثبیت رابط اجرا می‌شود و تنظیمات با `debounce` ذخیره می‌شوند.

---

## گالری کامل نماها

<details>
<summary><strong>مشاهده تمام ۱۰ اسکرین‌شات خام با وضوح بالا</strong></summary>

<br />

| پخش‌کننده (Liquid) | پخش‌کننده (Soft Opal) | متن همگام (Hybrid) | مشابه مداری |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/01_player_fa.png" width="195" alt="پخش‌کننده لیکوئید" /> | <img src="docs/screenshots/02_player_aurora_fa.png" width="195" alt="پخش‌کننده نرم مخملی" /> | <img src="docs/screenshots/03_lyrics_online_fa.png" width="195" alt="متن همگام" /> | <img src="docs/screenshots/04_orbital_similar_fa.png" width="195" alt="مشابه مداری" /> |

| خانه مینیمال | کتابخانه (آهنگ‌ها) | کتابخانه (آلبوم‌ها) | تنظیمات (۳ جنس شیشه) |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/05_home_fa.png" width="195" alt="خانه" /> | <img src="docs/screenshots/06_library_tracks_fa.png" width="195" alt="کتابخانه" /> | <img src="docs/screenshots/07_library_albums_fa.png" width="195" alt="آلبوم‌ها" /> | <img src="docs/screenshots/08_smart_guard_fa.png" width="195" alt="تنظیمات" /> |

| پیش‌نمایش اعلان مخملی و اکولایزر | نسخه‌ی انگلیسی (Soft Opal · LTR) |
| :---: | :---: |
| <img src="docs/screenshots/09_widget_settings_fa.png" width="230" alt="اعلان و اکولایزر" /> | <img src="docs/screenshots/10_player_en.png" width="230" alt="English Player" /> |

</details>

---

## دانلود، نصب و تأیید اصالت

1. فایل رسمی و امضاشده‌ی **[`Sona-v3.1.0-signed.apk`](https://github.com/poryarastegar813-boop/sona-music/releases/download/v3.1.0/Sona-v3.1.0-signed.apk)** (۵۵٫۰ مگابایت) را از بخش **[Releases](https://github.com/poryarastegar813-boop/sona-music/releases/tag/v3.1.0)** دانلود و نصب کنید.
2. پس از ورود به برنامه، مجوز دسترسی به موسیقی و اعلان را برای پخش فایل‌های گوشی و نمایش کنترل پخش تأیید کنید.
3. برای تغییر **جنس شیشه**، **پس‌زمینه** یا **زبان (فارسی / English)** به تب **تنظیمات** بروید.

<details>
<summary><strong>بررسی چک‌سام SHA-256 و امضای دیجیتال</strong></summary>

```text
d9bf09ea5e2701393fe4c1b41d072bacca11f5b16508bf263aa7c740d8f6f5d2  Sona-v3.1.0-signed.apk
```

```bash
sha256sum -c SHA256SUMS.txt
```

امضاشده با **APK Signature Scheme v2** (تأییدشده با `apksigner verify --verbose`). کلید خصوصی امضا خارج از مخزن نگهداری می‌شود.
</details>

---

## معماری فنی و ساختار پروژه

```mermaid
flowchart LR
    UI["Flutter 3.50 UI<br/>Liquid · Hybrid · Soft Opal"] <-->|MethodChannel / EventChannel| BRIDGE["NativeAudioBridge<br/>com.sona.music/*"]
    BRIDGE <--> CORE["MainActivity.kt<br/>MediaStore · HSV Palette · LRCLIB"]
    CORE --> SVC["SonaPlaybackService.kt<br/>Velvety Media Notification"]
    CORE --> WID["SonaWidgetProvider.kt<br/>4×1 Glass AppWidget"]
    CORE --> FS[("Device Audio<br/>Multi-Volume + Folders")]
```

<details>
<summary><strong>ساخت از روی سورس‌کد و جدول مجوزها</strong></summary>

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
| `READ_MEDIA_AUDIO` / `READ_EXTERNAL_STORAGE` | شناسایی و پخش فایل‌های صوتی داخل گوشی |
| `POST_NOTIFICATIONS` | نمایش کنترل پخش و کاور در اعلان و صفحه قفل (اندروید ۱۳+) |
| `FOREGROUND_SERVICE_MEDIA_PLAYBACK` | پایداری پخش در پس‌زمینه |
| `INTERNET` | فقط برای دریافت متن همگام آهنگ از سرویس آزاد **LRCLIB** |
| `WAKE_LOCK` | جلوگیری از قطع صدا هنگام خاموش‌شدن صفحه |

</details>

---

## پرسش‌های متداول

<details>
<summary><strong>چرا دکمه‌ی تغییر زبان در صفحه‌ی خانه نیست؟</strong></summary>
برای خلوت و چشم‌نواز ماندن صفحه‌ی خانه، تغییر زبان و انتخاب جنس شیشه هر دو در بخش <strong>تنظیمات → ظاهر و زبان</strong> متمرکز شده‌اند.
</details>

<details>
<summary><strong>آیا سُنا بدون اینترنت کار می‌کند؟</strong></summary>
بله. پخش، دسته‌بندی، کاورها، شیدر، تم‌ها و اکولایزر همگی ۱۰۰٪ آفلاین کار می‌کنند. اینترنت فقط در صورت زدن دکمه‌ی «دریافت متن» برای استعلام از <strong>LRCLIB</strong> استفاده می‌شود.
</details>

<details>
<summary><strong>چگونه تصویر پیش‌نمایش شبکه‌های اجتماعی گیت‌هاب را فعال کنم؟</strong></summary>
تصویر استاندارد <code>1280×640</code> در مسیر <a href="docs/promo/social_preview.png"><code>docs/promo/social_preview.png</code></a> آماده است؛ کافی‌ست آن را در <code>Settings → Social preview → Edit → Upload an image</code> بارگذاری کنید.
</details>

---

<div align="center">

<p>
  <a href="https://github.com/poryarastegar813-boop/sona-music/releases/latest">دانلود آخرین نسخه</a> ·
  <a href="CHANGELOG.md">تاریخچه‌ی تغییرات</a> ·
  <a href="CONTRIBUTING.md">راهنمای مشارکت</a> ·
  <a href="SECURITY.md">امنیت</a> ·
  <a href="LICENSE">مجوز MIT</a>
</p>

<br />

<sub>با وسواس در طراحی شیشه‌ای و مهندسی صدا — <strong>سُنا · Sona v3.1.0</strong></sub><br />
<sub>اگر سُنا را دوست داشتید، با دادن یک ⭐️ از پروژه‌ی متن‌باز حمایت کنید.</sub>

</div>
