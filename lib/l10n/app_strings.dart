class AppStrings {
  final String lang;

  const AppStrings(this.lang);

  bool get isFa => lang == 'fa';

  String t(String key) {
    final table = isFa ? _fa : _en;
    return table[key] ?? _en[key] ?? key;
  }

  static String formatDigits(String input, bool usePersian) {
    if (!usePersian) return input;
    const en = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const fa = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
    var out = input;
    for (var i = 0; i < 10; i++) {
      out = out.replaceAll(en[i], fa[i]);
    }
    return out;
  }

  static String formatDuration(int ms, bool usePersian) {
    final totalSeconds = (ms / 1000).floor().clamp(0, 35999);
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    final raw = '$minutes:${seconds.toString().padLeft(2, '0')}';
    return formatDigits(raw, usePersian);
  }

  static String mapGenre(String rawGenre, bool isFa) {
    final g = rawGenre.trim().toLowerCase();
    if (!isFa) {
      if (g.isEmpty) return 'Other';
      return rawGenre;
    }
    switch (g) {
      case 'ambient':
        return 'امبینت و آرامش‌بخش';
      case 'electronic':
        return 'الکترونیک';
      case 'synthwave':
        return 'سینث‌ویو';
      case 'post-rock':
      case 'rock':
        return 'پست‌راک';
      case 'classical':
        return 'کلاسیک';
      case 'fusion':
        return 'تلفیقی ایرانی';
      case 'lo-fi':
      case 'lofi':
        return 'لو-فای';
      case 'pop':
        return 'پاپ';
      default:
        return rawGenre.isEmpty ? 'متفرقه' : rawGenre;
    }
  }

  static const Map<String, String> _en = {
    'app_name': 'Sona',
    'app_tagline': 'Spatial Glass Audio Engine',
    'greeting_morning': 'Good Morning',
    'greeting_afternoon': 'Good Afternoon',
    'greeting_evening': 'Good Evening',
    'greeting_sub': 'Your Sona library is crystal clear',
    'auto_watch_active': 'Auto-Watch Live',
    'auto_watch_paused': 'Auto-Watch Paused',
    'nav_home': 'Home',
    'nav_library': 'Library',
    'nav_player': 'Player',
    'nav_similar': 'Orbit',
    'nav_smart': 'Guard',
    'smart_mix_hero': 'Sona Daily Mix',
    'smart_mix_desc': 'Curated automatically from your mood & audio tags',
    'listen_now': 'Listen Now',
    'auto_playlists': 'Smart Playlists',
    'new_discoveries': 'New Discoveries',
    'see_all': 'See All',
    'badge_new': 'NEW',
    'badge_local': 'LOCAL',
    'badge_auto': 'AUTO',
    'next_songs': 'Next Songs',
    'lyrics': 'Lyrics',
    'fetch_online_lyrics': 'Fetch Online',
    'fetching_lyrics': 'Searching…',
    'lyrics_loaded_toast': 'Online lyrics loaded from LRCLIB',
    'lyrics_offline_toast': 'Offline — showing saved lyrics',
    'widget_section': 'Home Widget & Notification Controls',
    'widget_desc': 'Add Sona Player widget to your Android home screen for instant control',
    'notif_controls_setting': 'Ongoing playback notification controls',
    'queue': 'Queue',
    'close': 'Close',
    'similar': 'Similar',
    'similar_match': 'match',
    'orbital_hint': 'Tap or swipe any orbit disc to preview',
    'search_hint': 'Search songs, artists, albums, genres…',
    'tab_tracks': 'Tracks',
    'tab_artists': 'Artists',
    'tab_albums': 'Albums',
    'tab_genres': 'Genres',
    'tab_playlists': 'Playlists',
    'tracks_count': 'tracks',
    'play_all': 'Play All',
    'create_playlist': 'New Playlist',
    'playlist_name_hint': 'Playlist name',
    'create': 'Create',
    'cancel': 'Cancel',
    'smart_center_title': 'Sona Smart Guard',
    'smart_center_sub': 'Real-time discovery, metadata & duplicate shield',
    'stat_indexed': 'Indexed Tracks',
    'stat_auto_added': 'New Added',
    'stat_blocked': 'Dupes Blocked',
    'stat_covers': 'Covers Extracted',
    'deep_scan': 'Deep Device Scan',
    'scanning': 'Scanning audio…',
    'test_dupe': 'Test Duplicate Shield',
    'duplicate_log': 'Blocked Duplicates Log',
    'reason_hash_match': 'Exact SHA-256 audio hash match',
    'reason_meta_match': 'Artist, title & duration match',
    'matched_with': 'Matched with',
    'no_dupes_yet': 'Zero duplicates detected — your library is spotless.',
    'settings_title': 'Experience & Language',
    'language': 'App Language',
    'persian_digits': 'Persian Numerals (۱۲۳)',
    'auto_watch_setting': 'Auto-detect new audio files',
    'strict_dupe_setting': 'Strict duplicate fingerprint guard',
    'glass_blur': 'Glass Frost Intensity',
    'ambient_glow': 'Ambient Aurora Glow',
    'eq_title': 'Audio Signature & Equalizer',
    'scan_complete_msg': 'Scan complete — library updated & deduplicated.',
    'perm_needed_msg': 'Storage permission needed to scan local device music.',
    'dupe_blocked_toast': 'Duplicate blocked automatically:',
    'new_added_toast': 'New track discovered & categorized:',
    'added_to_favorites': 'Added to Favorites',
    'removed_from_favorites': 'Removed from Favorites',
    'all_auto_categorized': 'Auto-categorized by Artist, Album & Genre',
    'fingerprint': 'Fingerprint',
    'no_results': 'No matching tracks found',
    'quality_label': 'Hi-Res Lossless Engine',
    'now_playing': 'Now Playing',
    'grant_perm_title': 'Unlock Your Device Music',
    'grant_perm_sub': 'Allow audio access so Sona finds all songs across Music, Downloads, Telegram & SD card',
    'grant_access': 'Grant Access',
    'open_settings': 'App Settings',
    'show_demo_tracks': 'Show built-in demo tracks',
    'found_local_toast': 'local songs found on your device',
    'no_local_found_toast': 'No audio files found yet — check storage permission or folders',
    'scan_sources': 'Scan Diagnostics',
  };

  static const Map<String, String> _fa = {
    'app_name': 'سُنا',
    'app_tagline': 'موتور صوتی هوشمند با رابط شیشه‌ای',
    'greeting_morning': 'صبح بخیر',
    'greeting_afternoon': 'عصر بخیر',
    'greeting_evening': 'شب بخیر',
    'greeting_sub': 'کتابخانه هوشمند سُنا کاملاً مرتب و به‌روز است',
    'auto_watch_active': 'پایش خودکار فعال',
    'auto_watch_paused': 'پایش خودکار متوقف',
    'nav_home': 'خانه',
    'nav_library': 'کتابخانه',
    'nav_player': 'پخش',
    'nav_similar': 'مداری',
    'nav_smart': 'پایش',
    'smart_mix_hero': 'میکس روزانه سُنا',
    'smart_mix_desc': 'انتخاب هوشمند بر اساس حال‌وهوا و سبک موسیقی شما',
    'listen_now': 'پخش کن',
    'auto_playlists': 'پلی‌لیست‌های هوشمند',
    'new_discoveries': 'کشفیات جدید',
    'see_all': 'مشاهده همه',
    'badge_new': 'جدید',
    'badge_local': 'داخلی',
    'badge_auto': 'خودکار',
    'next_songs': 'آهنگ‌های بعدی',
    'lyrics': 'متن آهنگ',
    'fetch_online_lyrics': 'دریافت آنلاین',
    'fetching_lyrics': 'در حال جستجو…',
    'lyrics_loaded_toast': 'متن آنلاین آهنگ از LRCLIB دریافت شد',
    'lyrics_offline_toast': 'آفلاین — متن ذخیره‌شده نمایش داده می‌شود',
    'widget_section': 'ویجت صفحه اصلی و کنترل نوتیفیکیشن',
    'widget_desc': 'ویجت شیشه‌ای سُنا را روی صفحه اصلی اندروید اضافه کنید تا بدون باز کردن برنامه کنترل پخش داشته باشید',
    'notif_controls_setting': 'نمایش کنترل پخش در نوتیفیکیشن اندروید',
    'queue': 'صف پخش',
    'close': 'بستن',
    'similar': 'مشابه',
    'similar_match': 'تطابق',
    'orbital_hint': 'برای پیش‌نمایش روی هر دیسک مداری بزنید',
    'search_hint': 'جستجوی آهنگ، خواننده، آلبوم یا سبک…',
    'tab_tracks': 'آهنگ‌ها',
    'tab_artists': 'خوانندگان',
    'tab_albums': 'آلبوم‌ها',
    'tab_genres': 'سبک‌ها',
    'tab_playlists': 'پلی‌لیست‌ها',
    'tracks_count': 'آهنگ',
    'play_all': 'پخش همه',
    'create_playlist': 'پلی‌لیست جدید',
    'playlist_name_hint': 'نام پلی‌لیست را بنویسید',
    'create': 'ساختن',
    'cancel': 'انصراف',
    'smart_center_title': 'سپر هوشمند سُنا',
    'smart_center_sub': 'شناسایی لحظه‌ای، استخراج کاور و جلوگیری از تکرار',
    'stat_indexed': 'آهنگ‌های ایندکس‌شده',
    'stat_auto_added': 'جدید اضافه‌شده',
    'stat_blocked': 'تکراری مسدودشده',
    'stat_covers': 'کاور استخراج‌شده',
    'deep_scan': 'اسکن عمیق حافظه',
    'scanning': 'در حال اسکن فایل‌ها…',
    'test_dupe': 'تست تشخیص تکراری',
    'duplicate_log': 'گزارش تکراری‌های مسدودشده',
    'reason_hash_match': 'تطابق دقیق هش صوتی SHA-256',
    'reason_meta_match': 'تطابق نام خواننده، اثر و مدت‌زمان',
    'matched_with': 'مشابه با',
    'no_dupes_yet': 'هیچ فایل تکراری یافت نشد — کتابخانه شما کاملاً تمیز است.',
    'settings_title': 'تنظیمات زبان و جلوه‌های شیشه‌ای',
    'language': 'زبان برنامه',
    'persian_digits': 'نمایش اعداد فارسی (۱۲۳)',
    'auto_watch_setting': 'شناسایی خودکار آهنگ‌های جدید',
    'strict_dupe_setting': 'فیلتر سخت‌گیرانه فایل‌های تکراری',
    'glass_blur': 'شدت مات‌شدگی شیشه‌ای',
    'ambient_glow': 'درخشش هاله پس‌زمینه',
    'eq_title': 'اکولایزر و امضای صوتی',
    'scan_complete_msg': 'اسکن هوشمند کامل شد — کتابخانه به‌روزرسانی شد.',
    'perm_needed_msg': 'برای اسکن آهنگ‌های گوشی، مجوز دسترسی به صوت لازم است.',
    'dupe_blocked_toast': 'آهنگ تکراری به‌صورت خودکار مسدود شد:',
    'new_added_toast': 'آهنگ جدید شناسایی و دسته‌بندی شد:',
    'added_to_favorites': 'به علاقه‌مندی‌ها اضافه شد',
    'removed_from_favorites': 'از علاقه‌مندی‌ها حذف شد',
    'all_auto_categorized': 'دسته‌بندی خودکار بر اساس خواننده، آلبوم و سبک',
    'fingerprint': 'اثرانگشت فایل',
    'no_results': 'موردی مطابق جستجو پیدا نشد',
    'quality_label': 'موتور پخش باکیفیت Hi-Res',
    'now_playing': 'در حال پخش',
    'grant_perm_title': 'دسترسی به آهنگ‌های گوشی',
    'grant_perm_sub': 'مجوز صوت را بدهید تا سُنا تمام آهنگ‌های حافظه، دانلود، تلگرام و کارت SD را پیدا کند',
    'grant_access': 'دادن دسترسی',
    'open_settings': 'تنظیمات برنامه',
    'show_demo_tracks': 'نمایش آهنگ‌های دمو داخلی',
    'found_local_toast': 'آهنگ روی گوشی شما شناسایی و اضافه شد',
    'no_local_found_toast': 'آهنگی پیدا نشد — مجوز دسترسی یا پوشه‌های دانلود/موزیک را بررسی کنید',
    'scan_sources': 'جزئیات اسکن دستگاه',
  };
}
