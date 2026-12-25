import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../data/demo_library.dart';
import '../l10n/app_strings.dart';
import '../models/music_models.dart';
import '../services/native_bridge.dart';

class AppController extends ChangeNotifier {
  final NativeAudioBridge _bridge = NativeAudioBridge();
  final Random _rng = Random();

  StreamSubscription<Map<String, dynamic>>? _eventSub;
  Timer? _simTimer;

  List<Track> _tracks = DemoLibrary.initialTracks();
  List<BlockedDuplicate> _blockedDuplicates = DemoLibrary.initialBlockedDuplicates();
  final List<SmartPlaylist> _customPlaylists = [];

  int _currentIndex = 0;
  bool _isPlaying = false;
  int _positionMs = 76000;
  bool _shuffle = false;
  TrackRepeatMode _repeatMode = TrackRepeatMode.all;
  AppTab _activeTab = AppTab.player;

  String _language = 'fa'; // Default Persian as requested, switchable instantly to 'en'
  bool _usePersianDigits = true;
  double _glassBlurSigma = 16.0;
  double _ambientIntensity = 0.72;
  double _jellyIntensity = 0.80;
  String _wallpaperId = 'aurora';
  bool _useLiquidShader = true;
  bool _autoWatchEnabled = true;
  bool _strictDupeGuard = true;
  String _activeEqId = 'studio_glass';

  bool _isScanning = false;
  bool _hasAudioPermission = false;
  bool _hasNotificationPermission = true;
  bool _autoRequestedPermission = false;
  bool _showDemoTracks = true;
  bool _hasScannedOnce = false;
  List<Track> _localTracks = [];
  int _mediaStoreCount = 0;
  int _filesQueryCount = 0;
  int _directScanCount = 0;
  int _volumeCount = 1;
  int _androidSdk = 0;
  String? _lastScanError;
  int _extractedCoversCount = 10;
  int _newAddedCount = 4;
  String _searchQuery = '';
  int _librarySubTab = 0; // 0: Tracks, 1: Artists, 2: Albums, 3: Genres, 4: Playlists
  bool _showLyrics = false;
  bool _showNotificationControls = true;
  bool _isFetchingLyrics = false;
  final Map<String, List<String>> _onlineLyricsCache = {};
  String? _toastMessage;
  Timer? _toastTimer;
  int _simTestStep = 0;

  List<Track> get tracks => _tracks;
  List<BlockedDuplicate> get blockedDuplicates => _blockedDuplicates;
  int get currentIndex => _currentIndex.clamp(0, max(0, _tracks.length - 1));
  Track get currentTrack => _tracks[currentIndex];
  bool get isPlaying => _isPlaying;
  int get positionMs => _positionMs;
  bool get shuffle => _shuffle;
  TrackRepeatMode get repeatMode => _repeatMode;
  AppTab get activeTab => _activeTab;

  String get language => _language;
  bool get isFa => _language == 'fa';
  AppStrings get s => AppStrings(_language);
  bool get usePersianDigits => isFa && _usePersianDigits;
  double get glassBlurSigma => _glassBlurSigma;
  double get ambientIntensity => _ambientIntensity;
  double get jellyIntensity => _jellyIntensity;
  String get wallpaperId => _wallpaperId;
  WallpaperTheme get activeWallpaper => WallpaperTheme.byId(_wallpaperId);
  bool get useLiquidShader => _useLiquidShader;
  bool get autoWatchEnabled => _autoWatchEnabled;
  bool get strictDupeGuard => _strictDupeGuard;
  String get activeEqId => _activeEqId;

  bool get isScanning => _isScanning;
  bool get hasAudioPermission => _hasAudioPermission;
  bool get hasNotificationPermission => _hasNotificationPermission;
  bool get isAndroidDevice => _bridge.isAndroid;
  bool get showDemoTracks => _showDemoTracks;
  bool get hasLocalTracks => _localTracks.isNotEmpty;
  int get localTracksCount => _localTracks.length;
  int get mediaStoreCount => _mediaStoreCount;
  int get filesQueryCount => _filesQueryCount;
  int get directScanCount => _directScanCount;
  int get volumeCount => _volumeCount;
  int get androidSdk => _androidSdk;
  String? get lastScanError => _lastScanError;
  bool get hasScannedOnce => _hasScannedOnce;
  int get extractedCoversCount => _extractedCoversCount;
  int get newAddedCount => _newAddedCount;
  String get searchQuery => _searchQuery;
  int get librarySubTab => _librarySubTab;
  bool get showLyrics => _showLyrics;
  bool get showNotificationControls => _showNotificationControls;
  bool get isFetchingLyrics => _isFetchingLyrics;
  String? get toastMessage => _toastMessage;

  final Map<String, List<LyricLine>> _syncedLyricsCache = {};

  List<LyricLine> syncedLyricsForCurrentTrack() {
    final cached = _syncedLyricsCache[currentTrack.id];
    if (cached != null && cached.isNotEmpty) return cached;
    final legacy = _onlineLyricsCache[currentTrack.id];
    if (legacy != null && legacy.isNotEmpty) {
      return legacy.map((line) => LyricLine(text: line)).toList();
    }
    final local = currentTrack.displayLyrics(isFa);
    return local.map((line) => LyricLine(text: line)).toList();
  }

