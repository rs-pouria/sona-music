# تاریخچه‌ی تغییرات | Changelog

تمام تغییرات مهم **سُنا (`Sona`)** در این فایل مستند شده‌اند.

---

## [v3.1.1] — 2026-12-25
### Zero-Loss Liquid Shader Optimization for Low-End GPUs
- **رندر خارج از صفحه با رزولوشن بهینه (`max 420px`) و بافر ناهم‌زمان:** اجرای `shaders/liquid_glass.frag` به‌صورت ناهم‌زمان (`picture.toImage`) روی بافت کوچک و مقیاس‌دهی سخت‌افزاری `FilterQuality.medium` (bilinear) به کل صفحه — کاهش چشم‌گیر Fill-rate در GPUهای میان‌رده و ضعیف بدون هیچ افت کیفیت بصری.
- **حذف محاسبات سنگین per-pixel در GLSL:** پیش‌محاسبه‌ی `uPoolA`، `uPoolB`، `uCausticPhase` و `uInvSize` روی CPU، جایگزینی `length()` (`sqrt`) با فاصله‌ی مربعی `dot(d, d)`، هش جبری بدون `sin` (ایمن در دقت `mediump` روی Mali/Adreno/PowerVR) و شاخه‌بندی یکنواخت بر اساس `uMode`.
- **حذف بازسازی ویجت در هر فریم:** جایگزینی `AnimatedBuilder` با `_LiquidImagePainter` ثابت، استفاده از یک شیء `Paint` مشترک و محدودسازی آهنگ آپدیت شیدر به ~۳۰fps نرم در پس‌زمینه تا UI و اسکرول روی ۶۰/۱۲۰Hz کاملاً آزاد بمانند.

## [v3.1.0] — 2026-12-25
### Liquid & Soft Opal Glass · Zero-Lag Entry/Exit · Pure Open-Source Player
- **موتور شیشه‌ی سه‌حالته (`Liquid` / `Hybrid` / `Soft Opal`)**: بازطراحی `OpticalGlassRimPainter` و شیدر `shaders/liquid_glass.frag` با لبه‌ی منشوری کروماتیک و قوس منیسک نوری در حالت *لیکوئید*، درخشش مرواریدی مخملی در حالت *نرم مخملی* و ترکیب هر دو در حالت *ترکیبی*.
- **رفع کامل لگ ورود و خروج روی گوشی**: حذف پیش‌بارگذاری هم‌زمان ۱۶ تصویر در فریم اول (فقط پس‌زمینه و کاور فعال در شروع)، توقف فوری شیدر/اکولایزر/چرخش وینیل هنگام خروج با `TickerMode` و `SonaGlassConfig.isForeground`، جایگزینی `ScaleTransition` سنگین با `FadeTransition` سبک ۱۹۰ms، حذف `BackdropFilter` تودرتو از حلقه‌ی مداری و صفحه مشابه، و آزادسازی غیراستاپ `MediaPlayer` در پس‌زمینه هنگام `onDestroy()`.
- **رفع باگ انیمیشن صفحه‌ی «مشابه» (`OrbitalSimilarScreen`)**: اضافه‌کردن `ValueKey('orbit_disc_${track.id}')` برای لغزش واقعی دیسک‌ها روی منحنی مداری، `AnimatedSwitcher` روی اطلاعات جانبی، ژست سوایپ عمودی و حلقه‌ی شیشه‌ای سبک.
- **پاکسازی کامل بخش‌های مصنوعی و حذف بخش‌های اضافی**: حذف `simulateDuplicateOrDiscovery`، حذف لاگ‌ها و شمارنده‌های ساختگی، حذف بخش‌های «شیائومی HyperOS 3+ و اعلان‌ها» و «کتابخانه و حافظه» از تنظیمات، حذف آیکون بالا و دکمه‌ی تغییر زبان از صفحه‌ی خانه (حفظ پیام خوشامدگویی زمانی و انتقال تغییر زبان به تنظیمات).
- **ارتقای پس‌زمینه‌ی نوتیفیکیشن اندروید**: تنظیم رنگ HSV مخملی با کنتراست عالی برای متن سفید و ساخت کاور ۵۱۲px گرد با قاب شیشه‌ای نرم روی ترد پس‌زمینه (`ioExecutor`).

