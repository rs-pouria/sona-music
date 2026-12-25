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
    'nav_smart': 'Settings',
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
    'lyrics_synced_badge': 'Synced',
    'lyrics_tap_hint': 'Tap any line to jump',
    'fetch_online_lyrics': 'Sync Lyrics',
    'fetching_lyrics': 'Finding…',
    'lyrics_loaded_toast': 'Synced lyrics loaded from LRCLIB',
    'lyrics_offline_toast': 'Could not fetch online — showing local lyrics',
    'widget_section': 'Widget & Lockscreen',
    'widget_desc': 'Control Sona from Android 16/17 media shade, lockscreen & home widget',
    'notif_controls_setting': 'Media player notification',
    'settings_sec_appearance': 'Appearance & Language',
    'settings_sec_audio': 'Audio & Playback',
    'settings_sec_library': 'Library & Storage',
    'rescan_library': 'Refresh Library',
    'library_subtitle_suffix': 'songs in your library',
    'scan_info_title': 'Scan Details',
    'auto_clean_note': 'Automatic smart deduplication runs silently in the background',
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
    'smart_center_title': 'Settings',
    'smart_center_sub': 'Tailor Sona to feel effortlessly yours',
    'stat_indexed': 'Songs',
    'stat_auto_added': 'New',
    'stat_blocked': 'Blocked',
    'stat_covers': 'Covers',
    'deep_scan': 'Refresh Library',
    'scanning': 'Refreshing…',
    'test_dupe': 'Test',
    'duplicate_log': 'Blocked Duplicates',
    'reason_hash_match': 'Exact SHA-256 audio hash match',
    'reason_meta_match': 'Artist, title & duration match',
    'matched_with': 'Matched with',
    'no_dupes_yet': 'Library is spotless.',
    'settings_title': 'Settings',
    'language': 'Language',
    'persian_digits': 'Persian Numerals (۱۲۳)',
    'auto_watch_setting': 'Auto-detect new music',
    'strict_dupe_setting': 'Silent duplicate protection',
    'glass_blur': 'Liquid Glass Frost',
    'ambient_glow': 'Ambient Aurora Glow',
    'eq_title': 'Equalizer',
    'scan_complete_msg': 'Library updated smoothly',
    'perm_needed_msg': 'Allow audio access to load your device songs',
    'dupe_blocked_toast': 'Duplicate skipped:',
    'new_added_toast': 'New song added:',
    'added_to_favorites': 'Added to Favorites',
    'removed_from_favorites': 'Removed from Favorites',
    'all_auto_categorized': 'Organized by Artist, Album & Genre',
    'fingerprint': 'Fingerprint',
    'no_results': 'No matching tracks found',
    'quality_label': 'Hi-Res Spatial Engine',
    'now_playing': 'Now Playing',
    'grant_perm_title': 'Allow Music Access',
    'grant_perm_sub': 'Let Sona find all songs across Music, Downloads, Telegram & SD card',
    'grant_access': 'Allow',
    'open_settings': 'System Settings',
    'show_demo_tracks': 'Show demo tracks',
    'found_local_toast': 'songs ready in your library',
    'no_local_found_toast': 'No songs found yet — check audio permission',
    'scan_sources': 'Scan Details',
    'sleep_timer': 'Sleep Timer',
    'sleep_off': 'Off',
    'sleep_min': 'min',
    'sleep_set_toast': 'Sleep timer set:',
    'sleep_off_toast': 'Sleep timer turned off',
    'play_next_added': 'Added to play next',
    'swipe_play_next': 'Up Next',
    'swipe_favorite': 'Like',
    'reorder_hint': 'Drag handles to reorder queue',
    'jelly_mode': 'Semi-Jelly Elasticity',
    'playing_from': 'Playing from Library',
    'notif_perm_title': 'Enable Notification Controls',
    'notif_perm_sub': 'Show live cover, seekbar & controls on Xiaomi HyperOS 3+, lockscreen & shade',
    'notif_perm_btn': 'Allow Notifications',
    'notif_granted': 'Active',
    'notif_denied': 'Disabled',
    'audio_perm_label': 'Music Storage Access',
    'notif_perm_label': 'Media Notification Access',
    'hyperos_battery': 'HyperOS Background & Battery',
    'hyperos_notif_settings': 'System Notification Settings',
    'hyperos_tip': 'On Xiaomi HyperOS 3+, keep notifications & Unrestricted battery enabled for Super Island and lockscreen controls.',
    'quick_access': 'Smart Collections',
    'swipe_hint': 'Swipe songs to Like or Queue Next',
    'perm_banner_title': 'Finish Quick Setup',
    'perm_banner_sub': 'Grant music & notification access for auto-scan and HyperOS 3+ media controls',
    'allow_all': 'Allow Now',
    'sec_glass_motion': 'Liquid Glass & Jelly Motion',
    'sec_hyperos': 'Xiaomi HyperOS 3+ & Notifications',
    'wallpaper_section': 'Wallpaper Theme',
    'shader_setting': 'Liquid Glass Shader (GPU)',
    'glass_frost_label': 'Ambient Frost Depth',
    'back_exit_hint': 'Press back again to exit',
  };

  static const Map<String, String> _fa = {
    'app_name': 'سُنا',
    'app_tagline': 'موتور صوتی هوشمند با رابط شیشه‌ای',
    'greeting_morning': 'صبح بخیر',
    'greeting_afternoon': 'عصر بخیر',
    'greeting_evening': 'شب بخیر',
    'greeting_sub': 'کتابخانه هوشمند سُنا آماده پخش است',
    'auto_watch_active': 'کتابخانه زنده',
    'auto_watch_paused': 'پایش متوقف',
    'nav_home': 'خانه',
    'nav_library': 'کتابخانه',
    'nav_player': 'پخش',
    'nav_similar': 'مداری',
    'nav_smart': 'تنظیمات',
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
    'lyrics_synced_badge': 'همگام',
    'lyrics_tap_hint': 'برای پرش، روی هر خط بزنید',
    'fetch_online_lyrics': 'دریافت متن',
    'fetching_lyrics': 'در حال یافتن…',
    'lyrics_loaded_toast': 'متن همگام‌شده از LRCLIB دریافت شد',
    'lyrics_offline_toast': 'متن آنلاین یافت نشد — نمایش متن داخلی',
    'widget_section': 'ویجت و کنترل اعلان',
    'widget_desc': 'نمایش مدرن در نوار اعلان اندروید ۱۶/۱۷، شیائومی HyperOS و ویجت صفحه اصلی',
    'notif_controls_setting': 'کنترل پخش مدرن در اعلان',
    'settings_sec_appearance': 'ظاهر و زبان',
    'settings_sec_audio': 'صدا و پخش',
    'settings_sec_library': 'کتابخانه و حافظه',
    'rescan_library': 'به‌روزرسانی کتابخانه',
    'library_subtitle_suffix': 'آهنگ در کتابخانه شما',
    'scan_info_title': 'جزئیات فنی اسکن',
    'auto_clean_note': 'حذف تکراری‌ها به‌صورت هوشمند و بی‌صدا در پس‌زمینه فعال است',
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
    'smart_center_title': 'تنظیمات',
    'smart_center_sub': 'شخصی‌سازی زبان، جلوه‌های شیشه‌ای و صدا',
    'stat_indexed': 'آهنگ‌ها',
    'stat_auto_added': 'جدید',
    'stat_blocked': 'مسدودشده',
    'stat_covers': 'کاورها',
    'deep_scan': 'به‌روزرسانی کتابخانه',
    'scanning': 'در حال بررسی…',
    'test_dupe': 'تست',
    'duplicate_log': 'تکراری‌های مسدودشده',
    'reason_hash_match': 'تطابق هش صوتی',
    'reason_meta_match': 'تطابق نام و زمان',
    'matched_with': 'مشابه با',
    'no_dupes_yet': 'کتابخانه کاملاً تمیز است.',
    'settings_title': 'تنظیمات',
    'language': 'زبان برنامه',
    'persian_digits': 'اعداد فارسی (۱۲۳)',
    'auto_watch_setting': 'شناسایی خودکار آهنگ‌های جدید',
    'strict_dupe_setting': 'محافظت بی‌صدا در برابر تکرار',
    'glass_blur': 'شدت مات‌شدگی شیشه مایع',
    'ambient_glow': 'درخشش هاله پس‌زمینه',
    'eq_title': 'اکولایزر',
    'scan_complete_msg': 'کتابخانه به‌روزرسانی شد',
    'perm_needed_msg': 'برای بارگذاری آهنگ‌ها مجوز صوت را تأیید کنید',
    'dupe_blocked_toast': 'فایل تکراری نادیده گرفته شد:',
    'new_added_toast': 'آهنگ جدید اضافه شد:',
    'added_to_favorites': 'به علاقه‌مندی‌ها اضافه شد',
    'removed_from_favorites': 'از علاقه‌مندی‌ها حذف شد',
    'all_auto_categorized': 'مرتب‌سازی‌شده بر اساس خواننده، آلبوم و سبک',
    'fingerprint': 'اثرانگشت فایل',
    'no_results': 'موردی مطابق جستجو پیدا نشد',
    'quality_label': 'موتور صوتی Hi-Res',
    'now_playing': 'در حال پخش',
    'grant_perm_title': 'دسترسی به موسیقی گوشی',
    'grant_perm_sub': 'مجوز صوت را فعال کنید تا سُنا همه آهنگ‌های موزیک، دانلود، تلگرام و کارت SD را نمایش دهد',
    'grant_access': 'دادن دسترسی',
    'open_settings': 'تنظیمات سیستم',
    'show_demo_tracks': 'نمایش آهنگ‌های دمو',
    'found_local_toast': 'آهنگ آماده پخش در کتابخانه شما',
    'no_local_found_toast': 'آهنگی پیدا نشد — مجوز دسترسی به صوت را بررسی کنید',
    'scan_sources': 'جزئیات اسکن',
    'sleep_timer': 'تایمر خواب',
    'sleep_off': 'خاموش',
    'sleep_min': 'دقیقه',
    'sleep_set_toast': 'تایمر خواب تنظیم شد:',
    'sleep_off_toast': 'تایمر خواب خاموش شد',
    'play_next_added': 'به صف بعدی اضافه شد',
    'swipe_play_next': 'پخش بعدی',
    'swipe_favorite': 'علاقه',
    'reorder_hint': 'برای تغییر ترتیب، آهنگ را بکشید',
    'jelly_mode': 'حالت نیمه ژله‌ای (Elastic)',
    'playing_from': 'در حال پخش از کتابخانه',
    'notif_perm_title': 'فعال‌سازی اعلان هوشمند',
    'notif_perm_sub': 'نمایش کاور، نوار پیشرفت و کنترل پخش روی شیائومی HyperOS 3+ و لاک‌اسکرین',
    'notif_perm_btn': 'اجازه اعلان',
    'notif_granted': 'فعال',
    'notif_denied': 'غیرفعال',
    'audio_perm_label': 'دسترسی به فایل‌های موسیقی',
    'notif_perm_label': 'مجوز کنترل اعلان',
    'hyperos_battery': 'تنظیمات باتری و پس‌زمینه (HyperOS)',
    'hyperos_notif_settings': 'تنظیمات اعلان سیستم',
    'hyperos_tip': 'در شیائومی HyperOS 3+ برای نمایش روان در جزیره و لاک‌اسکرین، مجوز اعلان و حالت باتری بدون محدودیت را فعال نگه دارید.',
    'quick_access': 'مجموعه‌های هوشمند',
    'swipe_hint': 'آهنگ را برای لایک یا پخش بعدی بکشید',
    'perm_banner_title': 'تکمیل راه‌اندازی سریع',
    'perm_banner_sub': 'برای کشف خودکار آهنگ‌ها و نمایش کنترل پخش روی HyperOS 3+، مجوزها را فعال کنید',
    'allow_all': 'فعال‌سازی سریع',
    'sec_glass_motion': 'شیشه مایع و حرکت ژله‌ای',
    'sec_hyperos': 'شیائومی HyperOS 3+ و اعلان‌ها',
    'wallpaper_section': 'پس‌زمینه شیشه مایع',
    'shader_setting': 'شیدر نوری GPU (Liquid Shader)',
    'glass_frost_label': 'عمق نور و مه‌آلودی پس‌زمینه',
    'back_exit_hint': 'برای خروج دوباره بازگشت را بزنید',
  };
}
