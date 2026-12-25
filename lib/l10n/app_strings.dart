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
    'widget_desc': 'Control Sona smoothly from the Android media shade, lockscreen & home widget',
    'notif_controls_setting': 'Media player notification',
    'settings_sec_appearance': 'Appearance & Language',
    'settings_sec_audio': 'Audio & Playback',
    'library_subtitle_suffix': 'songs in your library',
    'queue': 'Queue',
    'close': 'Close',
    'similar': 'Similar',
    'similar_match': 'match',
    'orbital_hint': 'Tap or swipe along the orbit to switch tracks',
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
    'settings_title': 'Settings',
    'language': 'Language',
    'persian_digits': 'Persian Numerals (۱۲۳)',
    'glass_blur': 'Glass Frost Depth',
    'ambient_glow': 'Ambient Light Glow',
    'eq_title': 'Equalizer',
    'scan_complete_msg': 'Library updated',
    'perm_needed_msg': 'Allow audio access to load your device songs',
    'added_to_favorites': 'Added to Favorites',
    'removed_from_favorites': 'Removed from Favorites',
    'all_auto_categorized': 'Organized by Artist, Album & Genre',
    'no_results': 'No matching tracks found',
    'quality_label': 'Hi-Res Audio Engine',
    'now_playing': 'Now Playing',
    'open_settings': 'System Settings',
    'found_local_toast': 'songs ready in your library',
    'no_local_found_toast': 'No songs found yet — check audio permission',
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
    'swipe_hint': 'Swipe songs to Like or Queue Next',
    'perm_banner_title': 'Allow Music & Media Controls',
    'perm_banner_sub': 'Grant audio and notification access to play songs from your device',
    'allow_all': 'Allow Now',
    'wallpaper_section': 'Wallpaper Theme',
    'shader_setting': 'Liquid Glass Shader (GPU)',
    'glass_frost_label': 'Ambient Frost Depth',
    'back_exit_hint': 'Press back again to exit',
    'glass_style_label': 'Glass Material',
    'glass_liquid': 'Liquid',
    'glass_hybrid': 'Hybrid',
    'glass_soft': 'Soft Opal',
    'refresh_library_hint': 'Tap to refresh device music',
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
    'widget_desc': 'کنترل روان پخش از نوار اعلان اندروید، صفحه قفل و ویجت صفحه اصلی',
    'notif_controls_setting': 'کنترل پخش مدرن در اعلان',
    'settings_sec_appearance': 'ظاهر و زبان',
    'settings_sec_audio': 'صدا و پخش',
    'library_subtitle_suffix': 'آهنگ در کتابخانه شما',
    'queue': 'صف پخش',
    'close': 'بستن',
    'similar': 'مشابه',
    'similar_match': 'تطابق',
    'orbital_hint': 'برای تغییر آهنگ روی دیسک بزنید یا بالا و پایین بکشید',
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
    'settings_title': 'تنظیمات',
    'language': 'زبان برنامه',
    'persian_digits': 'اعداد فارسی (۱۲۳)',
    'glass_blur': 'شدت مات‌شدگی شیشه',
    'ambient_glow': 'درخشش نور پس‌زمینه',
    'eq_title': 'اکولایزر',
    'scan_complete_msg': 'کتابخانه به‌روزرسانی شد',
    'perm_needed_msg': 'برای بارگذاری آهنگ‌ها مجوز صوت را تأیید کنید',
    'added_to_favorites': 'به علاقه‌مندی‌ها اضافه شد',
    'removed_from_favorites': 'از علاقه‌مندی‌ها حذف شد',
    'all_auto_categorized': 'مرتب‌سازی‌شده بر اساس خواننده، آلبوم و سبک',
    'no_results': 'موردی مطابق جستجو پیدا نشد',
    'quality_label': 'موتور صوتی Hi-Res',
    'now_playing': 'در حال پخش',
    'open_settings': 'تنظیمات سیستم',
    'found_local_toast': 'آهنگ آماده پخش در کتابخانه شما',
    'no_local_found_toast': 'آهنگی پیدا نشد — مجوز دسترسی به صوت را بررسی کنید',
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
    'swipe_hint': 'آهنگ را برای لایک یا پخش بعدی بکشید',
    'perm_banner_title': 'اجازه دسترسی به موسیقی و اعلان',
    'perm_banner_sub': 'برای پخش آهنگ‌های داخل گوشی و نمایش کنترل پخش، مجوزها را تأیید کنید',
    'allow_all': 'فعال‌سازی',
    'wallpaper_section': 'پس‌زمینه شیشه مایع',
    'shader_setting': 'شیدر نوری GPU (Liquid Shader)',
    'glass_frost_label': 'عمق نور و مه‌آلودی پس‌زمینه',
    'back_exit_hint': 'برای خروج دوباره بازگشت را بزنید',
    'glass_style_label': 'جنس شیشه',
    'glass_liquid': 'لیکوئید',
    'glass_hybrid': 'ترکیبی',
    'glass_soft': 'نرم مخملی',
    'refresh_library_hint': 'برای به‌روزرسانی آهنگ‌های گوشی ضربه بزنید',
  };
}
