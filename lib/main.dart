import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'models/music_models.dart';
import 'screens/home_screen.dart';
import 'screens/library_screen.dart';
import 'screens/now_playing_screen.dart';
import 'screens/orbital_similar_screen.dart';
import 'screens/smart_guard_screen.dart';
import 'state/app_controller.dart';
import 'theme/glass_widgets.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  runApp(const SonaApp());
}

class SonaApp extends StatefulWidget {
  final AppController? externalController;

  const SonaApp({super.key, this.externalController});

  @override
  State<SonaApp> createState() => _SonaAppState();
}

class _SonaAppState extends State<SonaApp> with WidgetsBindingObserver {
  late final AppController _controller;
  bool _ownsController = false;
  bool _isForeground = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.externalController != null) {
      _controller = widget.externalController!;
    } else {
      _controller = AppController();
      _ownsController = true;
      AppTab? tab;
      String? lang;
      int? track;
      bool? lyrics;
      int? libTab;
      String? wallId;
      GlassMaterialStyle? glassStyle;
      if (kIsWeb) {
        final q = Uri.base.queryParameters;
        lang = q['lang'];
        track = int.tryParse(q['track'] ?? '');
        lyrics = q['lyrics'] == '1';
        libTab = int.tryParse(q['lib'] ?? '');
        wallId = q['wall'];
        switch (q['glass']) {
          case 'liquid':
            glassStyle = GlassMaterialStyle.liquid;
            break;
          case 'soft':
            glassStyle = GlassMaterialStyle.soft;
            break;
          case 'hybrid':
            glassStyle = GlassMaterialStyle.hybrid;
            break;
        }
        switch (q['tab']) {
          case 'home':
            tab = AppTab.home;
            break;
          case 'library':
            tab = AppTab.library;
            break;
          case 'similar':
            tab = AppTab.similar;
            break;
          case 'smart':
            tab = AppTab.smartGuard;
            break;
          case 'player':
            tab = AppTab.player;
            break;
        }
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        unawaited(_controller.init(
          initialTab: tab,
          initialLang: lang,
          initialTrack: track,
          initialLyrics: lyrics,
          initialLibraryTab: libTab,
          initialWallpaperId: wallId,
          initialGlassStyle: glassStyle,
        ));
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final active = state == AppLifecycleState.resumed;
    if (_isForeground != active) {
      _isForeground = active;
      SonaGlassConfig.isForeground = active;
      if (mounted) setState(() {});
    }
    if (active) {
      unawaited(_controller.refreshPermissionStates());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: _controller.isFa ? 'سُنا' : 'Sona',
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            fontFamily: 'Vazirmatn',
            scaffoldBackgroundColor: const Color(0xFF04050B),
            colorScheme: const ColorScheme.dark(
              surface: Color(0xFF090B14),
              primary: Color(0xFF9AD8FF),
              secondary: Color(0xFF7B93C8),
            ),
          ),
          home: TickerMode(
            enabled: _isForeground,
            child: SonaShell(controller: _controller),
          ),
        );
      },
    );
  }
}

class SonaShell extends StatefulWidget {
  final AppController controller;

  const SonaShell({super.key, required this.controller});

  @override
  State<SonaShell> createState() => _SonaShellState();
}

