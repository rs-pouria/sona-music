<div align="center">

<img src="assets/icon_512.png" width="108" alt="لوگوی سُنا" />

# سُنا | Sona

**موزیک‌پلیر شیشه‌ای، هوشمند و دوزبانه اندروید**

طراحی‌شده با زبان بصری **Glassmorphism** واقعی، هاله‌ی رنگی پویای هم‌رنگ با کاور هر آهنگ (**Adaptive Ambient Aurora**)، موتور بومی کشف خودکار و سپر جلوگیری از تکرار، ویجت شیشه‌ای صفحه اصلی، کنترل پخش در نوتیفیکیشن و دریافت آنلاین متن آهنگ.

<p>
  <a href="https://github.com/poryarastegar813-boop/sona-music/releases/download/v1.1.0/Sona-v1.1.0-signed.apk">
    <img src="https://img.shields.io/badge/دانلود_APK_امضاشده-v1.1.0-6C63FF?style=for-the-badge&logo=android&logoColor=white" alt="Download APK" />
  </a>
  <img src="https://img.shields.io/badge/Android-7.0_→_16-2CE3B5?style=for-the-badge&logo=android&logoColor=white" alt="Android 7-16" />
  <img src="https://img.shields.io/badge/زبان-فارسی_RTL_%7C_English_LTR-9BE6FF?style=for-the-badge" alt="Bilingual FA/EN" />
  <img src="https://img.shields.io/badge/Flutter_3.50-Kotlin_Engine-7B3FE4?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter & Kotlin" />
</p>

<br />

<img src="docs/screenshots/hero_banner.png" alt="پیش‌نمایش اپلیکیشن سُنا" width="100%" />

</div>

---

## معرفی سُنا (Sona)

**سُنا** یک موزیک‌پلیر نسل جدید برای اندروید است که علاوه بر زیبایی بصری سطح پرچم‌دار (الهام‌گرفته از برترین طراحی‌های شیشه‌ای Dribbble)، کتابخانه‌ی موسیقی گوشی شما را به‌صورت کاملاً هوشمند مدیریت می‌کند.

تمام عناصر رابط کاربری — از حلقه‌ی شیشه‌ای مداری پخش‌کننده تا مینی‌پلیر شناور و داک کپسولی — با فیلتر مات‌شدگی واقعی (`BackdropFilter`) و رنگ‌پردازی خودکار بر اساس کاور هر اثر رندر می‌شوند.

---

## ویژگی‌های کلیدی

