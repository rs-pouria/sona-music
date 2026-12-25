import 'dart:async';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../l10n/app_strings.dart';
import '../models/music_models.dart';
import '../state/app_controller.dart';
import '../theme/glass_widgets.dart';

class NowPlayingScreen extends StatefulWidget {
  final AppController controller;

  const NowPlayingScreen({super.key, required this.controller});

  @override
  State<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends State<NowPlayingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spinCtrl;
  final ScrollController _lyricsScrollCtrl = ScrollController();
  double _dragAccum = 0;
  double _dismissOffsetY = 0;
  bool _isDraggingDismiss = false;
  bool _lyricsUserScrolling = false;
  int _lastScrolledLyricIdx = -1;
  Timer? _lyricsResumeTimer;

  @override
  void initState() {
    super.initState();
    _spinCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 26),
    )..repeat();
  }

  @override
  void dispose() {
    _lyricsResumeTimer?.cancel();
    _lyricsScrollCtrl.dispose();
    _spinCtrl.dispose();
    super.dispose();
  }

  void _maybeAutoScrollLyrics(int activeIdx, int totalLines, double viewportHeight) {
    if (!widget.controller.showLyrics || _lyricsUserScrolling) return;
    if (activeIdx == _lastScrolledLyricIdx) return;
    _lastScrolledLyricIdx = activeIdx;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_lyricsScrollCtrl.hasClients || _lyricsUserScrolling) return;
      const avgItemExtent = 48.0;
      final target = (activeIdx * avgItemExtent) - (viewportHeight * 0.34);
      final maxExtent = _lyricsScrollCtrl.position.maxScrollExtent;
      final clamped = target.clamp(0.0, maxExtent);
      _lyricsScrollCtrl.animateTo(
        clamped,
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeOutCubic,
      );
    });
  }

  void _openSleepTimerSheet(BuildContext context) {
    final c = widget.controller;
    final s = c.s;
    const presets = [0, 15, 30, 45, 60];
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Directionality(
        textDirection: c.isFa ? TextDirection.rtl : TextDirection.ltr,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: GlassCard(
            borderRadius: 28,
            blurSigma: 28,
            fillOpacity: 0.16,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.34),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Icon(Icons.bedtime_rounded, color: Color(0xFFB388FF), size: 22),
                    const SizedBox(width: 8),
                    Text(
                      s.t('sleep_timer'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...presets.map((minVal) {
                  final isSelected = c.sleepTimerMinutes == minVal;
                  final label = minVal == 0
                      ? s.t('sleep_off')
                      : '${AppStrings.formatDigits('$minVal', c.usePersianDigits)} ${s.t('sleep_min')}';
                  return ListTile(
                    dense: true,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    tileColor: isSelected ? Colors.white.withValues(alpha: 0.12) : Colors.transparent,
                    title: Text(
                      label,
                      style: TextStyle(
                        color: isSelected ? const Color(0xFFB388FF) : Colors.white,
                        fontSize: 14.5,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(Icons.check_rounded, color: Color(0xFFB388FF), size: 20)
                        : null,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      c.setSleepTimer(minVal);
                      Navigator.pop(ctx);
                    },
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openQueueSheet(BuildContext context) {
    final c = widget.controller;
    final s = c.s;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) {
            final queue = c.upNextQueue;
            return Directionality(
              textDirection: c.isFa ? TextDirection.rtl : TextDirection.ltr,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
                  child: Container(
                    height: MediaQuery.of(sheetCtx).size.height * 0.68,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0A0812).withValues(alpha: 0.86),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: 12),
                        Container(
                          width: 42,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                          child: Row(
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.t('next_songs'),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    s.t('reorder_hint'),
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.48),
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                              const Spacer(),
                              GlassIconButton(
                                icon: Icons.close_rounded,
                                size: 36,
                                iconSize: 18,
                                onTap: () => Navigator.pop(sheetCtx),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: ReorderableListView.builder(
                            buildDefaultDragHandles: false,
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                            itemCount: queue.length,
                            proxyDecorator: (child, index, animation) {
                              return Material(
                                color: Colors.transparent,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.10),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
                                  ),
                                  child: child,
                                ),
                              );
                            },
                            onReorderItem: (oldIndex, newIndex) {
                              HapticFeedback.selectionClick();
                              c.reorderQueue(oldIndex, newIndex);
                              setSheetState(() {});
                            },
                            itemBuilder: (_, i) {
                              final t = queue[i];
                              return ListTile(
                                key: ValueKey('queue_${t.id}'),
                                contentPadding:
                                    const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                leading: TrackCover(track: t, size: 46, borderRadius: 12),
                                title: Text(
                                  t.displayTitle(c.isFa),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                subtitle: Text(
                                  t.displayArtist(c.isFa),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.56),
                                    fontSize: 12.5,
                                  ),
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      AppStrings.formatDuration(t.durationMs, c.usePersianDigits),
                                      style: TextStyle(
                                        color: Colors.white.withValues(alpha: 0.58),
                                        fontSize: 12,
                                        fontFeatures: const [FontFeature.tabularFigures()],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    ReorderableDragStartListener(
                                      index: i,
                                      child: Padding(
                                        padding: const EdgeInsets.all(4),
                                        child: Icon(
                                          Icons.drag_handle_rounded,
                                          color: Colors.white.withValues(alpha: 0.42),
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                onTap: () {
                                  Navigator.pop(sheetCtx);
                                  c.playTrackById(t.id);
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _openOptionsMenu(BuildContext context) {
    final c = widget.controller;
    final s = c.s;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Directionality(
        textDirection: c.isFa ? TextDirection.rtl : TextDirection.ltr,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: GlassCard(
            borderRadius: 28,
            blurSigma: 28,
            fillOpacity: 0.14,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.lyrics_rounded, color: Colors.white),
                  title: Text(s.t('lyrics'), style: const TextStyle(color: Colors.white)),
                  onTap: () {
                    Navigator.pop(ctx);
                    c.toggleLyrics();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.bedtime_rounded, color: Color(0xFFB388FF)),
                  title: Text(s.t('sleep_timer'), style: const TextStyle(color: Colors.white)),
                  trailing: Text(
                    c.sleepTimerMinutes > 0
                        ? '${AppStrings.formatDigits('${c.sleepTimerMinutes}', c.usePersianDigits)} ${s.t('sleep_min')}'
                        : s.t('sleep_off'),
                    style: TextStyle(
                      color: c.sleepTimerMinutes > 0
                          ? const Color(0xFFB388FF)
                          : Colors.white.withValues(alpha: 0.52),
                      fontSize: 12.5,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    _openSleepTimerSheet(context);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.language_rounded, color: Colors.white),
                  title: Text(
                    c.isFa ? 'Switch to English (LTR)' : 'تغییر به زبان فارسی (RTL)',
                    style: const TextStyle(color: Colors.white),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    c.toggleLanguage();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.graphic_eq_rounded, color: Colors.white),
                  title: Text(s.t('eq_title'), style: const TextStyle(color: Colors.white)),
                  subtitle: Text(
                    c.activeEq.name(c.isFa),
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 12),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    c.setTab(AppTab.smartGuard);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.radar_rounded, color: Color(0xFF69D2FF)),
                  title: Text(s.t('similar'), style: const TextStyle(color: Colors.white)),
                  onTap: () {
                    Navigator.pop(ctx);
                    c.setTab(AppTab.similar);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _handleOrbScrub(Offset localPos, double size) {
    final center = Offset(size / 2, size / 2);
    final dx = localPos.dx - center.dx;
    final dy = localPos.dy - center.dy;
    var angle = atan2(dy, dx); // -pi..pi
    // Progress starts at bottom-left/left-bottom and sweeps clockwise around bottom/left -> matching reference!
    var normalized = (angle - pi * 0.5) / (2 * pi);
    if (normalized < 0) normalized += 1.0;
    widget.controller.seekToProgress(normalized);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final s = c.s;
    final track = c.currentTrack;
    final tracks = c.tracks;
    final prevTrack = tracks[(c.currentIndex - 1 + tracks.length) % tracks.length];
    final nextTrack = tracks[(c.currentIndex + 1) % tracks.length];
    final nextQueueItem = c.upNextQueue.isNotEmpty ? c.upNextQueue.first : nextTrack;

    if (c.isPlaying && SonaGlassConfig.isForeground) {
      if (!_spinCtrl.isAnimating) _spinCtrl.repeat();
    } else {
      if (_spinCtrl.isAnimating) _spinCtrl.stop();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final orbSize = min(w * 0.72, 296.0);

        final dismissProgress = (_dismissOffsetY / 320.0).clamp(0.0, 1.0);
        final dismissScale = 1.0 - (dismissProgress * 0.06);
        final dismissOpacity = 1.0 - (dismissProgress * 0.35);

        return AnimatedContainer(
          duration: _isDraggingDismiss ? Duration.zero : const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(0, _dismissOffsetY, 0)
            ..scaleByDouble(dismissScale, dismissScale, 1.0, 1.0),
          transformAlignment: Alignment.topCenter,
          child: Opacity(
            opacity: dismissOpacity,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 112),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight - 112),
                child: Column(
                  children: [
                    // Top minimal bar: chevron, centered pill handle, options menu (vertical drag-to-dismiss!)
                    GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onVerticalDragStart: (_) {
                        setState(() => _isDraggingDismiss = true);
                      },
                      onVerticalDragUpdate: (d) {
                        if (d.delta.dy > 0 || _dismissOffsetY > 0) {
                          setState(() {
                            _dismissOffsetY = (_dismissOffsetY + d.delta.dy).clamp(0.0, 260.0);
                          });
                        }
                      },
                      onVerticalDragEnd: (d) {
                        final shouldDismiss =
                            _dismissOffsetY > 105 || (d.primaryVelocity ?? 0) > 620;
                        setState(() {
                          _isDraggingDismiss = false;
                          _dismissOffsetY = 0;
                        });
                        if (shouldDismiss) {
                          HapticFeedback.lightImpact();
                          c.setTab(AppTab.home);
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                        child: Row(
                          children: [
                            GlassIconButton(
                              icon: Icons.keyboard_arrow_down_rounded,
                              iconSize: 24,
                              size: 40,
                              onTap: () {
                                HapticFeedback.lightImpact();
                                c.setTab(AppTab.home);
                              },
                            ),
                            const Spacer(),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 38,
                                  height: 4.5,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.42),
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  s.t('playing_from'),
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.56),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            GlassIconButton(
                              icon: Icons.more_vert_rounded,
                              iconSize: 20,
                              size: 40,
                              onTap: () => _openOptionsMenu(context),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                // Track Title + Artist + Hi-Res Pill + Like Heart
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 26),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              track.displayTitle(c.isFa),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 29,
                                fontWeight: FontWeight.w400,
                                height: 1.18,
                                letterSpacing: -0.4,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    track.displayArtist(c.isFa),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.72),
                                      fontSize: 15,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    color: Colors.white.withValues(alpha: 0.10),
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.16),
                                      width: 0.8,
                                    ),
                                  ),
                                  child: Directionality(
                                    textDirection: TextDirection.ltr,
                                    child: Text(
                                      AppStrings.formatDigits(track.qualityBadge, c.usePersianDigits),
                                      style: TextStyle(
                                        color: Colors.white.withValues(alpha: 0.86),
                                        fontSize: 10,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: () => c.toggleLike(track.id),
                        icon: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          child: Icon(
                            track.isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            key: ValueKey(track.isLiked),
                            color: track.isLiked
                                ? const Color(0xFFFF6BA2)
                                : Colors.white.withValues(alpha: 0.82),
                            size: 28,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 26),

                // Hero Centerpiece: Orbital Glass Ring with peeking side discs OR Lyrics glass card
                if (c.showLyrics)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: SizedBox(
                      height: orbSize + 20,
                      child: GlassCard(
                        borderRadius: 30,
                        blurSigma: c.glassBlurSigma,
                        fillOpacity: 0.08,
                        padding: const EdgeInsets.all(22),
                        onTap: c.toggleLyrics,
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Icon(Icons.lyrics_rounded,
                                    size: 18, color: Colors.white.withValues(alpha: 0.85)),
                                const SizedBox(width: 7),
                                Text(
                                  s.t('lyrics'),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (c.isCurrentLyricsSynced) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      color: const Color(0xFF30D158).withValues(alpha: 0.24),
                                    ),
                                    child: Text(
                                      s.t('lyrics_synced_badge'),
                                      style: const TextStyle(
                                        color: Color(0xFF6EF594),
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                                const Spacer(),
                                IosPressScale(
                                  onTap: c.isFetchingLyrics ? null : c.fetchOnlineLyricsForCurrent,
                                  child: Container(
                                    padding:
                                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(14),
                                      color: const Color(0xFF69D2FF).withValues(alpha: 0.18),
                                      border: Border.all(
                                        color: const Color(0xFF69D2FF).withValues(alpha: 0.36),
                                        width: 0.9,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          c.isFetchingLyrics
                                              ? Icons.sync_rounded
                                              : Icons.cloud_download_outlined,
                                          size: 13.5,
                                          color: const Color(0xFF9CE8FF),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          s.t(c.isFetchingLyrics
                                              ? 'fetching_lyrics'
                                              : 'fetch_online_lyrics'),
                                          style: const TextStyle(
                                            color: Color(0xFF9CE8FF),
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                GestureDetector(
                                  onTap: c.toggleLyrics,
                                  child: Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                    color: Colors.white.withValues(alpha: 0.6),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Expanded(
                              child: LayoutBuilder(
                                builder: (ctx, lyrBox) {
                                  final lines = c.syncedLyricsForCurrentTrack();
                                  final activeIdx = c.activeLyricIndex();
                                  _maybeAutoScrollLyrics(
                                    activeIdx,
                                    lines.length,
                                    lyrBox.maxHeight,
                                  );
                                  return ShaderMask(
                                    shaderCallback: (bounds) => const LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Colors.transparent,
                                        Colors.white,
                                        Colors.white,
                                        Colors.transparent,
                                      ],
                                      stops: [0.0, 0.14, 0.84, 1.0],
                                    ).createShader(bounds),
                                    blendMode: BlendMode.dstIn,
                                    child: NotificationListener<UserScrollNotification>(
                                      onNotification: (notification) {
                                        _lyricsUserScrolling = true;
                                        _lyricsResumeTimer?.cancel();
                                        _lyricsResumeTimer = Timer(
                                          const Duration(seconds: 3),
                                          () => _lyricsUserScrolling = false,
                                        );
                                        return false;
                                      },
                                      child: ListView.builder(
                                        controller: _lyricsScrollCtrl,
                                        physics: const BouncingScrollPhysics(),
                                        padding: const EdgeInsets.symmetric(vertical: 28),
                                        itemCount: lines.length,
                                        itemBuilder: (_, i) {
                                          final line = lines[i];
                                          final isCurrent = i == activeIdx;
                                          final dist = (i - activeIdx).abs();
                                          final opacity = isCurrent
                                              ? 1.0
                                              : dist == 1
                                                  ? 0.56
                                                  : 0.28;
                                          return GestureDetector(
                                            behavior: HitTestBehavior.opaque,
                                            onTap: () {
                                              HapticFeedback.selectionClick();
                                              _lyricsUserScrolling = false;
                                              _lastScrolledLyricIdx = -1;
                                              if (line.timeMs != null) {
                                                c.seekToMs(line.timeMs!);
                                              } else {
                                                c.seekToProgress(i / max(1, lines.length));
                                              }
                                            },
                                            child: AnimatedOpacity(
                                              duration: const Duration(milliseconds: 280),
                                              opacity: opacity,
                                              child: Padding(
                                                padding: const EdgeInsets.symmetric(vertical: 9),
                                                child: AnimatedDefaultTextStyle(
                                                  duration: const Duration(milliseconds: 280),
                                                  curve: Curves.easeOutCubic,
                                                  style: TextStyle(
                                                    fontFamily: 'Vazirmatn',
                                                    color: Colors.white,
                                                    fontSize: isCurrent ? 19.5 : 15.5,
                                                    fontWeight: isCurrent
                                                        ? FontWeight.w700
                                                        : FontWeight.w400,
                                                    height: 1.48,
                                                    shadows: isCurrent
                                                        ? [
                                                            Shadow(
                                                              color: track.primaryColor
                                                                  .withValues(alpha: 0.85),
                                                              blurRadius: 16,
                                                            ),
                                                          ]
                                                        : null,
                                                  ),
                                                  child: Text(
                                                    line.text,
                                                    textAlign: TextAlign.center,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              s.t('lyrics_tap_hint'),
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.38),
                                fontSize: 10.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  GestureDetector(
                    onHorizontalDragUpdate: (details) => _dragAccum += details.delta.dx,
                    onHorizontalDragEnd: (_) {
                      if (_dragAccum < -42) {
                        c.isFa ? c.previousTrack() : c.nextTrack();
                      } else if (_dragAccum > 42) {
                        c.isFa ? c.nextTrack() : c.previousTrack();
                      }
                      _dragAccum = 0;
                    },
                    child: SizedBox(
                      height: orbSize + 22,
                      width: double.infinity,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Peeking previous album disc on edge
                          Positioned(
                            left: -58,
                            child: Opacity(
                              opacity: 0.85,
                              child: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.5),
                                      blurRadius: 18,
                                    ),
                                  ],
                                ),
                                child: TrackCover(
                                  track: c.isFa ? nextTrack : prevTrack,
                                  size: orbSize * 0.46,
                                  circular: true,
                                ),
                              ),
                            ),
                          ),
                          // Peeking next album disc on opposite edge
                          Positioned(
                            right: -58,
                            child: Opacity(
                              opacity: 0.85,
                              child: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.5),
                                      blurRadius: 18,
                                    ),
                                  ],
                                ),
                                child: TrackCover(
                                  track: c.isFa ? prevTrack : nextTrack,
                                  size: orbSize * 0.46,
                                  circular: true,
                                ),
                              ),
                            ),
                          ),

                          // Ambient aura glow right behind frosted ring
                          Container(
                            width: orbSize * 0.96,
                            height: orbSize * 0.96,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: track.primaryColor.withValues(alpha: 0.48),
                                  blurRadius: 56,
                                  spreadRadius: 8,
                                ),
                              ],
                            ),
                          ),

                          // Interactive Frosted Glass Outer Orbital Ring + Curved Progress Arc
                          GestureDetector(
                            onTapDown: (d) => _handleOrbScrub(d.localPosition, orbSize),
                            onPanUpdate: (d) => _handleOrbScrub(d.localPosition, orbSize),
                            child: SizedBox(
                              width: orbSize,
                              height: orbSize,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  // Zero-lag Liquid & Soft Opal Glass Orbital Ring (no nested BackdropFilter!)
                                  Builder(
                                    builder: (_) {
                                      final style = SonaGlassConfig.materialStyle;
                                      final isLiquid = style == GlassMaterialStyle.liquid;
                                      final isSoft = style == GlassMaterialStyle.soft;
                                      return Container(
                                        width: orbSize,
                                        height: orbSize,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          gradient: RadialGradient(
                                            colors: [
                                              Colors.black.withValues(alpha: isSoft ? 0.34 : 0.44),
                                              Color.lerp(track.primaryColor, Colors.white, isSoft ? 0.45 : 0.16)!
                                                  .withValues(alpha: isSoft ? 0.22 : (isLiquid ? 0.16 : 0.18)),
                                              Colors.white.withValues(alpha: isLiquid ? 0.28 : (isSoft ? 0.18 : 0.20)),
                                            ],
                                            stops: const [0.54, 0.84, 1.0],
                                          ),
                                          border: Border.all(
                                            color: isLiquid
                                                ? const Color(0xFFC2F0FF).withValues(alpha: 0.56)
                                                : Colors.white.withValues(alpha: isSoft ? 0.24 : 0.36),
                                            width: isLiquid ? 1.35 : (isSoft ? 0.8 : 1.1),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                  // Progress arc painter
                                  CustomPaint(
                                    size: Size(orbSize, orbSize),
                                    painter: _OrbitalProgressPainter(
                                      progress: c.progress,
                                      accentColor: const Color(0xFF9AD9FF),
                                      glowColor: track.primaryColor,
                                    ),
                                  ),
                                  // Spinning inner circular album art
                                  RotationTransition(
                                    turns: _spinCtrl,
                                    child: Container(
                                      width: orbSize * 0.64,
                                      height: orbSize * 0.64,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withValues(alpha: 0.62),
                                            blurRadius: 24,
                                            offset: const Offset(0, 8),
                                          ),
                                        ],
                                      ),
                                      child: TrackCover(
                                        track: track,
                                        size: orbSize * 0.64,
                                        circular: true,
                                      ),
                                    ),
                                  ),
                                  // Bottom duration pill anchored cleanly inside the glass ring (matches ref!)
                                  Positioned(
                                    bottom: orbSize * 0.045,
                                    child: Container(
                                      padding:
                                          const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF06060C).withValues(alpha: 0.58),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        AppStrings.formatDuration(
                                          c.positionMs,
                                          c.usePersianDigits,
                                        ),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w500,
                                          letterSpacing: 0.5,
                                          fontFeatures: [FontFeature.tabularFigures()],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                const SizedBox(height: 10),

                // Crystal-clear horizontal Liquid Glass scrubber + tabular elapsed/total times
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          activeTrackColor: Colors.white,
                          inactiveTrackColor: Colors.white.withValues(alpha: 0.16),
                          thumbColor: Colors.white,
                          trackHeight: 3.4,
                          overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6.5),
                        ),
                        child: Slider(
                          value: c.progress.clamp(0.0, 1.0),
                          onChanged: (v) => c.seekToProgress(v),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Row(
                          children: [
                            Text(
                              AppStrings.formatDuration(c.positionMs, c.usePersianDigits),
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.72),
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                            const Spacer(),
                            Text(
                              AppStrings.formatDuration(track.durationMs, c.usePersianDigits),
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.56),
                                fontSize: 11.5,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // Crystal-clear 4-action Liquid Glass Capsule Row
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: GlassCard(
                    borderRadius: 24,
                    blurSigma: 20,
                    fillOpacity: 0.08,
                    borderOpacity: 0.18,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _MicroGlassChip(
                          icon: Icons.lyrics_outlined,
                          label: s.t('lyrics'),
                          active: c.showLyrics,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            c.toggleLyrics();
                          },
                        ),
                        _MicroGlassChip(
                          icon: Icons.blur_circular_rounded,
                          label: s.t('similar'),
                          active: false,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            c.setTab(AppTab.similar);
                          },
                        ),
                        _MicroGlassChip(
                          icon: Icons.bedtime_rounded,
                          label: c.sleepTimerMinutes > 0
                              ? '${AppStrings.formatDigits('${c.sleepTimerMinutes}', c.usePersianDigits)}′'
                              : s.t('sleep_off'),
                          active: c.sleepTimerMinutes > 0,
                          onTap: () => _openSleepTimerSheet(context),
                        ),
                        _MicroGlassChip(
                          icon: Icons.queue_music_rounded,
                          label: s.t('queue'),
                          active: false,
                          onTap: () => _openQueueSheet(context),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // Transport Controls Row: Shuffle · Prev · Play/Pause · Next · Repeat (with active dots)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () {
                              HapticFeedback.selectionClick();
                              c.toggleShuffle();
                            },
                            icon: Icon(
                              Icons.shuffle_rounded,
                              size: 22,
                              color: c.shuffle
                                  ? const Color(0xFF8BE2FF)
                                  : Colors.white.withValues(alpha: 0.68),
                            ),
                          ),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            width: c.shuffle ? 5 : 0,
                            height: c.shuffle ? 5 : 0,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFF8BE2FF),
                            ),
                          ),
                        ],
                      ),
                      IosPressScale(
                        pressedScale: 0.84,
                        onTap: () {
                          HapticFeedback.lightImpact();
                          c.isFa ? c.nextTrack() : c.previousTrack();
                        },
                        child: const Padding(
                          padding: EdgeInsets.all(8),
                          child: Icon(
                            Icons.skip_previous_rounded,
                            size: 34,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      // Luminous White Circular Play/Pause Button with Semi-Jelly Elastic Bounce
                      IosPressScale(
                        pressedScale: 0.84,
                        onTap: () {
                          HapticFeedback.mediumImpact();
                          c.togglePlayPause();
                        },
                        child: Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.white, Color(0xFFECEAF5)],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.white.withValues(alpha: 0.34),
                                blurRadius: 26,
                                spreadRadius: 2,
                              ),
                              BoxShadow(
                                color: track.primaryColor.withValues(alpha: 0.55),
                                blurRadius: 34,
                              ),
                            ],
                          ),
                          child: Icon(
                            c.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                            color: const Color(0xFF0A0A10),
                            size: 36,
                          ),
                        ),
                      ),
                      IosPressScale(
                        pressedScale: 0.84,
                        onTap: () {
                          HapticFeedback.lightImpact();
                          c.isFa ? c.previousTrack() : c.nextTrack();
                        },
                        child: const Padding(
                          padding: EdgeInsets.all(8),
                          child: Icon(
                            Icons.skip_next_rounded,
                            size: 34,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () {
                              HapticFeedback.selectionClick();
                              c.cycleTrackRepeatMode();
                            },
                            icon: Icon(
                              c.repeatMode == TrackRepeatMode.one
                                  ? Icons.repeat_one_rounded
                                  : Icons.repeat_rounded,
                              size: 22,
                              color: c.repeatMode != TrackRepeatMode.off
                                  ? const Color(0xFF8BE2FF)
                                  : Colors.white.withValues(alpha: 0.68),
                            ),
                          ),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            width: c.repeatMode != TrackRepeatMode.off ? 5 : 0,
                            height: c.repeatMode != TrackRepeatMode.off ? 5 : 0,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFF8BE2FF),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // Next Songs peek card (Matches reference image 1!)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: () => _openQueueSheet(context),
                        child: Row(
                          children: [
                            Text(
                              s.t('next_songs'),
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: 16.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const Spacer(),
                            AnimatedEqualizerBars(
                              playing: c.isPlaying,
                              color: Colors.white.withValues(alpha: 0.72),
                              height: 13,
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              c.isFa ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
                              color: Colors.white.withValues(alpha: 0.55),
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      GlassCard(
                        borderRadius: 20,
                        blurSigma: 20,
                        fillOpacity: 0.065,
                        borderOpacity: 0.12,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        onTap: () => _openQueueSheet(context),
                        child: Row(
                          children: [
                            TrackCover(track: nextQueueItem, size: 42, borderRadius: 11),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    nextQueueItem.displayTitle(c.isFa),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    nextQueueItem.displayArtist(c.isFa),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.55),
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              AppStrings.formatDuration(
                                nextQueueItem.durationMs,
                                c.usePersianDigits,
                              ),
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.65),
                                fontSize: 12.5,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MicroGlassChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _MicroGlassChip({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: IosPressScale(
        pressedScale: 0.88,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: active
                ? Colors.white.withValues(alpha: 0.22)
                : Colors.transparent,
            border: Border.all(
              color: active
                  ? Colors.white.withValues(alpha: 0.36)
                  : Colors.transparent,
              width: 0.9,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 19,
                color: active ? Colors.white : Colors.white.withValues(alpha: 0.78),
              ),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: active ? Colors.white : Colors.white.withValues(alpha: 0.68),
                  fontSize: 10.2,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrbitalProgressPainter extends CustomPainter {
  final double progress;
  final Color accentColor;
  final Color glowColor;

  _OrbitalProgressPainter({
    required this.progress,
    required this.accentColor,
    required this.glowColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.425;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawCircle(center, radius, trackPaint);

    final startAngle = pi * 0.64;
    final sweep = (progress.clamp(0.02, 1.0)) * 2 * pi;

    final glowPaint = Paint()
      ..color = glowColor.withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.5
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);
    canvas.drawArc(rect, startAngle, sweep, false, glowPaint);

    final arcPaint = Paint()
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: 2 * pi,
        colors: [accentColor, Colors.white, accentColor],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, startAngle, sweep, false, arcPaint);

    final endAngle = startAngle + sweep;
    final dot = Offset(
      center.dx + cos(endAngle) * radius,
      center.dy + sin(endAngle) * radius,
    );
    canvas.drawCircle(
      dot,
      5.2,
      Paint()
        ..color = Colors.white
        ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 4),
    );
    canvas.drawCircle(dot, 3.2, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _OrbitalProgressPainter old) =>
      old.progress != progress || old.glowColor != glowColor;
}
