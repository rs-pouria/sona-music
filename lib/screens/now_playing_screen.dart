import 'dart:math';
import 'dart:ui';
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
  double _dragAccum = 0;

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
    _spinCtrl.dispose();
    super.dispose();
  }

  void _openQueueSheet(BuildContext context) {
    final c = widget.controller;
    final s = c.s;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return Directionality(
          textDirection: c.isFa ? TextDirection.rtl : TextDirection.ltr,
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
              child: Container(
                height: MediaQuery.of(ctx).size.height * 0.68,
                decoration: BoxDecoration(
                  color: const Color(0xFF0A0812).withValues(alpha: 0.84),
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
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
                      child: Row(
                        children: [
                          Text(
                            s.t('next_songs'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          GlassIconButton(
                            icon: Icons.close_rounded,
                            size: 36,
                            iconSize: 18,
                            onTap: () => Navigator.pop(ctx),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                        itemCount: c.upNextQueue.length,
                        separatorBuilder: (_, _) => Divider(
                          height: 1,
                          color: Colors.white.withValues(alpha: 0.06),
                        ),
                        itemBuilder: (_, i) {
                          final t = c.upNextQueue[i];
                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                            leading: TrackCover(track: t, size: 48, borderRadius: 12),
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
                            trailing: Text(
                              AppStrings.formatDuration(t.durationMs, c.usePersianDigits),
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.6),
                                fontSize: 12.5,
                              ),
                            ),
                            onTap: () {
                              Navigator.pop(ctx);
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

    if (c.isPlaying) {
      if (!_spinCtrl.isAnimating) _spinCtrl.repeat();
    } else {
      if (_spinCtrl.isAnimating) _spinCtrl.stop();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final orbSize = min(w * 0.72, 296.0);

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 112),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight - 112),
            child: Column(
              children: [
                // Top minimal bar: chevron, centered pill handle, options menu
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: Row(
                    children: [
                      GlassIconButton(
                        icon: Icons.keyboard_arrow_down_rounded,
                        iconSize: 24,
                        size: 40,
                        onTap: () => c.setTab(AppTab.home),
                      ),
                      const Spacer(),
                      Container(
                        width: 34,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.36),
                          borderRadius: BorderRadius.circular(2),
                        ),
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

                const SizedBox(height: 22),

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
                              child: ListView.builder(
                                physics: const BouncingScrollPhysics(),
                                itemCount: c.syncedLyricsForCurrentTrack().length,
                                itemBuilder: (_, i) {
                                  final lines = c.syncedLyricsForCurrentTrack();
                                  final line = lines[i];
                                  final activeIdx = c.activeLyricIndex();
                                  final isCurrent = i == activeIdx;
                                  final dist = (i - activeIdx).abs();
                                  final opacity = isCurrent
                                      ? 1.0
                                      : dist == 1
                                          ? 0.56
                                          : 0.30;
                                  return GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () {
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
                                            fontWeight:
                                                isCurrent ? FontWeight.w700 : FontWeight.w400,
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
                                  ClipOval(
                                    child: BackdropFilter(
                                      filter: ImageFilter.blur(
                                        sigmaX: c.glassBlurSigma,
                                        sigmaY: c.glassBlurSigma,
                                      ),
                                      child: Container(
                                        width: orbSize,
                                        height: orbSize,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          gradient: RadialGradient(
                                            colors: [
                                              Colors.black.withValues(alpha: 0.48),
                                              Colors.white.withValues(alpha: 0.10),
                                              Colors.white.withValues(alpha: 0.16),
                                            ],
                                            stops: const [0.58, 0.85, 1.0],
                                          ),
                                          border: Border.all(
                                            color: Colors.white.withValues(alpha: 0.32),
                                            width: 1.2,
                                          ),
                                        ),
                                      ),
                                    ),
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

                const SizedBox(height: 16),

                // Subtle action chips: Total time · Lyrics · Orbital Similar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _MicroGlassChip(
                        icon: Icons.lyrics_outlined,
                        label: s.t('lyrics'),
                        active: c.showLyrics,
                        onTap: c.toggleLyrics,
                      ),
                      const SizedBox(width: 10),
                      _MicroGlassChip(
                        icon: Icons.blur_circular_rounded,
                        label: s.t('similar'),
                        active: false,
                        onTap: () => c.setTab(AppTab.similar),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: Colors.white.withValues(alpha: 0.06),
                        ),
                        child: Text(
                          AppStrings.formatDuration(track.durationMs, c.usePersianDigits),
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.62),
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Transport Controls Row: Shuffle · Prev · Play/Pause · Next · Repeat
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      IconButton(
                        onPressed: c.toggleShuffle,
                        icon: Icon(
                          Icons.shuffle_rounded,
                          size: 22,
                          color: c.shuffle
                              ? const Color(0xFF8BE2FF)
                              : Colors.white.withValues(alpha: 0.68),
                        ),
                      ),
                      IconButton(
                        onPressed: c.isFa ? c.nextTrack : c.previousTrack,
                        icon: const Icon(
                          Icons.skip_previous_rounded,
                          size: 32,
                          color: Colors.white,
                        ),
                      ),
                      // Luminous White Circular Play/Pause Button (Matches reference image 1!)
                      GestureDetector(
                        onTap: c.togglePlayPause,
                        child: Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.white.withValues(alpha: 0.28),
                                blurRadius: 24,
                                spreadRadius: 2,
                              ),
                              BoxShadow(
                                color: track.primaryColor.withValues(alpha: 0.45),
                                blurRadius: 30,
                              ),
                            ],
                          ),
                          child: Icon(
                            c.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                            color: const Color(0xFF0A0A10),
                            size: 34,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: c.isFa ? c.previousTrack : c.nextTrack,
                        icon: const Icon(
                          Icons.skip_next_rounded,
                          size: 32,
                          color: Colors.white,
                        ),
                      ),
                      IconButton(
                        onPressed: c.cycleTrackRepeatMode,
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
                    ],
                  ),
                ),

                const SizedBox(height: 26),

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
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: active
              ? Colors.white.withValues(alpha: 0.22)
              : Colors.white.withValues(alpha: 0.08),
          border: Border.all(
            color: active
                ? Colors.white.withValues(alpha: 0.42)
                : Colors.white.withValues(alpha: 0.14),
            width: 0.9,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: Colors.white.withValues(alpha: 0.88)),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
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