class _SonaShellState extends State<SonaShell> {
  bool _precachedInitial = false;
  Timer? _lazyPrecacheTimer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_precachedInitial) {
      _precachedInitial = true;
      // Only precache the ACTIVE wallpaper & cover on frame 1 (zero cold-start decode spike!)
      final c = widget.controller;
      precacheImage(AssetImage(c.activeWallpaper.assetPath), context);
      if (c.tracks.isNotEmpty) {
        precacheImage(AssetImage(c.currentTrack.coverAsset), context);
      }
      // Warm remaining wallpapers gently only when idle after launch
      _lazyPrecacheTimer = Timer(const Duration(milliseconds: 2600), () {
        if (!mounted || !SonaGlassConfig.isForeground) return;
        for (final w in WallpaperTheme.presets) {
          if (w.id != widget.controller.wallpaperId) {
            precacheImage(AssetImage(w.assetPath), context);
          }
        }
      });
    }
  }

  @override
  void dispose() {
    _lazyPrecacheTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    SonaGlassConfig.jellyIntensity = c.jellyIntensity;
    SonaGlassConfig.shaderEnabled = c.useLiquidShader;
    SonaGlassConfig.materialStyle = c.glassStyle;
    final showMiniPlayer = c.activeTab != AppTab.player && c.activeTab != AppTab.similar;

    return PopScope(
      canPop: c.activeTab == AppTab.home && !c.showLyrics,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (c.showLyrics) {
          c.toggleLyrics();
        } else if (c.activeTab != AppTab.home) {
          HapticFeedback.selectionClick();
          c.setTab(AppTab.home);
        }
      },
      child: Directionality(
        textDirection: c.isFa ? TextDirection.rtl : TextDirection.ltr,
        child: Scaffold(
          backgroundColor: const Color(0xFF04050B),
          body: WallpaperGlassStage(
            wallpaper: c.activeWallpaper,
            accentPrimary: c.activeTab == AppTab.player
                ? c.currentTrack.primaryColor
                : c.activeWallpaper.primaryColor,
            accentSecondary: c.activeTab == AppTab.player
                ? c.currentTrack.secondaryColor
                : c.activeWallpaper.secondaryColor,
            frostStrength: c.ambientIntensity,
            isPlaying: c.isPlaying && SonaGlassConfig.isForeground,
            useShader: c.useLiquidShader,
            child: SafeArea(
              bottom: false,
              child: Stack(
                children: [
                  // Ultra-lightweight GPU cross-fade between tabs (zero double-scale raster lag!)
                  Positioned.fill(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 190),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, anim) => FadeTransition(
                        opacity: anim,
                        child: child,
                      ),
                      child: KeyedSubtree(
                        key: ValueKey('${c.activeTab.name}_${c.language}'),
                        child: _buildActiveScreen(c),
                      ),
                    ),
                  ),

                  // Soft progressive dissolve behind floating glass chrome
                  if (showMiniPlayer)
                    const Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: ProgressiveBottomEdgeFade(height: 176),
                    ),

                  // Floating Glass Mini-Player + Morphing Liquid Jelly Dock
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 18,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (showMiniPlayer) ...[
                          FloatingGlassMiniPlayer(
                            track: c.currentTrack,
                            isFa: c.isFa,
                            isPlaying: c.isPlaying,
                            progress: c.progress,
                            blurSigma: c.glassBlurSigma,
                            onTap: () => c.setTab(AppTab.player),
                            onTogglePlay: c.togglePlayPause,
                            onNext: c.nextTrack,
                          ),
                          const SizedBox(height: 10),
                        ],
                        FloatingGlassDock(
                          activeTab: c.activeTab,
                          currentTrack: c.currentTrack,
                          blurSigma: c.glassBlurSigma,
                          onSelect: c.setTab,
                        ),
                      ],
                    ),
                  ),

                  // Sleek Floating Optical Glass Toast (zero extra BackdropFilter!)
                  if (c.toastMessage != null)
                    Positioned(
                      top: 12,
                      left: 24,
                      right: 24,
                      child: IgnorePointer(
                        child: Center(
                          child: GlassCard(
                            borderRadius: 22,
                            liveBlur: false,
                            tintColor: c.activeWallpaper.primaryColor,
                            fillOpacity: 0.24,
                            borderOpacity: 0.36,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.auto_awesome_rounded,
                                    color: Color(0xFF9AD8FF), size: 16),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    c.toastMessage!,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActiveScreen(AppController c) {
    switch (c.activeTab) {
      case AppTab.home:
        return HomeScreen(controller: c);
      case AppTab.library:
        return LibraryScreen(controller: c);
      case AppTab.player:
        return NowPlayingScreen(controller: c);
      case AppTab.similar:
        return OrbitalSimilarScreen(controller: c);
      case AppTab.smartGuard:
        return SmartGuardScreen(controller: c);
    }
  }
}
