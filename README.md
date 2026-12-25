<div align="center">

<img src="assets/icon_512.png" width="108" alt="لوگوی سُنا" />

# سُنا | Sona

**موزیک‌پلیر شیشه‌ای، هوشمند و دوزبانه اندروید**

طراحی‌شده با زبان بصری **Glassmorphism** واقعی، هاله‌ی رنگی پویای هم‌رنگ با کاور هر آهنگ (**Adaptive Ambient Aurora**)، موتور بومی کشف خودکار و سپر جلوگیری از تکرار، ویجت شیشه‌ای صفحه اصلی، کنترل پخش در نوتیفیکیشن و دریافت آنلاین متن آهنگ.

<p>
  <a href="https://github.com/poryarastegar813-boop/sona-music/releases/download/v2.0.0/Sona-v2.0.0-signed.apk">
    <img src="https://img.shields.io/badge/دانلود_APK_امضاشده-v2.0.0-6C63FF?style=for-the-badge&logo=android&logoColor=white" alt="Download APK" />
  </a>
  <img src="https://img.shields.io/badge/HyperOS_3+-Android_7→17-2CE3B5?style=for-the-badge&logo=android&logoColor=white" alt="HyperOS 3+ & Android 7-17" />
  <img src="https://img.shields.io/badge/زبان-فارسی_RTL_%7C_English_LTR-9BE6FF?style=for-the-badge" alt="Bilingual FA/EN" />
  <img src="https://img.shields.io/badge/Flutter_3.50-Kotlin_Engine-7B3FE4?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter & Kotlin" />
</p>

<br />

<img src="docs/screenshots/hero_banner.png" alt="پیش‌نمایش اپلیکیشن سُنا" width="100%" />

</div>

---

## معرفی سُنا (Sona v2.0.0 — بازسازی انقلابی)

**سُنا** یک موزیک‌پلیر نسل جدید برای اندروید است که با **بازسازی کامل موتور شیشه مایع نیمه‌ژله‌ای (iOS 26 Semi-Jelly Liquid Glass)** و **سرویس بومی اختصاصی برای شیائومی HyperOS 3+** طراحی شده است تا زیباترین، شفاف‌ترین و روان‌ترین تجربه‌ی گوش‌دادن به موسیقی روی اندروید را ارائه دهد.

---

## ویژگی‌های کلیدی نسخه‌ی `v2.0.0`

| بخش | قابلیت‌های پیاده‌سازی‌شده |
| :--- | :--- |
| **شیشه مایع پرجزئیات و نیمه‌ژله‌ای** | بازطراحی کامل `GlassCard` با بازتاب نوری لبه‌ی بالا (`Specular Catchlight`)، حذف کامل سایه‌های تیره و مبهم + فیزیک الاستیک **نیمه‌ژله‌ای (`Squish & Stretch`)** روی تمام دکمه‌ها، کارت‌ها و آیکون‌ها با اسلایدر تنظیم در تنظیمات |
| **داک شناور Morphing Jelly** | حباب شیشه‌ای لغزان (`Sliding Liquid Lens`) زیر آیکون تب فعال، بازتاب نوری دو‌لایه، دایره‌ی مرکزی نورانی و نشانگر فعال زیر آیکون‌ها |
| **شیائومی HyperOS 3+ و سرویس واقعی پس‌زمینه** | پیاده‌سازی `SonaPlaybackService` واقعی (`foregroundServiceType="mediaPlayback"`)، آیکون تک‌رنگ مونوکروم شفاف (`ic_sona_stat.xml`) برای جزیره/نوار وضعیت، متادیتای کامل `MediaSession` و راهنمای مستقیم تنظیمات اعلان و باتری HyperOS |
| **مجوز هم‌زمان هنگام ورود** | درخواست خودکار مجوز **فایل‌های صوتی + مجوز اعلان (`POST_NOTIFICATIONS`)** در بدو ورود + بنر وضعیت هوشمند در خانه و تنظیمات |
| **پخش‌کننده فوق شفاف** | نوار پیشرفت افقی شیشه‌ای در کنار حلقه‌ی مداری، زمان‌های هم‌عرض (`Tabular Figures`)، نوار کپسولی ۴ دکمه‌ای (`متن / مداری / تایمر / صف`)، برچسب موقعیت پخش و ژست **کشیدن برای بستن** |
| **مینی‌پلیر یکپارچه بدون شکستگی** | پس‌زمینه‌ی شیشه‌ای کاملاً یکدست و شفاف با نوار پیشرفت باریک و درخشان روی لبه‌ی پایین (بدون سایه‌ی عمودی روی نام آهنگ) |
| **متن آهنگ همگام (Apple Music Sing)** | اتصال مستقیم به **LRCLIB** با **اسکرول خودکار مرکزی**، محوشدگی نرم بالا/پایین (`ShaderMask`) و لمس برای پرش |
| **تعاملات لمسی کتابخانه و صف** | لبه‌های محو روی تب‌های افقی، راهنمای واضح **Swipe** برای لایک/پخش بعدی و مرتب‌سازی صف با دستگیره (`Drag Handles`) |
| **دوزبانه واقعی و هوشمند** | فارسی (RTL + فونت Vazirmatn + اعداد فارسی) و انگلیسی (LTR) با شناسایی خودکار موسیقی و محافظت بی‌صدای ضدتکرار |