  bool get isCurrentLyricsSynced {
    final lines = syncedLyricsForCurrentTrack();
    return lines.isNotEmpty && lines.any((l) => l.timeMs != null);
  }

  int activeLyricIndex() {
    final lines = syncedLyricsForCurrentTrack();
    if (lines.isEmpty) return 0;
    if (lines.any((l) => l.timeMs != null)) {
      var active = 0;
      for (var i = 0; i < lines.length; i++) {
        final ts = lines[i].timeMs;
        if (ts != null && _positionMs >= ts) {
          active = i;
        }
      }
      return active;
    }
    return (progress * lines.length).floor().clamp(0, max(0, lines.length - 1));
  }

  EqPreset get activeEq => DemoLibrary.eqPresets.firstWhere(
        (e) => e.id == _activeEqId,
        orElse: () => DemoLibrary.eqPresets.first,
      );

  double get progress {
    final dur = currentTrack.durationMs;
    if (dur <= 0) return 0.0;
    return (_positionMs / dur).clamp(0.0, 1.0);
  }

  void _rebuildActiveTracks({bool resetCurrentIfChanged = false}) {
    final prevId = _tracks.isNotEmpty ? _tracks[currentIndex].id : null;
    if (_localTracks.isNotEmpty) {
      if (_showDemoTracks) {
        _tracks = [..._localTracks, ...DemoLibrary.initialTracks()];
      } else {
        _tracks = [..._localTracks];
      }
    } else {
      _tracks = DemoLibrary.initialTracks();
    }
    if (resetCurrentIfChanged && _localTracks.isNotEmpty) {
      final stillLocal = _tracks.indexWhere((t) => t.id == prevId && t.isLocal);
      if (stillLocal >= 0) {
        _currentIndex = stillLocal;
      } else {
        _currentIndex = 0;
        _positionMs = 0;
        _isPlaying = false;
      }
    } else if (prevId != null) {
      final idx = _tracks.indexWhere((t) => t.id == prevId);
      _currentIndex = idx >= 0 ? idx : 0;
    } else {
      _currentIndex = 0;
    }
  }

  Future<void> init({
    bool autoStartPlaybackTimer = true,
    AppTab? initialTab,
    String? initialLang,
    int? initialTrack,
    bool? initialLyrics,
    int? initialLibraryTab,
    String? initialWallpaperId,
  }) async {
    await _loadPersistedState();
    if (initialLang == 'en' || initialLang == 'fa') _language = initialLang!;
    if (initialTab != null) _activeTab = initialTab;
    if (initialTrack != null && initialTrack >= 0 && initialTrack < _tracks.length) {
      _currentIndex = initialTrack;
      _positionMs = (_tracks[_currentIndex].durationMs * 0.36).round();
    }
    if (initialLyrics != null) _showLyrics = initialLyrics;
    if (initialLibraryTab != null) _librarySubTab = initialLibraryTab;
    if (initialWallpaperId != null &&
        WallpaperTheme.presets.any((w) => w.id == initialWallpaperId)) {
      _wallpaperId = initialWallpaperId;
    }
    // Keep preview lively on web while Android starts calm (zero foreground service crash on launch)
    if (!_bridge.isAndroid) {
      _isPlaying = true;
    }
    _hasAudioPermission = await _bridge.hasAudioPermission();
    _hasNotificationPermission = await _bridge.hasNotificationPermission();
    _eventSub = _bridge.events.listen(_handleNativeEvent);
    if (autoStartPlaybackTimer) {
      _startFallbackTimer();
    }
    unawaited(_syncSystemPlaybackUi());
    notifyListeners();

    // Auto-request BOTH Music & Notification permissions smoothly after first frame settles
    if (_bridge.isAndroid) {
      final needsAny = !_hasAudioPermission || !_hasNotificationPermission;
      if (!needsAny) {
        unawaited(runDeviceScan(silent: true, fromAutoStart: true));
      } else if (!_autoRequestedPermission) {
        _autoRequestedPermission = true;
        unawaited(_persistState());
        Future.delayed(const Duration(milliseconds: 1100), () async {
          final res = await _bridge.requestStartupPermissions();
          _hasAudioPermission = res['audio'] ?? _hasAudioPermission;
          _hasNotificationPermission = res['notification'] ?? _hasNotificationPermission;
          notifyListeners();
          if (_hasNotificationPermission) {
            unawaited(_syncSystemPlaybackUi());
          }
          if (_hasAudioPermission) {
            await runDeviceScan(silent: true, fromAutoStart: true);
          }
        });
      } else if (_hasAudioPermission) {
        unawaited(runDeviceScan(silent: true, fromAutoStart: true));
      }
    }
  }