| بخش | قابلیت‌های پیاده‌سازی‌شده |
| :--- | :--- |
| **پخش‌کننده شیشه‌ای مداری** | حلقه‌ی مات شیشه‌ای (`Orbital Glass Ring`) با چرخش نرم کاور، نوار پیشرفت منحنی لمسی، نمایش دیسک‌های آهنگ قبلی/بعدی در لبه‌ها و تغییر رنگ خودکار پس‌زمینه |
| **دریافت آنلاین متن آهنگ** | اتصال مستقیم به سرویس آزاد **LRCLIB** برای دانلود متن همگام‌شده و نمایش در پنل شیشه‌ای با هایلایت خط در حال پخش (همراه با کش آفلاین) |
| **ویجت شیشه‌ای صفحه اصلی** | ویجت بومی `AppWidget` اندروید (`4×1`) با طراحی شیشه‌ای تیره، نمایش کاور آلبوم و دکمه‌های قبلی، پخش/مکث و بعدی |
| **نوتیفیکیشن کنترل پخش** | نوتیفیکیشن دائمی `MediaStyle` در اندروید با تصویر کاور و کنترل کامل پخش در پس‌زمینه و لاک‌اسکرین |
| **شناسایی خودکار آهنگ جدید** | پایش لحظه‌ای حافظه گوشی با `ContentObserver` روی `MediaStore.Audio.Media` و اضافه‌کردن خودکار آهنگ‌های جدید بدون نیاز به رفرش دستی |
| **سپر جلوگیری از تکرار** | فیلتر دولایه با **هش جزئی `SHA-256`** محتوا + **امضای متادیتای نرمال‌شده** (خواننده + نام اثر + بازه زمان، با حذف نیم‌فاصله/اعراب و یکسان‌سازی `ی/ي` و `ک/ك`) همراه با گزارش کامل مسدودشده‌ها |
| **تشخیص تگ و استخراج کاور** | استخراج واقعی نام خواننده، آهنگ، آلبوم، سبک و تصویر کاور توکار با `MediaMetadataRetriever` + الگوریتم هوشمند خواندن نام فایل در صورت نبود تگ |
| **دسته‌بندی و پلی‌لیست هوشمند** | گروه‌بندی خودکار بر اساس **خواننده، آلبوم و سبک** + ساخت پویای پلی‌لیست‌های **تازه‌اضافه‌شده‌ها**، **میکس روزانه سُنا**، **پرپخش‌ترین‌ها** و **علاقه‌مندی‌ها** |
| **کشف مداری (`مشابه`)** | نمای منحنی نورانی با دیسک‌های شناور برای کشف آثار هم‌سبک همراه با درصد تطابق |
| **دوزبانه واقعی (FA / EN)** | تغییر آنی بین **فارسی (RTL + فونت Vazirmatn + اعداد فارسی)** و **انگلیسی (LTR)** بدون نیاز به ری‌استارت برنامه |
| **اکولایزر ۵ بانده بصری** | ۴ پریست صوتی (`شیشه‌ای استودیویی`، `باس عمیق`، `شفافیت صدا`، `امبینت شبانه`) + اسلایدر تنظیم شدت مات‌شدگی شیشه‌ای و درخشش هاله |

---

## گالری تصاویر (نسخه‌ی v1.1.0)

### پخش‌کننده مداری، متن آنلاین و کشف مشابه

| پخش‌کننده اصلی (هاله بنفش) | تغییر خودکار رنگ (هاله نیلی) | دریافت آنلاین متن آهنگ | کشف مداری (`مشابه`) |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/01_player_fa.png" width="210" alt="پخش‌کننده اصلی" /> | <img src="docs/screenshots/02_player_aurora_fa.png" width="210" alt="پخش‌کننده هاله نیلی" /> | <img src="docs/screenshots/03_lyrics_online_fa.png" width="210" alt="متن آنلاین آهنگ" /> | <img src="docs/screenshots/04_orbital_similar_fa.png" width="210" alt="کشف مداری" /> |

### خانه، کتابخانه هوشمند، سپر ضدتکرار و ویجت صفحه اصلی

| صفحه خانه و میکس روزانه | کتابخانه هوشمند (آهنگ‌ها) | نمای آلبوم‌های شیشه‌ای | سپر هوشمند سُنا |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/05_home_fa.png" width="210" alt="خانه" /> | <img src="docs/screenshots/06_library_tracks_fa.png" width="210" alt="کتابخانه آهنگ‌ها" /> | <img src="docs/screenshots/07_library_albums_fa.png" width="210" alt="آلبوم‌ها" /> | <img src="docs/screenshots/08_smart_guard_fa.png" width="210" alt="سپر هوشمند" /> |

### ویجت صفحه اصلی و پشتیبانی کامل انگلیسی (LTR)

| پیش‌نمایش ویجت و نوتیفیکیشن | حالت انگلیسی (LTR) |
| :---: | :---: |
| <img src="docs/screenshots/09_widget_settings_fa.png" width="260" alt="ویجت و تنظیمات" /> | <img src="docs/screenshots/10_player_en.png" width="260" alt="نسخه انگلیسی" /> |

---

## نصب سریع (APK رسمی و امضاشده)

