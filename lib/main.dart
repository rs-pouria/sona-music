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
  runApp(const AuraGlassApp());
}

class AuraGlassApp extends StatefulWidget {
  final AppController? externalController;

  const AuraGlassApp({super.key, this.externalController});

  @override
  State<AuraGlassApp> createState() => _AuraGlassAppState();
}

class _AuraGlassAppState extends State<AuraGlassApp> {
  late final AppController _controller;
  bool _ownsController = false;

  @override
  void initState() {
    super.initState();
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
      if (kIsWeb) {
        final q = Uri.base.queryParameters;
        lang = q['lang'];
        track = int.tryParse(q['track'] ?? '');
        lyrics = q['lyrics'] == '1';
        libTab = int.tryParse(q['lib'] ?? '');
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
      unawaited(_controller.init(
        initialTab: tab,
        initialLang: lang,
        initialTrack: track,
        initialLyrics: lyrics,
        initialLibraryTab: libTab,
      ));
    }
  }

  @override
  void dispose() {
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
            scaffoldBackgroundColor: const Color(0xFF040407),
            colorScheme: const ColorScheme.dark(
              surface: Color(0xFF090710),
              primary: Color(0xFF9BE6FF),
              secondary: Color(0xFFB36CFF),
            ),
          ),
          home: AuraGlassShell(controller: _controller),
        );
      },
    );
  }
}

class AuraGlassShell extends StatefulWidget {
  final AppController controller;

  const AuraGlassShell({super.key, required this.controller});

  @override
  State<AuraGlassShell> createState() => _AuraGlassShellState();
}

class _AuraGlassShellState extends State<AuraGlassShell> {
  bool _precached = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_precached) {
      _precached = true;
      for (final t in widget.controller.tracks) {
        precacheImage(AssetImage(t.coverAsset), context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    JellyConfig.intensity = c.jellyIntensity;
    final showMiniPlayer = c.activeTab != AppTab.player && c.activeTab != AppTab.similar;

    return Directionality(
      textDirection: c.isFa ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: const Color(0xFF040407),
        body: AmbientAuroraBackground(
          primaryColor: c.currentTrack.primaryColor,
          secondaryColor: c.currentTrack.secondaryColor,
          intensity: c.ambientIntensity,
          isPlaying: c.isPlaying,
          child: SafeArea(
            bottom: false,
            child: Stack(
              children: [
                // Active Screen with smooth iOS zoom-and-fade cross-transition
                Positioned.fill(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 340),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, anim) {
                      return FadeTransition(
                        opacity: anim,
                        child: ScaleTransition(
                          scale: Tween<double>(begin: 0.965, end: 1.0).animate(anim),
                          child: child,
                        ),
                      );
                    },
                    child: KeyedSubtree(
                      key: ValueKey('${c.activeTab.name}_${c.language}'),
                      child: _buildActiveScreen(c),
                    ),
                  ),
                ),

                // Progressive bottom edge fade so lists dissolve softly beneath floating glass bars
                if (c.activeTab != AppTab.player && c.activeTab != AppTab.similar)
                  const Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: ProgressiveBottomEdgeFade(height: 180),
                  ),

                // Stacked Floating Glass Mini-Player + Floating Glass Pill Dock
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

                // Sleek Frosted Glass Toast Notification
                if (c.toastMessage != null)
                  Positioned(
                    top: 14,
                    left: 24,
                    right: 24,
                    child: IgnorePointer(
                      child: Center(
                        child: GlassCard(
                          borderRadius: 22,
                          blurSigma: 24,
                          tintColor: c.currentTrack.primaryColor,
                          fillOpacity: 0.28,
                          borderOpacity: 0.34,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.auto_awesome_rounded,
                                  color: Color(0xFF9BE6FF), size: 16),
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
