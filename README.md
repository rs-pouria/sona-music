<div align="center">

<img src="assets/icon_512.png" width="88" alt="لوگوی سُنا" />

# سُنا · Sona

### موزیک‌پلیر متن‌باز اندروید با معماری اپتیکال `Liquid Glass` و `Soft Opal`

<p>
  <strong>فارسی</strong> · <a href="README.en.md">English</a> · <a href="CHANGELOG.md">تاریخچه‌ی تغییرات</a>
</p>

<p>
  <a href="https://github.com/poryarastegar813-boop/sona-music/releases/latest">
    <img src="https://img.shields.io/badge/دانلود_APK-v3.1.1-FFFFFF?style=for-the-badge&logo=android&logoColor=000000" alt="Download Sona APK" />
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

<img src="docs/screenshots/hero_banner.png" alt="نمای کلی موزیک‌پلیر سُنا" width="100%" />

</div>

<br />

> **سُنا (`Sona`)** یک موزیک‌پلیر آفلاین‌محور و متن‌باز برای اندروید است که با **Flutter** در لایه‌ی رندر و **Kotlin** در لایه‌ی بومی سیستم توسعه داده شده. هدف طراحی پروژه، ترکیب **شیشه‌کاری اپتیکال چندلایه**، **فیزیک حرکت نرم و قابل کنترل** و **پخش پایدار بومی** در یک تجربه‌ی دوزبانه و بدون شلوغی است.

---

## فهرست تخصصی