1. فایل امضاشده **[`Sona-v1.1.0-signed.apk`](https://github.com/poryarastegar813-boop/sona-music/releases/download/v1.1.0/Sona-v1.1.0-signed.apk)** و فایل چک‌سام **[`SHA256SUMS.txt`](https://github.com/poryarastegar813-boop/sona-music/releases/download/v1.1.0/SHA256SUMS.txt)** را مستقیماً از بخش **[Releases (`v1.1.0`)](https://github.com/poryarastegar813-boop/sona-music/releases/tag/v1.1.0)** دانلود کنید.
2. روی فایل APK بزنید و مجوز نصب برنامه (`Install unknown apps`) را در صورت نیاز فعال کنید.
3. پس از ورود به برنامه، از تب **پایش (آیکون سپر)** دکمه‌ی **«اسکن عمیق حافظه»** را لمس کرده و مجوز دسترسی به فایل‌های صوتی را تأیید کنید.
4. برای اضافه‌کردن ویجت، انگشت خود را روی صفحه اصلی گوشی نگه دارید، وارد بخش **Widgets** شوید و **Sona Player** را روی صفحه بکشید.

> [!NOTE]
> این فایل با کلید اختصاصی `release` امضا شده است (تأییدشده با `apksigner` از طریق APK Signature Scheme v2). کلید خصوصی امضا خارج از مخزن نگهداری می‌شود و در گیت‌هاب آپلود نشده است.

---

## معماری فنی

```text
sona-music/
├── android/app/src/main/kotlin/com/sona/music/
│   ├── MainActivity.kt           # موتور بومی MediaStore، استخراج کاور، SHA-256، LRCLIB، Notification و MediaPlayer
│   └── SonaWidgetProvider.kt     # ویجت صفحه اصلی اندروید (AppWidget) و گیرنده اکشن‌های پخش
├── android/app/src/main/res/
│   ├── layout/sona_widget.xml    # رابط شیشه‌ای ویجت 4×1
│   ├── drawable/                 # پس‌زمینه‌ی شیشه‌ای و آیکون‌های وکتور کنترل پخش
│   └── xml/sona_widget_info.xml  # پیکربندی ویجت
├── lib/
│   ├── l10n/app_strings.dart     # دیکشنری کامل فارسی (RTL) و انگلیسی (LTR) + فرمت اعداد فارسی
│   ├── models/music_models.dart  # مدل‌های داده آهنگ، پلی‌لیست، فایل تکراری و اکولایزر
│   ├── state/app_controller.dart # مدیریت وضعیت مرکزی، همگام‌سازی ویجت و نوتیفیکیشن
│   ├── services/native_bridge.dart # ارتباط تایپ‌شده MethodChannel / EventChannel
│   ├── theme/glass_widgets.dart  # کامپوننت‌های GlassCard، AmbientAurora، داک کپسولی و مینی‌پلیر
│   └── screens/                  # ۵ صفحه اصلی (خانه، کتابخانه، پخش‌کننده مداری، مشابه، سپر هوشمند)
└── docs/screenshots/             # بنر و ۱۰ شات تمام‌صفحه رسمی
```

### ساخت از روی سورس‌کد

```bash
git clone https://github.com/poryarastegar813-boop/sona-music.git
cd sona-music
flutter pub get
flutter build apk --release
```

---

## مجوزها (Permissions)

- `READ_MEDIA_AUDIO` / `READ_EXTERNAL_STORAGE`: شناسایی و پخش آهنگ‌های ذخیره‌شده روی گوشی
- `INTERNET`: فقط برای دریافت آنلاین متن آهنگ از سرویس آزاد **LRCLIB** در زمان لمس دکمه `دریافت آنلاین`
- `POST_NOTIFICATIONS`: نمایش نوتیفیکیشن کنترل پخش در اندروید ۱۳ به بالا
- `WAKE_LOCK`: حفظ پایداری پخش صدا هنگام خاموش‌شدن صفحه‌نمایش

---

<div align="center">

ساخته‌شده با ❤️ و وسواس بالا در طراحی و مهندسی صدا — **سُنا (Sona v1.1.0)**

</div>
