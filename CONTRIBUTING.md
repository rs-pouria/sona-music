# راهنمای مشارکت | Contributing

از علاقه‌مندی شما به بهبود **سُنا (`Sona`)** سپاسگزاریم!

## شروع سریع

1. مخزن را **Fork** کنید و یک شاخه‌ی جدید بسازید:
   ```bash
   git checkout -b feat/your-feature
   ```
2. پیش‌نیازها را نصب کنید:
   ```bash
   flutter pub get
   ```
3. پیش از ارسال Pull Request، بررسی‌ها را اجرا کنید:
   ```bash
   flutter analyze --no-fatal-infos
   flutter test
   ```
4. تغییرات خود را با پیامی روشن (`feat:`، `fix:`، `docs:`، `refactor:`) کامیت و ارسال کنید.

## اصول طراحی سُنا
- **زبان دوگانه:** هر متن جدید باید هم در بخش `_fa` و هم در `_en` داخل `lib/l10n/app_strings.dart` اضافه شود.
- **حریم خصوصی و امنیت:** هیچ‌گاه فایل‌های کلید امضا (`*.jks`، `*.keystore`، `android/key.properties`) یا خروجی‌های `*.apk` را در `main` کامیت نکنید.
- **طراحی شیشه‌ای:** از کامپوننت‌های مشترک `GlassCard` و `IosPressScale` در `lib/theme/glass_widgets.dart` استفاده کنید.