1. [سیستم اپتیکال شیشه و شیدر GPU](#۱-سیستم-اپتیکال-شیشه-و-شیدر-gpu)
2. [سیستم تم‌های جوی و استخراج رنگ HSV](#۲-سیستم-تم‌های-جوی-و-استخراج-رنگ-hsv)
3. [موتور پخش بومی، سرویس اعلان و ویجت](#۳-موتور-پخش-بومی-سرویس-اعلان-و-ویجت)
4. [نمایه‌سازی هوشمند کتابخانه و پروفایل صوتی](#۴-نمایه‌سازی-هوشمند-کتابخانه-و-پروفایل-صوتی)
5. [هندسه‌ی اکتشاف مداری و فیزیک تعامل](#۵-هندسه‌ی-اکتشاف-مداری-و-فیزیک-تعامل)
6. [موتور متن همگام (Synced Lyrics)](#۶-موتور-متن-همگام-synced-lyrics)
7. [معماری دوزبانه‌ی RTL / LTR](#۷-معماری-دوزبانه‌ی-rtl--ltr)
8. [بودجه‌ی رندر، چرخه‌ی حیات و کارایی](#۸-بودجه‌ی-رندر-چرخه‌ی-حیات-و-کارایی)
9. [معماری ارتباطی، ساختار پروژه و نصب](#۹-معماری-ارتباطی-ساختار-پروژه-و-نصب)

---

## ۱. سیستم اپتیکال شیشه و شیدر GPU

لایه‌ی نمایش در [glass_widgets.dart](lib/theme/glass_widgets.dart) بر پایه‌ی دو مکانیزم مکمل ساخته شده است: یک **شیدر تک‌پاس GLSL** برای نورپردازی پس‌زمینه و یک **نقاش لبه‌ی اپتیکال (`OpticalGlassRimPainter`)** برای کارت‌ها و عناصر تعاملی.

<p align="center">
  <img src="docs/promo/glass_modes.png" alt="سه متریال اپتیکال سُنا: Liquid Prism، Hybrid Glass و Soft Opal" width="100%" />
</p>

### مشخصات شیدر [`shaders/liquid_glass.frag`](shaders/liquid_glass.frag)
- **ورودی‌ها (`uniforms`):** معکوس ابعاد بافت (`uInvSize`)، موقعیت از‌پیش‌محاسبه‌شده‌ی حوضچه‌های نور (`uPoolA`, `uPoolB`)، فازهای موج (`uCausticPhase`, `uCausticWave2`)، رنگ اصلی و ثانویه (`uPrimary`, `uSecondary`)، شدت جلوه (`uStrength`) و ضریب متریال (`uMode`: مقدار `0.0` برای Soft، `0.5` برای Hybrid و `1.0` برای Liquid).
- **رندر خارج از صفحه با بافر ناهم‌زمان (`max 420px`):** شیدر در یک `ui.PictureRecorder` سبک و ناهم‌زمان (`picture.toImage`) روی بافت کم‌حجم اجرا و با فیلتر سخت‌افزاری `FilterQuality.medium` (Bilinear) روی کل صفحه مقیاس‌دهی می‌شود تا بدون کوچک‌ترین افت کیفیت، هزینه‌ی Fill-rate روی GPUهای میان‌رده و اقتصادی بیش از ۵ تا ۱۰ برابر کاهش یابد.
- **حذف `sqrt` و `sin` پرهزینه در سطح پیکسل:** محاسبه‌ی فازها روی CPU (یک‌بار در هر فریم)، افت نور با فاصله‌ی مربعی `dot(d, d)` به‌جای `length()`، شاخه‌بندی یکنواخت بر اساس `uMode` و جایگزینی `sin` noise با هش جبری `fastHash` (پایدار در دقت `mediump` روی Mali/Adreno/PowerVR).
- **کائوستیک‌های نوری و ضد‌بندینگ OLED:** ترکیب دو موج سینوسی غیرهم‌فاز (`w1`, `w2`) با `BlendMode.screen` (سقف `alpha ≤ 0.34`)، پاشندگی کروماتیک `RGB` تا `disp = 0.032` در حالت لیکوئید و ریزدانه‌ی ضد‌بندینگ `fastHash`.
- **چرخش بدون تخصیص ویجت (`~30fps` پس‌زمینه‌ی نرم):** رسم لایه‌ی کش‌شده با `_LiquidImagePainter` ثابت و یک شیء `Paint` مشترک؛ درنتیجه UI و اسکرول روی نمایشگرهای `60/120Hz` آزاد می‌مانند.

### مقایسه‌ی سه پروفایل متریال (`GlassMaterialStyle`)

| پروفایل | معماری لبه‌ و بازتاب | عمق گرادیان داخلی | رفتار بصری |
| :--- | :--- | :--- | :--- |
| **`Liquid Prism`** | حاشیه‌ی منشوری ۵تایی (`1.15px`) + قوس منیسک نوری بالایی + درخشش داخلی پایین | شفاف‌تر (`0.32–0.52`) | حس شیشه‌ی کریستالی براق و باکنتراست |
| **`Hybrid Glass`** | حاشیه‌ی ۴تایی (`0.95px`) + بازتاب ملایم بالا (`0.85px`) | متعادل (`0.42–0.60`) | توازن بهینه‌ی خوانایی متن و عمق نوری |
| **`Soft Opal`** | هاله‌ی محو گوسی (`blur: 2.2`) + خط مویی مرواریدی (`0.75px`) | مخملی و روشن‌تر (`0.48–0.66`) | سطح نرم و آرام بدون هیچ لبه‌ی تیز |

---

## ۲. سیستم تم‌های جوی و استخراج رنگ HSV

پس‌زمینه‌ی برنامه توسط `WallpaperGlassStage` در یک `RepaintBoundary` ایزوله رندر می‌شود و ۶ تم بهینه‌شده (`900×1950` در `assets/wallpapers/`) را در اختیار کاربر می‌گذارد.

<p align="center">
  <img src="docs/promo/wallpapers_showcase.png" alt="گالری ۶ تم جوی و رنگ‌بندی هر تم" width="100%" />
</p>

- **تطبیق رنگی خودکار با کاور:** در [MainActivity.kt](android/app/src/main/kotlin/com/sona/music/MainActivity.kt)، پیکسل‌های کاور نمونه‌برداری شده و در فضای **HSV** با کلمپ اشباع (`0.42..0.78`) و روشنایی (`0.48..0.72`)، یک جفت رنگ `primary / secondary` استخراج می‌شود تا کنتراست متن سفید و درخشش هاله‌ها در تمام سبک‌های آلبوم حفظ شود.
- **لایه هم‌آهنگی (`Ambient Glaze`):** رنگ استخراج‌شده با یک گرادیان عمودی تیره‌شده روی پس‌زمینه‌ی انتخابی ترکیب می‌شود تا کاور، داک، مینی‌پلیر و اعلان همگی یک زبان رنگی واحد داشته باشند.

---

## ۳. موتور پخش بومی، سرویس اعلان و ویجت

پخش صدا و یکپارچگی با سیستم‌عامل به‌طور کامل در لایه‌ی بومی **Kotlin** مدیریت می‌شود و از طریق دو کانال `com.sona.music/engine` (`MethodChannel`) و `com.sona.music/events` (`EventChannel`) با رابط Flutter همگام است.

- **موتور پخش (`MediaPlayer`):** مدیریت کامل `AudioFocusRequest` (`AUDIOFOCUS_GAIN` / `USAGE_MEDIA`)، پخش فایل‌های محلی با `content://` یا مسیر مستقیم، جابه‌جایی زمانی دقیق (`seekTo`)، گزارش پیشرفت دوره‌ای هر `350ms` و کنترل ریموت از هدفون/بلوتوث.
- **سرویس پخش پس‌زمینه و `MediaSession` ([SonaPlaybackService.kt](android/app/src/main/kotlin/com/sona/music/SonaPlaybackService.kt)):**
  - اجرای `ForegroundService` از نوع `mediaPlayback` با آیکون تک‌رنگ مونوکروم نوار وضعیت (`ic_sona_stat.xml`).
  - **رنگ‌بندی مخملی اعلان (`tuneAmbientBackgroundColor`):** کالیبراسیون رنگ کاور در فضای `HSV` روی بازه‌ی `S: 0.38..0.62` و `V: 0.22..0.36` تا متن و دکمه‌های سفید همیشه خوانا و عمیق دیده شوند.
  - **تولید کاور قاب‌دار (`buildStyledArtwork`):** ساخت تصویر `512×512` با گوشه‌های گرد (`48px`)، وینیت پایین و لبه‌ی نوری نرم روی ترد پس‌زمینه‌ی `ioExecutor`.
- **ویجت صفحه اصلی ([SonaWidgetProvider.kt](android/app/src/main/kotlin/com/sona/music/SonaWidgetProvider.kt)):** ویجت شیشه‌ای `4×1` با دکمه‌های `PendingIntent` تغییرناپذیر (`FLAG_IMMUTABLE`) برای پخش/توقف، قبلی و بعدی.
- **پروفایل‌های اکولایزر:** ۴ پریست پنج‌بانده (`Studio Glass`، `Deep Bass`، `Vocal Clarity`، `Night Ambient`) همراه با رسم منحنی `Cubic Bezier` زنده در تنظیمات *(در نسخه‌ی فعلی به‌صورت پروفایل بصری و ذخیره‌سازی انتخاب کاربر پیاده‌سازی شده است)*.

---

## ۴. نمایه‌سازی هوشمند کتابخانه و پروفایل صوتی

<p align="center">
  <img src="docs/promo/features_editorial.png" alt="معرفی بخش‌های کلیدی سُنا: کشف مداری، کتابخانه و اعلان مخملی" width="100%" />
</p>

- **اسکن چندحجمی و پوشش کامل پوشه‌ها:** ترکیب پرس‌وجوی `MediaStore.Audio.Media`، `MediaStore.Files` و پیمایش مستقیم پوشه‌های صوتی در تمام حجم‌های حافظه (`internal` / `SD`).
- **فرمت‌های پشتیبانی‌شده:** `mp3` · `m4a` · `aac` · `flac` · `wav` · `ogg` · `opus` · `wma` · `amr` · `m4b` · `aiff` · `alac` با فیلتر خودکار صداهای سیستمی (`/ringtones/`، `/notifications/`، `/alarms/`، `/call_rec/` و ...).
- **تشخیص هوشمند متادیتا:** خواندن تگ‌های `ID3` و در صورت خالی بودن، پارس نام فایل (پاک‌سازی پسوندهایی مانند `[320]`, `(Official Audio)` و تفکیک `Artist - Title`) و دسته‌بندی خودکار سبک.
- **پیشگیری بی‌صدا از تکرار:** تولید اثرانگشت ترکیبی از **`SHA-256`** (اندازه‌ی فایل + ۱۶ کیلوبایت نخست) و امضای متادیتا (`normalized_artist|normalized_title|duration_bucket_3s` با نرمال‌سازی حروف عربی/فارسی `ي/ك` و حذف نیم‌فاصله/اعراب).
- **ساختار کتابخانه ([library_screen.dart](lib/screens/library_screen.dart)):** ۵ نمای مجزا (**آهنگ‌ها**، **خوانندگان**، **آلبوم‌ها**، **سبک‌ها** و **پلی‌لیست‌ها**)، جستجوی لحظه‌ای چندفیلدی، ساخت پلی‌لیست شخصی، و ژست‌های سوایپ روی ردیف‌ها برای علاقه‌مندی یا صف پخش بعدی.

---

## ۵. هندسه‌ی اکتشاف مداری و فیزیک تعامل

- **منحنی مداری در [orbital_similar_screen.dart](lib/screens/orbital_similar_screen.dart):** دیسک‌های آلبوم روی یک منحنی `Quadratic Bezier` پارامتری (`t ∈ [-0.18..1.18]`) با نقاط کنترل آینه‌شونده در `RTL` و `LTR` چیده می‌شوند.
- **کنترل پیوسته و انیمیشن کلیددار:** هر دیسک با `ValueKey('orbit_disc_${track.id}')` هویت پایدار دارد؛ با ضربه یا سوایپ عمودی (`|Δy| > 40` یا سرعت `> 380px/s`)، موقعیت (`440ms`، `easeOutCubic`)، مقیاس (`420ms`، `easeOutBack`) و شفافیت (`300ms`) به‌صورت هم‌زمان انیمیشن می‌گیرند و پنل اطلاعات با `AnimatedSwitcher` جایگزین می‌شود.
- **پخش‌کننده‌ی اصلی ([now_playing_screen.dart](lib/screens/now_playing_screen.dart)):** حلقه‌ی پیشرفت مداری تعاملی (قابل Scrub با لمس دور دایره)، چرخش نرم کاور هنگام پخش، سوایپ افقی برای تغییر آهنگ، کشیدن به پایین برای بستن (`Drag-to-Dismiss`)، صف پخش قابل جابه‌جایی (`ReorderableListView`) و تایمر خواب (`15 / 30 / 45 / 60` دقیقه).
- **فیزیک نیمه‌ژله‌ای (`IosPressScale`):** فشرده‌سازی و جهش غیرهمسان روی محورهای `X/Y` با تابع میرای `sin(3πt) · e^(-6.4t)` که شدت آن به‌صورت زنده با اسلایدر **حالت نیمه ژله‌ای** در تنظیمات قابل کنترل است.
- **داک شناور (`FloatingGlassDock`):** تراز ریاضی دقیق کپسول لغزان روی ۵ اسلات هم‌عرض (`widthFactor: 0.20`) با آینه‌سازی کامل در `RTL` و `LTR`.

---

## ۶. موتور متن همگام (Synced Lyrics)

- **دریافت آنلاین از `LRCLIB`:** جستجوی هوشمند در لایه‌ی بومی با عنوان، خواننده و مدت‌زمان آهنگ، بدون نیاز به کلید API یا ردیابی کاربر.
- **پارسر زمان‌بندی `LRC`:** نگاشت هر خط به مدل `LyricLine(text, timeMs?)` با پشتیبانی از متن‌های زمان‌دار و ساده.
- **تجربه‌ی خواندن:** محوشدگی نرم لبه‌های بالا و پایین با `ShaderMask`، اسکرول خودکار خط فعال به مرکز، توقف هوشمند اسکرول خودکار هنگام لمس کاربر (ازسرگیری پس از ۳ ثانیه) و **پرش زمانی دقیق با لمس روی هر خط**.

---

## ۷. معماری دوزبانه‌ی RTL / LTR

<p align="center">
  <img src="docs/promo/bilingual_showcase.png" alt="معماری دوزبانه‌ی فارسی RTL و انگلیسی LTR" width="100%" />
</p>

- **دیکشنری مرکزی ([app_strings.dart](lib/l10n/app_strings.dart)):** جداسازی کامل جداول ترجمه‌ی فارسی و انگلیسی همراه با نگاشت هوشمند سبک‌های موسیقی.
- **آینه‌سازی کامل رابط:** تغییر هم‌زمان `Directionality`، جهت آیکون‌های پیمایش/پرش، منحنی مداری و کپسول لغزان داک هنگام جابه‌جایی زبان از داخل **تنظیمات**.
- **تایپوگرافی دقیق:** فونت توکار **`Vazirmatn`** (۵ وزن از `Light` تا `Bold`)، ارقام هم‌عرض (`FontFeature.tabularFigures()`) برای تایمرها و زمان آهنگ، و قابلیت فعال/غیرفعال‌کردن ارقام فارسی (`۱۲۳`).
- **صفحه‌ی خانه مینیمال ([home_screen.dart](lib/screens/home_screen.dart)):** پیام خوشامدگویی هوشمند بر اساس ساعت روز (*صبح بخیر / عصر بخیر / شب بخیر*)، پیشنهاد روزانه، انتخابگر سریع تم، پلی‌لیست‌های خودکار با موزاییک `2×2` و دسترسی سریع به آثار جدید.

---

## ۸. بودجه‌ی رندر، چرخه‌ی حیات و کارایی

| تکنیک مهندسی | محل پیاده‌سازی | هدف فنی |
| :--- | :--- | :--- |
| **محدودسازی `BackdropFilter`** | [glass_widgets.dart](lib/theme/glass_widgets.dart) | بلور زنده فقط روی داک و مینی‌پلیر داخل `RepaintBoundary` با سقف `sigma ∈ [6, 14]`؛ صفر بلور درون لیست‌ها و حلقه‌ها |
| **پیش‌بارگذاری تنبل (`Lazy Precache`)** | [main.dart](lib/main.dart) | دیکود فقط پس‌زمینه و کاور فعال در فریم اول و گرم‌کردن سایر تم‌ها در زمان بیکاری پس از `2.6s` |
| **مدیریت تیکرهای پس‌زمینه** | [main.dart](lib/main.dart) · [glass_widgets.dart](lib/theme/glass_widgets.dart) | ترکیب `TickerMode` و `SonaGlassConfig.isForeground` برای توقف آنی شیدر، اکولایزر و چرخش وینیل خارج از فورگراند |
| **انتقال سبک و ذخیره‌سازی `Debounced`** | [main.dart](lib/main.dart) · [app_controller.dart](lib/state/app_controller.dart) | جابه‌جایی تب‌ها با `FadeTransition` (`190ms`)، به تعویق انداختن اسکن اولیه (`1.8s`) و ذخیره‌ی تنظیمات با تأخیر `220ms` |
| **حفاظت حافظه و خروج غیراستاپ** | [MainActivity.kt](android/app/src/main/kotlin/com/sona/music/MainActivity.kt) | نگهداری `WeakReference<MainActivity>`، گارد `isAlive` و آزادسازی ناهم‌زمان `MediaPlayer` و `AudioFocus` در `onDestroy()` |

---

## ۹. معماری ارتباطی، ساختار پروژه و نصب

```mermaid
flowchart LR
    UI["Flutter UI Layer<br/>Liquid · Hybrid · Soft Opal<br/>GLSL Shader + Orbital Engine"] <-->|MethodChannel / EventChannel| BRIDGE["NativeAudioBridge<br/>com.sona.music/*"]
    BRIDGE <--> CORE["MainActivity.kt<br/>MediaPlayer · MediaStore · HSV · LRCLIB"]
    CORE --> SVC["SonaPlaybackService.kt<br/>Foreground mediaPlayback<br/>Velvety Notification Artwork"]
    CORE --> WID["SonaWidgetProvider.kt<br/>4×1 Glass AppWidget"]
    CORE --> FS[("Device Storage<br/>Multi-Volume Audio + Covers")]
```

<details>
<summary><strong>ساختار فایل‌های پروژه</strong></summary>

```text
sona-music/
├── android/app/src/main/
│   ├── kotlin/com/sona/music/
│   │   ├── MainActivity.kt          # موتور پخش، اسکنر MediaStore، هش SHA-256، پالت HSV و LRCLIB
│   │   ├── SonaPlaybackService.kt   # سرویس اعلان پس‌زمینه و تولید کاور گرد قاب‌دار
│   │   └── SonaWidgetProvider.kt    # ویجت شیشه‌ای صفحه اصلی 4×1
│   └── res/drawable/ic_sona_stat.xml
├── assets/
│   ├── fonts/                       # Vazirmatn (Light..Bold)
│   ├── wallpapers/                  # ۶ تم کیهانی بهینه‌شده (900×1950)
│   ├── covers/ & audio/             # منابع نمونه برای اجرا روی وب و پیش‌نمایش
│   └── icon_512.png
├── shaders/
│   └── liquid_glass.frag            # شیدر تک‌پاس GLSL سه‌حالته
├── lib/
│   ├── l10n/app_strings.dart        # دیکشنری دوزبانه RTL/LTR
│   ├── models/music_models.dart     # مدل‌های Track, WallpaperTheme, GlassMaterialStyle, LyricLine
│   ├── screens/                     # Home, Library, NowPlaying, OrbitalSimilar, Settings
│   ├── services/native_bridge.dart  # رابط کانال‌های بومی اندروید
│   ├── state/app_controller.dart    # مدیریت وضعیت و ذخیره‌سازی تنظیمات
│   └── theme/glass_widgets.dart     # OpticalGlassRimPainter, GlassCard, IosPressScale, Dock
├── docs/
│   ├── promo/                       # پوسترهای تبلیغاتی استودیویی و کاور Open Graph
│   └── screenshots/                 # بنر اصلی و ۱۰ اسکرین‌شات خام
└── test/widget_test.dart            # تست‌های خودکار ویجت و زبان
```
</details>

<details>
<summary><strong>گالری اسکرین‌شات‌های خام (۱۰ نما)</strong></summary>

<br />

| پخش‌کننده (Liquid) | پخش‌کننده (Soft Opal) | متن همگام (Hybrid) | مشابه مداری |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/01_player_fa.png" width="195" alt="پخش‌کننده لیکوئید" /> | <img src="docs/screenshots/02_player_aurora_fa.png" width="195" alt="پخش‌کننده نرم مخملی" /> | <img src="docs/screenshots/03_lyrics_online_fa.png" width="195" alt="متن همگام" /> | <img src="docs/screenshots/04_orbital_similar_fa.png" width="195" alt="مشابه مداری" /> |

| خانه مینیمال | کتابخانه (آهنگ‌ها) | کتابخانه (آلبوم‌ها) | تنظیمات |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/05_home_fa.png" width="195" alt="خانه" /> | <img src="docs/screenshots/06_library_tracks_fa.png" width="195" alt="کتابخانه" /> | <img src="docs/screenshots/07_library_albums_fa.png" width="195" alt="آلبوم‌ها" /> | <img src="docs/screenshots/08_smart_guard_fa.png" width="195" alt="تنظیمات" /> |

| پیش‌نمایش اعلان مخملی و اکولایزر | نسخه‌ی انگلیسی (LTR) |
| :---: | :---: |
| <img src="docs/screenshots/09_widget_settings_fa.png" width="230" alt="اعلان و اکولایزر" /> | <img src="docs/screenshots/10_player_en.png" width="230" alt="English Player" /> |

</details>

### دریافت فایل نصبی و تأیید اصالت

آخرین نسخه‌ی امضاشده (**APK Signature Scheme v2**) همیشه از صفحه‌ی **[Releases](https://github.com/poryarastegar813-boop/sona-music/releases/latest)** در دسترس است:

- فایل نصبی: **[`Sona-v3.1.1-signed.apk`](https://github.com/poryarastegar813-boop/sona-music/releases/download/v3.1.1/Sona-v3.1.1-signed.apk)**
- چک‌سام رسمی: **[`SHA256SUMS.txt`](https://github.com/poryarastegar813-boop/sona-music/releases/download/v3.1.1/SHA256SUMS.txt)**

```text
120817fa530cce4db227d60c0934cb4800853cde1208f1883552f1c989068d83  Sona-v3.1.1-signed.apk
```

```bash
sha256sum -c SHA256SUMS.txt
```

### ساخت از روی سورس‌کد و مجوزها

```bash
git clone https://github.com/poryarastegar813-boop/sona-music.git
cd sona-music
flutter pub get
flutter analyze --no-fatal-infos
flutter test
flutter build apk --release
```

| مجوز اندروید | کاربرد فنی |
| :--- | :--- |
| `READ_MEDIA_AUDIO` / `READ_EXTERNAL_STORAGE` | دسترسی خواندنی برای اسکن و پخش فایل‌های صوتی دستگاه |
| `POST_NOTIFICATIONS` | نمایش کنترل‌های پخش و کاور در نوار اعلان و صفحه‌ی قفل (اندروید ۱۳+) |
| `FOREGROUND_SERVICE_MEDIA_PLAYBACK` | پایداری پخش در پس‌زمینه و مدیریت توسط سیستم |
| `INTERNET` | فقط برای دریافت متن همگام آهنگ از سرویس آزاد **LRCLIB** |
| `WAKE_LOCK` | حفظ پیوستگی پخش هنگام خاموش‌شدن نمایشگر |

---

<div align="center">

<p>
  <a href="https://github.com/poryarastegar813-boop/sona-music/releases/latest">آخرین نسخه</a> ·
  <a href="CHANGELOG.md">تاریخچه‌ی تغییرات</a> ·
  <a href="CONTRIBUTING.md">راهنمای مشارکت</a> ·
  <a href="SECURITY.md">سیاست امنیت</a> ·
  <a href="LICENSE">مجوز MIT</a>
</p>

<sub>کاور شبکه‌های اجتماعی (<code>1280×640</code>): <a href="docs/promo/social_preview.png"><code>docs/promo/social_preview.png</code></a></sub><br />
<sub><strong>سُنا · Sona</strong> — معماری اپتیکال و مهندسی صدا برای اندروید</sub>

</div>