---

## گالری تصاویر (نسخه‌ی v2.0.0)

### پخش‌کننده مداری، متن آنلاین و کشف مشابه

| پخش‌کننده اصلی (هاله بنفش) | تغییر خودکار رنگ (هاله نیلی) | دریافت آنلاین متن آهنگ | کشف مداری (`مشابه`) |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/01_player_fa.png" width="210" alt="پخش‌کننده اصلی" /> | <img src="docs/screenshots/02_player_aurora_fa.png" width="210" alt="پخش‌کننده هاله نیلی" /> | <img src="docs/screenshots/03_lyrics_online_fa.png" width="210" alt="متن آنلاین آهنگ" /> | <img src="docs/screenshots/04_orbital_similar_fa.png" width="210" alt="کشف مداری" /> |

### خانه، کتابخانه هوشمند، آلبوم‌ها و تنظیمات iOS / HyperOS 3+

| صفحه خانه و میکس روزانه | کتابخانه هوشمند (آهنگ‌ها) | نمای آلبوم‌های شیشه‌ای | تنظیمات iOS 26 |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/05_home_fa.png" width="210" alt="خانه" /> | <img src="docs/screenshots/06_library_tracks_fa.png" width="210" alt="کتابخانه آهنگ‌ها" /> | <img src="docs/screenshots/07_library_albums_fa.png" width="210" alt="آلبوم‌ها" /> | <img src="docs/screenshots/08_smart_guard_fa.png" width="210" alt="تنظیمات" /> |

### پیش‌نمایش HyperOS / ویجت و پشتیبانی کامل انگلیسی (LTR)

| پیش‌نمایش ویجت و HyperOS 3+ | حالت انگلیسی (LTR) |
| :---: | :---: |
| <img src="docs/screenshots/09_widget_settings_fa.png" width="260" alt="ویجت و تنظیمات" /> | <img src="docs/screenshots/10_player_en.png" width="260" alt="نسخه انگلیسی" /> |

---

## نصب سریع (APK رسمی و امضاشده)

1. فایل امضاشده **[`Sona-v2.0.0-signed.apk`](https://github.com/poryarastegar813-boop/sona-music/releases/download/v2.0.0/Sona-v2.0.0-signed.apk)** و فایل چک‌سام **[`SHA256SUMS.txt`](https://github.com/poryarastegar813-boop/sona-music/releases/download/v2.0.0/SHA256SUMS.txt)** را مستقیماً از بخش **[Releases (`v2.0.0`)](https://github.com/poryarastegar813-boop/sona-music/releases/tag/v2.0.0)** دانلود کنید.
2. روی فایل APK بزنید و مجوز نصب برنامه (`Install unknown apps`) را در صورت نیاز فعال کنید.
3. هنگام اولین ورود، **هر دو مجوز دسترسی به موسیقی و نمایش اعلان** را تأیید کنید.
4. در گوشی‌های **شیائومی HyperOS 3+**، از بخش **تنظیمات → شیائومی HyperOS 3+ و اعلان‌ها** حالت باتری را روی «بدون محدودیت» قرار دهید تا جزیره و لاک‌اسکرین همیشه فعال باشند.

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

ساخته‌شده با ❤️ و وسواس بالا در طراحی و مهندسی صدا — **سُنا (Sona v2.0.0)**

</div>