  void _handleNativeEvent(Map<String, dynamic> event) {
    final type = event['type']?.toString();
    if (type == 'playback') {
      final completed = event['completed'] == true;
      if (completed) {
        nextTrack();
        return;
      }
      if (!currentTrack.isLocal) {
        // Demo loop audio is short (10s) so UI smoothly tracks full simulated duration
        return;
      }
      _positionMs = (event['positionMs'] as num?)?.toInt() ?? _positionMs;
      final realDur = (event['durationMs'] as num?)?.toInt() ?? 0;
      if (realDur > 0 && currentTrack.durationMs != realDur) {
        _tracks[currentIndex] = currentTrack.copyWith(durationMs: realDur);
      }
      _isPlaying = event['isPlaying'] == true;
      notifyListeners();
    } else if (type == 'track_enriched') {
      final id = event['id']?.toString();
      if (id == null) return;
      final idxLocal = _localTracks.indexWhere((t) => t.id == id);
      if (idxLocal < 0) return;
      final prev = _localTracks[idxLocal];
      final newTitle = event['title']?.toString();
      final newArtist = event['artist']?.toString();
      final newAlbum = event['album']?.toString();
      final newGenre = event['genre']?.toString();
      final newCover = event['coverFilePath']?.toString();
      final newDur = (event['durationMs'] as num?)?.toInt();
      final newPrimary = (event['primaryColor'] as num?)?.toInt();
      final newSecondary = (event['secondaryColor'] as num?)?.toInt();
      _localTracks[idxLocal] = prev.copyWith(
        title: (newTitle != null && newTitle.isNotEmpty) ? newTitle : null,
        titleFa: (newTitle != null && newTitle.isNotEmpty) ? newTitle : null,
        artist: (newArtist != null && newArtist.isNotEmpty) ? newArtist : null,
        artistFa: (newArtist != null && newArtist.isNotEmpty) ? newArtist : null,
        album: (newAlbum != null && newAlbum.isNotEmpty) ? newAlbum : null,
        albumFa: (newAlbum != null && newAlbum.isNotEmpty) ? newAlbum : null,
        genre: (newGenre != null && newGenre.isNotEmpty) ? newGenre : null,
        genreFa: (newGenre != null && newGenre.isNotEmpty)
            ? AppStrings.mapGenre(newGenre, true)
            : null,
        coverFilePath: (newCover != null && newCover.isNotEmpty) ? newCover : null,
        primaryColor: newPrimary != null ? Color(newPrimary) : null,
        secondaryColor: newSecondary != null ? Color(newSecondary) : null,
        durationMs: (newDur != null && newDur > 0) ? newDur : null,
      );
      if (newCover != null && newCover.isNotEmpty && prev.coverFilePath == null) {
        _extractedCoversCount++;
      }
      _rebuildActiveTracks();
      if (currentTrack.id == id) {
        unawaited(_syncSystemPlaybackUi());
      }
      notifyListeners();
    } else if (type == 'remote_control') {
      final cmd = event['command']?.toString();
      if (cmd == 'prev') {
        unawaited(previousTrack());
      } else if (cmd == 'next') {
        unawaited(nextTrack());
      } else if (cmd == 'toggle') {
        unawaited(togglePlayPause());
      } else if (cmd == 'play' && !_isPlaying) {
        unawaited(togglePlayPause());
      } else if (cmd == 'pause' && _isPlaying) {
        unawaited(togglePlayPause());
      } else if (cmd == 'seek') {
        final posMs = (event['positionMs'] as num?)?.toInt() ?? 0;
        unawaited(seekToMs(posMs));
      }
    } else if (type == 'media_changed' && _autoWatchEnabled && _hasAudioPermission && !_isScanning) {
      unawaited(runDeviceScan(silent: true));
    }
  }

  Future<void> _syncSystemPlaybackUi() async {
    final t = currentTrack;
    await _bridge.updateNowPlaying(
      title: t.displayTitle(isFa),
      artist: t.displayArtist(isFa),
      album: t.displayAlbum(isFa),
      durationMs: t.durationMs,
      positionMs: _positionMs,
      accentColor: t.primaryColor.toARGB32(),
      isPlaying: _isPlaying,
      coverFilePath: t.coverFilePath,
      coverAsset: t.coverAsset,
      showNotification: _showNotificationControls,
    );
  }

