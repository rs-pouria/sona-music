<div align="center">

<img src="assets/icon_512.png" width="96" alt="لوگوی سُنا" />

# سُنا · Sona

### موزیک‌پلیر متن‌باز با شیشه مایع (Liquid Glass) و شیشه نرم مخملی (Soft Opal Glass)

<p>
  <strong>فارسی</strong> · <a href="README.en.md">English</a>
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
  <img src="https://img.shields.io/badge/Bilingual-فارسی_RTL_%7C_EN_LTR-F5A9B8?style=flat-square" alt="Bilingual" />
</p>

<br />

<img src="docs/screenshots/hero_banner.png" alt="پیش‌نمایش سُنا v3.1" width="100%" />

</div>

<br />

---

## ویژگی‌های کلیدی نسخه‌ی `v3.1.0`

<table>
  <tr>
    <td width="50%" valign="top">
      <h3>💎 لیکوئید گلس و Soft Opal Glass واقعی</h3>
      انتخابگر ۳حالته جنس شیشه در تنظیمات: <strong>لیکوئید</strong> (لبه‌ی منشوری کروماتیک و قوس منیسک نوری)، <strong>ترکیبی</strong> (نرمی مخملی + برق نوری بالا) و <strong>نرم مخملی</strong> (هاله‌ی مرواریدی بدون لبه‌ی تیز)، همراه با شیدر GPU (<code>shaders/liquid_glass.frag</code>).
    </td>
    <td width="50%" valign="top">
      <h3>⚡ ورود و خروج روان و بدون لگ</h3>
      حذف پیش‌بارگذاری هم‌زمان ۱۶ تصویر در فریم اول، توقف فوری شیدر/اکولایزر/چرخش هنگام خروج با <code>TickerMode</code>، حذف <code>BackdropFilter</code>های تودرتو از حلقه‌ی مداری و لیست‌ها، جابه‌جایی سبک تب‌ها و آزادسازی ناهم‌زمان <code>MediaPlayer</code> در <code>onDestroy()</code>.
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <h3>🪐 رفع باگ انیمیشن صفحه‌ی «مشابه»</h3>
      تخصیص <code>ValueKey</code> پایدار به هر دیسک برای حرکت روان روی منحنی مداری هنگام ضربه یا سوایپ عمودی، به همراه <code>AnimatedSwitcher</code> نرم برای اطلاعات آهنگ.
    </td>
    <td width="50%" valign="top">
      <h3>🧼 خالص، متن‌باز و بدون اجزای مصنوعی</h3>
      حذف کامل بخش‌های ساختگی/شبیه‌سازی‌شده، پاک‌سازی تنظیمات و صفحه‌ی خانه (پیام خوشامدگویی زمانی حفظ شد و تغییر زبان در تنظیمات قرار دارد) و ارتقای پس‌زمینه‌ی مخملی و کاور گرد نوتیفیکیشن اندروید.
    </td>
  </tr>
</table>

---

## گالری رابط کاربری (`v3.1.0`)

### پخش‌کننده مداری، متن همگام و کشف مشابه

| لیکوئید (شفق نقره‌ای) | نرم مخملی (کویر لاجوردی) | ترکیبی (متن همگام) | مشابه (انیمیشن مداری اصلاح‌شده) |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/01_player_fa.png" width="205" alt="پخش‌کننده لیکوئید" /> | <img src="docs/screenshots/02_player_aurora_fa.png" width="205" alt="پخش‌کننده نرم مخملی" /> | <img src="docs/screenshots/03_lyrics_online_fa.png" width="205" alt="متن آنلاین" /> | <img src="docs/screenshots/04_orbital_similar_fa.png" width="205" alt="کشف مداری" /> |

### خانه، کتابخانه و تنظیمات

| خانه (مینیمال و تمیز) | کتابخانه هوشمند | آلبوم‌ها | تنظیمات (۳ جنس شیشه) |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/05_home_fa.png" width="205" alt="خانه" /> | <img src="docs/screenshots/06_library_tracks_fa.png" width="205" alt="کتابخانه" /> | <img src="docs/screenshots/07_library_albums_fa.png" width="205" alt="آلبوم‌ها" /> | <img src="docs/screenshots/08_smart_guard_fa.png" width="205" alt="تنظیمات" /> |

<details>
<summary><strong>مشاهده پیش‌نمایش پس‌زمینه‌ی اعلان جدید و نسخه‌ی انگلیسی (LTR)</strong></summary>

<br />

| پیش‌نمایش اعلان مخملی و اکولایزر | نسخه‌ی انگلیسی (Soft Opal) |
| :---: | :---: |
| <img src="docs/screenshots/09_widget_settings_fa.png" width="250" alt="ویجت و اعلان" /> | <img src="docs/screenshots/10_player_en.png" width="250" alt="English Player" /> |

</details>

---

## نصب سریع و تأیید اصالت

1. فایل رسمی **[`Sona-v3.1.0-signed.apk`](https://github.com/poryarastegar813-boop/sona-music/releases/download/v3.1.0/Sona-v3.1.0-signed.apk)** را از بخش **[Releases](https://github.com/poryarastegar813-boop/sona-music/releases/tag/v3.1.0)** دانلود و نصب کنید.
2. پس از بازکردن برنامه، مجوزهای موسیقی و اعلان را برای پخش فایل‌های گوشی و نمایش کنترل اعلان تأیید کنید.

<details>
<summary><strong>بررسی چک‌سام SHA-256 و امضای دیجیتال</strong></summary>

```text
d9bf09ea5e2701393fe4c1b41d072bacca11f5b16508bf263aa7c740d8f6f5d2  Sona-v3.1.0-signed.apk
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
    UI["Flutter 3.50 UI<br/>Liquid & Soft Opal Glass"] <-->|MethodChannel / EventChannel| BRIDGE["NativeAudioBridge<br/>com.sona.music/*"]
    BRIDGE <--> CORE["MainActivity.kt<br/>MediaStore · HSV Palette · LRCLIB"]
    CORE --> SVC["SonaPlaybackService.kt<br/>Velvety Media Notification"]
    CORE --> WID["SonaWidgetProvider.kt<br/>4×1 Glass AppWidget"]
    CORE --> FS[("Device Audio<br/>Multi-Volume + Folders")]
```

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
| `FOREGROUND_SERVICE_MEDIA_PLAYBACK` | پایداری پخش پس‌زمینه |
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

<sub>ساخته‌شده با وسواس در طراحی و مهندسی صدا — <strong>سُنا (Sona v3.1.0)</strong></sub>

</div>