## [v3.0.0] — 2026-12-25
### Zero-Crash Rebuild · GLSL Liquid Shader · 6 Curated Wallpapers
- **رفع کامل باگ‌های ورود و خروج و کرش پس‌زمینه**: استفاده از `WeakReference` برای `MainActivity`، افزودن گارد `isAlive`، تصحیح ترتیب `setOnPreparedListener` پیش از `prepareAsync()`، آزادسازی `AudioFocus`، توقف ایمن `SonaPlaybackService` در `onDestroy()` و تم تیره‌ی یکپارچه‌ی `#04050A` در `values/styles.xml` و `values-night/styles.xml`.
- **شروع آرام و بدون لگ**: مقدار اولیه `_isPlaying = false` روی اندروید (حذف شروع ناگهانی Foreground Service هنگام لود سرد)، دیالوگ مجوز هم‌زمان پس از تثبیت فریم اول (`1100ms`)، و مدیریت کامل `WidgetsBindingObserver` + `PopScope`.
- **حذف لگ اسکرول و معماری ۱۲۰fps**: حذف `BackdropFilter` از داخل آیتم‌های اسکرول‌شونده (`ListView`/`GridView`) و نگه‌داری بلور زنده فقط روی داک، مینی‌پلیر و شیت‌ها داخل `RepaintBoundary`.
- **شیدر اختصاصی GPU (`shaders/liquid_glass.frag`)**: انعکاس موج‌دار نور و کائوستیک‌های شیشه‌ای روان با قابلیت خاموش/روشن کردن در تنظیمات.
- **گالری ۶ پس‌زمینه‌ی لوکس**: شفق نقره‌ای (`Aurora`)، افق مدار (`Earth`)، کویر لاجوردی (`Sapphire`)، گرگ‌ومیش مخملی (`Twilight`)، راه شیری (`Milky Way`) و افق رویداد (`Gargantua`) قابل تعویض آنی از خانه و تنظیمات.

## [v2.0.0] — 2026-12-25
### Semi-Jelly Liquid Glass & Xiaomi HyperOS 3+ Edition
- **بازطراحی کامل `GlassCard` و `FloatingGlassMiniPlayer`**: حذف کامل سایه‌های تیره و عمودی، افزودن بازتاب نوری لبه‌ی بالا (`Curved Specular Catchlight`) و حاشیه‌ی شکست نور دو‌لایه (`Dual-Edge Refraction Rim`).
- **فیزیک نیمه‌ژله‌ای (`Squish & Stretch`)**: انیمیشن الاستیک غیرهمسان روی دکمه‌ها و کارت‌ها با اسلایدر **حالت نیمه ژله‌ای** در تنظیمات.
- **داک شناور `Morphing Jelly`**: حباب شیشه‌ای لغزان با تراز دقیق مرکزی روی تمام ۵ تب در فارسی (RTL) و انگلیسی (LTR).
- **سرویس واقعی پس‌زمینه (`SonaPlaybackService`)**: اجرا با `foregroundServiceType="mediaPlayback"` ویژه **شیائومی HyperOS 3+** (جزیره‌ی پویا، کنترل‌سنتر و لاک‌اسکرین) و اندروید ۱۳ تا ۱۷.
- **آیکون تک‌رنگ نوار وضعیت (`ic_sona_stat.xml`)** و درخواست هم‌زمان مجوز **موسیقی + اعلان (`POST_NOTIFICATIONS`)** در بدو ورود.
- **شفاف‌سازی پخش‌کننده، خانه، کتابخانه و تنظیمات**: برچسب `در حال پخش از کتابخانه`، نوار پیشرفت افقی شیشه‌ای، کپسول ۴ دکمه‌ای، نقاط فعال زیر Shuffle/Repeat، تب‌های محو `ShaderMask` و بخش اختصاصی HyperOS 3+.

## [v1.3.0] — 2026-12-25
### Liquid Glass UX Polish
- پس‌زمینه‌ی زنده (`Living Aurora`) هماهنگ با وضعیت پخش.
- استخراج واقعی رنگ غالب کاورها در Kotlin با امتیازدهی HSV.
- اسکرول خودکار مرکزی متن آهنگ با محوشدگی نرم بالا/پایین (`ShaderMask`).
- ژست کشیدن برای بستن (`Drag-to-Dismiss`)، ژست‌های Swipe کتابخانه، صف پخش قابل مرتب‌سازی (`ReorderableListView`) و تایمر خواب (`Sleep Timer`).
- ارقام هم‌عرض (`FontFeature.tabularFigures()`) و انتقال نرم `Scale + Fade` بین تب‌ها.

## [v1.2.0] — 2026-12-25
### iOS Settings, MediaSession & Monochrome Icon
- ارتقای نوتیفیکیشن به `MediaSession` واقعی با کاور ۵۱۲px و نوار پیشرفت زنده.
- بازطراحی کامل تنظیمات با استایل `iOS Inset Grouped Glass` و سوییچ‌های فنری.
- حذف نوار اسکن تکراری از رابط اصلی (نگهداری محافظت بی‌صدای پس‌زمینه).
- طراحی و اعمال **آیکون مینیمال سیاه‌وسفید سُنا** در کل پروژه.

## [v1.1.1] — 2026-12-25
### Complete Local Music Discovery Overhaul
- اسکن چندحجمی `MediaStore.Audio.Media` + `MediaStore.Files` + پیمایش مستقیم پوشه‌های `Music`، `Download`، `Telegram`، `WhatsApp Audio`، `SHAREit` و `Zapya`.
- استخراج ناهم‌زمان تگ و کاور در پس‌زمینه و درخواست خودکار مجوز صدا.

## [v1.1.0] — 2026-12-25
### First Signed Sona Release
- ریبرند کامل به **Sona (`سُنا`)** با شناسه‌ی `com.sona.music`.
- افزودن ویجت شیشه‌ای صفحه اصلی (`AppWidget 4×1`)، دریافت آنلاین متن آهنگ از **LRCLIB** و انتشار APK امضاشده با `SHA256SUMS.txt`.