  void _startFallbackTimer() {
    _simTimer?.cancel();
    _simTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (!_isPlaying) return;
      if (currentTrack.isLocal && _bridge.isAndroid) return;
      _positionMs += 500;
      if (_positionMs >= currentTrack.durationMs) {
        if (_repeatMode == TrackRepeatMode.one) {
          _positionMs = 0;
        } else {
          nextTrack();
          return;
        }
      }
      notifyListeners();
    });
  }

  Future<void> _loadPersistedState() async {
    final raw = await _bridge.loadState();
    if (raw == null || raw.isEmpty) return;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      _language = (map['language']?.toString() == 'en') ? 'en' : 'fa';
      _usePersianDigits = map['usePersianDigits'] as bool? ?? true;
      _glassBlurSigma = (map['glassBlurSigma'] as num?)?.toDouble().clamp(8.0, 22.0) ?? 16.0;
      _ambientIntensity = (map['ambientIntensity'] as num?)?.toDouble().clamp(0.2, 1.0) ?? 0.72;
      _jellyIntensity = (map['jellyIntensity'] as num?)?.toDouble().clamp(0.0, 1.0) ?? 0.80;
      final savedWall = map['wallpaperId']?.toString();
      if (savedWall != null && WallpaperTheme.presets.any((w) => w.id == savedWall)) {
        _wallpaperId = savedWall;
      }
      _useLiquidShader = map['useLiquidShader'] as bool? ?? true;
      _autoWatchEnabled = map['autoWatchEnabled'] as bool? ?? true;
      _strictDupeGuard = map['strictDupeGuard'] as bool? ?? true;
      _showNotificationControls = map['showNotificationControls'] as bool? ?? true;
      _autoRequestedPermission = map['autoRequestedPermission'] as bool? ?? false;
      _showDemoTracks = map['showDemoTracks'] as bool? ?? true;
      _activeEqId = map['activeEqId']?.toString() ?? 'studio_glass';
      final likedIds = (map['likedIds'] as List?)?.map((e) => e.toString()).toSet() ?? {};
      if (likedIds.isNotEmpty) {
        _tracks = _tracks.map((t) => t.copyWith(isLiked: likedIds.contains(t.id))).toList();
      }
      final dupList = map['blockedDuplicates'] as List?;
      if (dupList != null && dupList.isNotEmpty) {
        _blockedDuplicates = dupList
            .whereType<Map>()
            .map((e) => BlockedDuplicate.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
    } catch (_) {}
  }

  Future<void> _persistState() async {
    final payload = {
      'language': _language,
      'usePersianDigits': _usePersianDigits,
      'glassBlurSigma': _glassBlurSigma,
      'ambientIntensity': _ambientIntensity,
      'jellyIntensity': _jellyIntensity,
      'wallpaperId': _wallpaperId,
      'useLiquidShader': _useLiquidShader,
      'autoWatchEnabled': _autoWatchEnabled,
      'strictDupeGuard': _strictDupeGuard,
      'showNotificationControls': _showNotificationControls,
      'autoRequestedPermission': _autoRequestedPermission,
      'showDemoTracks': _showDemoTracks,
      'activeEqId': _activeEqId,
      'likedIds': _tracks.where((t) => t.isLiked).map((t) => t.id).toList(),
      'blockedDuplicates': _blockedDuplicates.take(25).map((d) => d.toJson()).toList(),
    };
    await _bridge.saveState(jsonEncode(payload));
  }

  void setWallpaper(String id) {
    if (!WallpaperTheme.presets.any((w) => w.id == id) || _wallpaperId == id) return;
    _wallpaperId = id;
    notifyListeners();
    unawaited(_persistState());
  }

  void setUseLiquidShader(bool value) {
    _useLiquidShader = value;
    notifyListeners();
    unawaited(_persistState());
  }

  Future<void> refreshPermissionStates() async {
    if (!_bridge.isAndroid) return;
    final a = await _bridge.hasAudioPermission();
    final n = await _bridge.hasNotificationPermission();
    if (a != _hasAudioPermission || n != _hasNotificationPermission) {
      _hasAudioPermission = a;
      _hasNotificationPermission = n;
      notifyListeners();
    }
  }

  void setJellyIntensity(double value) {
    _jellyIntensity = value.clamp(0.0, 1.0);
    notifyListeners();
    unawaited(_persistState());
  }

  void setShowDemoTracks(bool value) {
    _showDemoTracks = value;
    _rebuildActiveTracks();
    notifyListeners();
    unawaited(_persistState());
  }

  Future<void> requestAllPermissions() async {
    final res = await _bridge.requestStartupPermissions();
    _hasAudioPermission = res['audio'] ?? _hasAudioPermission;
    _hasNotificationPermission = res['notification'] ?? _hasNotificationPermission;
    notifyListeners();
    if (_hasNotificationPermission) {
      unawaited(_syncSystemPlaybackUi());
    }
    if (_hasAudioPermission) {
      await runDeviceScan(silent: false);
    }
  }

  Future<void> requestNotificationPermission() async {
    final granted = await _bridge.requestNotificationPermission();
    _hasNotificationPermission = granted;
    notifyListeners();
    if (granted) {
      unawaited(_syncSystemPlaybackUi());
    } else {
      await _bridge.openNotificationSettings();
    }
  }

  Future<void> openAppSettings() async {
    await _bridge.openAppSettings();
  }

  Future<void> openNotificationSettings() async {
    await _bridge.openNotificationSettings();
  }

  Future<void> openBatterySettings() async {
    await _bridge.openBatterySettings();
  }

  void setTab(AppTab tab) {
    if (_activeTab == tab) return;
    _activeTab = tab;
    notifyListeners();
  }

  void setLibrarySubTab(int index) {
    _librarySubTab = index;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void toggleLyrics() {
    _showLyrics = !_showLyrics;
    notifyListeners();
  }

  void setLanguage(String lang) {
    if (_language == lang) return;
    _language = lang;
    notifyListeners();
    unawaited(_persistState());
  }

  void toggleLanguage() => setLanguage(isFa ? 'en' : 'fa');

  void setUsePersianDigits(bool value) {
    _usePersianDigits = value;
    notifyListeners();
    unawaited(_persistState());
  }

  void setGlassBlurSigma(double value) {
    _glassBlurSigma = value.clamp(8.0, 22.0);
    notifyListeners();
    unawaited(_persistState());
  }

  void setAmbientIntensity(double value) {
    _ambientIntensity = value.clamp(0.2, 1.0);
    notifyListeners();
    unawaited(_persistState());
  }

  void setAutoWatchEnabled(bool value) {
    _autoWatchEnabled = value;
    notifyListeners();
    unawaited(_persistState());
  }

  void setStrictDupeGuard(bool value) {
    _strictDupeGuard = value;
    notifyListeners();
    unawaited(_persistState());
  }

  void setEqPreset(String id) {
    _activeEqId = id;
    notifyListeners();
    unawaited(_persistState());
  }

  void setShowNotificationControls(bool value) {
    _showNotificationControls = value;
    notifyListeners();
    unawaited(_syncSystemPlaybackUi());
    unawaited(_persistState());
  }

  Future<void> fetchOnlineLyricsForCurrent() async {
    if (_isFetchingLyrics) return;
    _isFetchingLyrics = true;
    notifyListeners();
    final t = currentTrack;
    final res = await _bridge.fetchOnlineLyrics(
      title: t.title,
      artist: t.artist,
      durationMs: t.durationMs,
    );
    final rawItems = (res?['items'] as List?) ?? [];
    final rawLines = (res?['lines'] as List?)?.map((e) => e.toString()).toList() ?? [];
    if (res?['ok'] == true && (rawItems.isNotEmpty || rawLines.isNotEmpty)) {
      if (rawItems.isNotEmpty) {
        _syncedLyricsCache[t.id] = rawItems
            .whereType<Map>()
            .map((e) => LyricLine.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      } else {
        _onlineLyricsCache[t.id] = rawLines;
      }
      _showToast(s.t('lyrics_loaded_toast'));
    } else {
      _showToast(s.t('lyrics_offline_toast'));
    }
    _isFetchingLyrics = false;
    notifyListeners();
  }

  Future<void> seekToMs(int ms) async {
    final dur = currentTrack.durationMs;
    _positionMs = dur > 0 ? ms.clamp(0, dur) : ms.clamp(0, 35999000);
    notifyListeners();
    unawaited(_syncSystemPlaybackUi());
    if (_bridge.isAndroid && currentTrack.isLocal) {
      await _bridge.seekTo(_positionMs);
    }
  }

  Future<void> playTrack(int index, {bool openPlayer = false}) async {
    if (_tracks.isEmpty) return;
    final clamped = index.clamp(0, _tracks.length - 1);
    _currentIndex = clamped;
    _positionMs = 0;
    _isPlaying = true;
    _tracks[clamped] = _tracks[clamped].copyWith(playCount: _tracks[clamped].playCount + 1);
    if (openPlayer) _activeTab = AppTab.player;
    notifyListeners();
    unawaited(_syncSystemPlaybackUi());

    final t = _tracks[clamped];
    if (_bridge.isAndroid) {
      await _bridge.playSource(
        contentUri: t.contentUri,
        assetPath: t.audioAsset,
        looping: !t.isLocal,
        startPosMs: 0,
      );
    }
  }

  Future<void> playTrackById(String id, {bool openPlayer = false}) async {
    final idx = _tracks.indexWhere((t) => t.id == id);
    if (idx >= 0) {
      await playTrack(idx, openPlayer: openPlayer);
    }
  }

  Future<void> togglePlayPause() async {
    _isPlaying = !_isPlaying;
    notifyListeners();
    unawaited(_syncSystemPlaybackUi());
    if (_bridge.isAndroid) {
      if (_isPlaying) {
        final t = currentTrack;
        await _bridge.playSource(
          contentUri: t.contentUri,
          assetPath: t.audioAsset,
          looping: !t.isLocal,
          startPosMs: t.isLocal ? _positionMs : 0,
        );
      } else {
        await _bridge.pause();
      }
    }
  }

  Future<void> seekToProgress(double p) async {
    final clamped = p.clamp(0.0, 1.0);
    _positionMs = (currentTrack.durationMs * clamped).round();
    notifyListeners();
    if (_bridge.isAndroid && currentTrack.isLocal) {
      await _bridge.seekTo(_positionMs);
    }
  }

  Future<void> nextTrack() async {
    if (_tracks.isEmpty) return;
    if (_shuffle && _tracks.length > 1) {
      var next = _rng.nextInt(_tracks.length);
      if (next == _currentIndex) next = (next + 1) % _tracks.length;
      await playTrack(next);
      return;
    }
    final next = (_currentIndex + 1) % _tracks.length;
    await playTrack(next);
  }

  Future<void> previousTrack() async {
    if (_tracks.isEmpty) return;
    if (_positionMs > 4000) {
      _positionMs = 0;
      notifyListeners();
      if (_bridge.isAndroid && currentTrack.isLocal) {
        await _bridge.seekTo(0);
      }
      return;
    }
    final prev = (_currentIndex - 1 + _tracks.length) % _tracks.length;
    await playTrack(prev);
  }

  void toggleShuffle() {
    _shuffle = !_shuffle;
    notifyListeners();
  }

  void cycleTrackRepeatMode() {
    switch (_repeatMode) {
      case TrackRepeatMode.off:
        _repeatMode = TrackRepeatMode.all;
        break;
      case TrackRepeatMode.all:
        _repeatMode = TrackRepeatMode.one;
        break;
      case TrackRepeatMode.one:
        _repeatMode = TrackRepeatMode.off;
        break;
    }
    notifyListeners();
  }

  void toggleLike(String trackId) {
    final idx = _tracks.indexWhere((t) => t.id == trackId);
    if (idx < 0) return;
    final nextLiked = !_tracks[idx].isLiked;
    _tracks[idx] = _tracks[idx].copyWith(isLiked: nextLiked);
    _showToast(s.t(nextLiked ? 'added_to_favorites' : 'removed_from_favorites'));
    notifyListeners();
    unawaited(_persistState());
  }

  void createCustomPlaylist(String name) {
    final clean = name.trim();
    if (clean.isEmpty) return;
    _customPlaylists.insert(
      0,
      SmartPlaylist(
        id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
        titleFa: clean,
        titleEn: clean,
        subtitleFa: 'پلی‌لیست شخصی',
        subtitleEn: 'Custom Playlist',
        icon: Icons.queue_music_rounded,
        accentColor: currentTrack.primaryColor,
        trackIds: [currentTrack.id],
        isAuto: false,
      ),
    );
    notifyListeners();
  }

  Future<void> runDeviceScan({bool silent = false, bool fromAutoStart = false}) async {
    if (_isScanning) return;
    _isScanning = true;
    notifyListeners();

    if (_bridge.isAndroid) {
      final granted = _hasAudioPermission || await _bridge.requestAudioPermission();
      _hasAudioPermission = granted;
      if (!granted) {
        _isScanning = false;
        _hasScannedOnce = true;
        if (!silent) _showToast(s.t('perm_needed_msg'));
        notifyListeners();
        return;
      }

      final res = await _bridge.scanDeviceAudio(strictDupe: _strictDupeGuard);
      _hasScannedOnce = true;
      if (res != null) {
        final rawTracks = (res['tracks'] as List?) ?? [];
        final rawDupes = (res['blockedDuplicates'] as List?) ?? [];
        final extracted = (res['extractedCovers'] as num?)?.toInt() ?? 0;

        _mediaStoreCount = (res['mediaStoreCount'] as num?)?.toInt() ?? 0;
        _filesQueryCount = (res['filesQueryCount'] as num?)?.toInt() ?? 0;
        _directScanCount = (res['directScanCount'] as num?)?.toInt() ?? 0;
        _volumeCount = (res['volumeCount'] as num?)?.toInt() ?? 1;
        _androidSdk = (res['androidSdk'] as num?)?.toInt() ?? 0;
        _lastScanError = res['errorMessage']?.toString();

        final palette = [
          (const Color(0xFF7B3FE4), const Color(0xFF28194E)),
          (const Color(0xFF198A82), const Color(0xFF0E2C47)),
          (const Color(0xFFBE3E7E), const Color(0xFF3E184E)),
          (const Color(0xFF2F69C8), const Color(0xFF14213D)),
          (const Color(0xFFC98A3A), const Color(0xFF472C34)),
        ];
        final fallbackCovers = [
          'assets/covers/cover_bloom.jpg',
          'assets/covers/cover_desert.jpg',
          'assets/covers/cover_monolith.jpg',
          'assets/covers/cover_aurora.jpg',
          'assets/covers/cover_prism.jpg',
          'assets/covers/cover_horizon.jpg',
        ];

        final prevLikes = _tracks.where((t) => t.isLiked).map((t) => t.id).toSet();
        final prevPlayCounts = {for (final t in _tracks) t.id: t.playCount};
        final prevLocalIds = _localTracks.map((t) => t.id).toSet();
        final refreshedLocal = <Track>[];

        for (var i = 0; i < rawTracks.length; i++) {
          final map = Map<String, dynamic>.from(rawTracks[i] as Map);
          final id = map['id']?.toString() ?? 'local_$i';
          final col = palette[i % palette.length];
          final title = map['title']?.toString() ?? 'Untitled';
          final artist = map['artist']?.toString() ?? 'Unknown Artist';
          final album = map['album']?.toString() ?? 'Single';
          final genre = map['genre']?.toString() ?? 'Pop';
          final addedMs = (map['addedAtMs'] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch;
          final addedAt = DateTime.fromMillisecondsSinceEpoch(addedMs);
          final isNewItem = !prevLocalIds.contains(id) ||
              DateTime.now().difference(addedAt).inDays <= 7;

          refreshedLocal.add(
            Track(
              id: id,
              title: title,
              titleFa: title,
              artist: artist,
              artistFa: artist,
              album: album,
              albumFa: album,
              genre: genre,
              genreFa: AppStrings.mapGenre(genre, true),
              durationMs: (map['durationMs'] as num?)?.toInt() ?? 0,
              coverAsset: fallbackCovers[i % fallbackCovers.length],
              coverFilePath: map['coverFilePath']?.toString(),
              contentUri: map['contentUri']?.toString(),
              primaryColor: col.$1,
              secondaryColor: col.$2,
              qualityBadge: map['qualityBadge']?.toString() ?? 'MP3 · Local',
              fingerprint: map['fingerprint']?.toString() ?? 'LOC$i',
              addedAt: addedAt,
              playCount: prevPlayCounts[id] ?? 0,
              isLiked: prevLikes.contains(id),
              isNew: isNewItem,
              isLocal: true,
              matchScore: 86 + (i % 13),
            ),
          );
        }

        final foundNow = refreshedLocal.length;
        final wasEmpty = _localTracks.isEmpty;
        _localTracks = refreshedLocal;

        if (foundNow > 0) {
          // Automatically focus real phone library on first successful scan!
          if (wasEmpty) {
            _showDemoTracks = false;
          }
          _newAddedCount = foundNow;
          _extractedCoversCount = extracted;
          _rebuildActiveTracks(resetCurrentIfChanged: wasEmpty);
          unawaited(_syncSystemPlaybackUi());
        }

        final parsedDupes = rawDupes
            .whereType<Map>()
            .map((e) => BlockedDuplicate.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        if (parsedDupes.isNotEmpty) {
          _blockedDuplicates = parsedDupes;
        } else if (foundNow > 0) {
          _blockedDuplicates = [];
        }

        _isScanning = false;
        if (!silent) {
          if (foundNow > 0) {
            _showToast(
              '${AppStrings.formatDigits('$foundNow', usePersianDigits)} ${s.t('found_local_toast')}',
            );
          } else if (!fromAutoStart) {
            _showToast(s.t('no_local_found_toast'));
          }
        }
        notifyListeners();
        unawaited(_persistState());
        return;
      }
    } else {
      await Future.delayed(const Duration(milliseconds: 950));
    }

    _isScanning = false;
    if (!silent) _showToast(s.t('scan_complete_msg'));
    notifyListeners();
    unawaited(_persistState());
  }

  void simulateDuplicateOrDiscovery() {
    _simTestStep++;
    if (_simTestStep.isOdd) {
      // Simulate duplicate interception
      final target = _tracks[_rng.nextInt(_tracks.length)];
      final dup = BlockedDuplicate(
        id: 'sim_dup_${DateTime.now().millisecondsSinceEpoch}',
        title: '${target.title} (Copy)',
        artist: target.artist,
        reasonKey: _simTestStep % 4 == 1 ? 'hash_match' : 'meta_match',
        matchedTitle: target.title,
        fingerprint: target.fingerprint,
        detectedAt: DateTime.now(),
      );
      _blockedDuplicates = [dup, ..._blockedDuplicates];
      _showToast('${s.t('dupe_blocked_toast')} ${target.displayTitle(isFa)}');
    } else {
      // Simulate newly discovered track auto-added and categorized
      final newTrack = Track(
        id: 'auto_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Moonlight Prism #$_simTestStep',
        titleFa: 'منشور مهتاب $_simTestStep',
        artist: 'Kian Mehr',
        artistFa: 'کیان مهر',
        album: 'Night Glass',
        albumFa: 'شیشه‌ی شب',
        genre: 'Ambient',
        genreFa: 'امبینت و آرامش‌بخش',
        durationMs: 189000,
        coverAsset: 'assets/covers/cover_prism.jpg',
        audioAsset: 'assets/audio/ambient_monolith.wav',
        primaryColor: const Color(0xFF7B3FE4),
        secondaryColor: const Color(0xFF1A3A6A),
        qualityBadge: 'FLAC · 24-bit',
        fingerprint: 'NEW${DateTime.now().millisecondsSinceEpoch.toString().substring(4)}',
        addedAt: DateTime.now(),
        isNew: true,
        matchScore: 97,
      );
      _tracks = [newTrack, ..._tracks];
      _currentIndex = (_currentIndex + 1).clamp(0, _tracks.length - 1);
      _newAddedCount += 1;
      _extractedCoversCount += 1;
      _showToast('${s.t('new_added_toast')} ${newTrack.displayTitle(isFa)}');
    }
    notifyListeners();
    unawaited(_persistState());
  }

  List<Track> get filteredTracks {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return _tracks;
    return _tracks.where((t) {
      return t.title.toLowerCase().contains(q) ||
          t.titleFa.toLowerCase().contains(q) ||
          t.artist.toLowerCase().contains(q) ||
          t.artistFa.toLowerCase().contains(q) ||
          t.album.toLowerCase().contains(q) ||
          t.albumFa.toLowerCase().contains(q) ||
          t.genre.toLowerCase().contains(q) ||
          t.genreFa.toLowerCase().contains(q);
    }).toList();
  }

  Map<String, List<Track>> get tracksByArtist {
    final map = <String, List<Track>>{};
    for (final t in filteredTracks) {
      final k = t.displayArtist(isFa);
      map.putIfAbsent(k, () => []).add(t);
    }
    return map;
  }

  Map<String, List<Track>> get tracksByAlbum {
    final map = <String, List<Track>>{};
    for (final t in filteredTracks) {
      final k = t.displayAlbum(isFa);
      map.putIfAbsent(k, () => []).add(t);
    }
    return map;
  }

  Map<String, List<Track>> get tracksByGenre {
    final map = <String, List<Track>>{};
    for (final t in filteredTracks) {
      final k = t.displayGenre(isFa);
      map.putIfAbsent(k, () => []).add(t);
    }
    return map;
  }

  List<SmartPlaylist> get smartPlaylists {
    final newlyAdded = _tracks.where((t) => t.isNew).toList()
      ..sort((a, b) => b.addedAt.compareTo(a.addedAt));
    final favorites = _tracks.where((t) => t.isLiked).toList();
    final mostPlayed = [..._tracks]..sort((a, b) => b.playCount.compareTo(a.playCount));
    final smartMix = [..._tracks]..sort((a, b) => b.matchScore.compareTo(a.matchScore));

    return [
      SmartPlaylist(
        id: 'auto_new',
        titleFa: 'تازه‌اضافه‌شده‌ها',
        titleEn: 'Newly Discovered',
        subtitleFa: 'ساخت خودکار از آخرین اسکن',
        subtitleEn: 'Auto-built from latest scans',
        icon: Icons.auto_awesome_rounded,
        accentColor: const Color(0xFF69D2FF),
        trackIds: (newlyAdded.isNotEmpty ? newlyAdded : _tracks.take(4).toList())
            .map((t) => t.id)
            .toList(),
      ),
      SmartPlaylist(
        id: 'auto_mix',
        titleFa: 'میکس هوشمند امروز',
        titleEn: 'Daily Smart Mix',
        subtitleFa: 'بر اساس هم‌خوانی سبک و ریتم',
        subtitleEn: 'Curated by genre & mood',
        icon: Icons.graphic_eq_rounded,
        accentColor: const Color(0xFFB36CFF),
        trackIds: smartMix.take(6).map((t) => t.id).toList(),
      ),
      SmartPlaylist(
        id: 'auto_top',
        titleFa: 'پرپخش‌ترین‌ها',
        titleEn: 'Most Played',
        subtitleFa: 'آثار محبوب شنیداری شما',
        subtitleEn: 'Your highest replay tracks',
        icon: Icons.local_fire_department_rounded,
        accentColor: const Color(0xFFFF8C5A),
        trackIds: mostPlayed.take(6).map((t) => t.id).toList(),
      ),
      SmartPlaylist(
        id: 'auto_fav',
        titleFa: 'علاقه‌مندی‌ها',
        titleEn: 'Favorites',
        subtitleFa: 'آهنگ‌های نشان‌شده با قلب',
        subtitleEn: 'Tracks saved with love',
        icon: Icons.favorite_rounded,
        accentColor: const Color(0xFFFF5E97),
        trackIds: favorites.map((t) => t.id).toList(),
      ),
      ..._customPlaylists,
    ];
  }

  List<Track> get similarTracks {
    final active = currentTrack;
    final others = _tracks.where((t) => t.id != active.id).toList();
    others.sort((a, b) => b.matchScore.compareTo(a.matchScore));
    return [active, ...others.take(6)];
  }

  List<Track> get upNextQueue {
    if (_tracks.length <= 1) return [];
    final list = <Track>[];
    for (var i = 1; i < _tracks.length; i++) {
      list.add(_tracks[(_currentIndex + i) % _tracks.length]);
    }
    return list;
  }

  Timer? _sleepTimer;
  int _sleepTimerMinutes = 0;

  int get sleepTimerMinutes => _sleepTimerMinutes;

  void setSleepTimer(int minutes) {
    _sleepTimer?.cancel();
    _sleepTimerMinutes = minutes;
    if (minutes <= 0) {
      _showToast(s.t('sleep_off_toast'));
      notifyListeners();
      return;
    }
    _showToast(
      '${s.t('sleep_set_toast')} ${AppStrings.formatDigits('$minutes', usePersianDigits)} ${s.t('sleep_min')}',
    );
    _sleepTimer = Timer(Duration(minutes: minutes), () {
      _sleepTimerMinutes = 0;
      if (_isPlaying) {
        unawaited(togglePlayPause());
      } else {
        notifyListeners();
      }
    });
    notifyListeners();
  }

  void playNextInQueue(String trackId) {
    if (_tracks.length <= 1) return;
    final idx = _tracks.indexWhere((t) => t.id == trackId);
    if (idx < 0 || idx == _currentIndex) return;
    final item = _tracks.removeAt(idx);
    if (idx < _currentIndex) _currentIndex -= 1;
    final insertAt = (_currentIndex + 1).clamp(0, _tracks.length);
    _tracks.insert(insertAt, item);
    _showToast(s.t('play_next_added'));
    notifyListeners();
  }

  void reorderQueue(int oldQueueIndex, int newQueueIndex) {
    if (_tracks.length <= 2) return;
    final queue = upNextQueue;
    if (oldQueueIndex < 0 || oldQueueIndex >= queue.length) return;
    newQueueIndex = newQueueIndex.clamp(0, queue.length - 1);
    final moved = queue.removeAt(oldQueueIndex);
    queue.insert(newQueueIndex, moved);
    final current = _tracks[_currentIndex];
    _tracks = [current, ...queue];
    _currentIndex = 0;
    notifyListeners();
  }

  void _showToast(String msg) {
    _toastTimer?.cancel();
    _toastMessage = msg;
    notifyListeners();
    _toastTimer = Timer(const Duration(seconds: 3), () {
      _toastMessage = null;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _eventSub?.cancel();
    _simTimer?.cancel();
    _toastTimer?.cancel();
    _sleepTimer?.cancel();
    super.dispose();
  }
}
