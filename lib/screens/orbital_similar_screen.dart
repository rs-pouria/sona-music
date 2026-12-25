import 'dart:math';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../l10n/app_strings.dart';
import '../models/music_models.dart';
import '../state/app_controller.dart';
import '../theme/glass_widgets.dart';

/// Curved orbital smart discovery screen with true keyed continuous arc animations,
/// vertical swipe navigation, jelly tap physics, and zero-lag Liquid/Soft Opal rings.
class OrbitalSimilarScreen extends StatefulWidget {
  final AppController controller;

  const OrbitalSimilarScreen({super.key, required this.controller});

  @override
  State<OrbitalSimilarScreen> createState() => _OrbitalSimilarScreenState();
}

class _OrbitalSimilarScreenState extends State<OrbitalSimilarScreen> {
  String? _focusedTrackId;
  double _dragAccumY = 0;

  @override
  void initState() {
    super.initState();
    final list = widget.controller.similarTracks;
    if (list.isNotEmpty) {
      _focusedTrackId = list.first.id;
    }
  }

  void _stepFocus(List<Track> list, int delta) {
    if (list.isEmpty) return;
    final currentIdx = _resolveFocusIndex(list);
    final nextIdx = (currentIdx + delta).clamp(0, list.length - 1);
    if (nextIdx == currentIdx) return;
    HapticFeedback.selectionClick();
    setState(() {
      _focusedTrackId = list[nextIdx].id;
    });
  }

  int _resolveFocusIndex(List<Track> list) {
    if (_focusedTrackId != null) {
      final idx = list.indexWhere((t) => t.id == _focusedTrackId);
      if (idx >= 0) return idx;
    }
    return min(2, list.length - 1);
  }

  /// Evaluate exact (x, y) point along the sweeping quadratic bezier orbital arc for t in [-0.35..1.35].
  Offset _arcPoint(double w, double h, bool isFa, double t) {
    final p0 = Offset(isFa ? w * 0.64 : w * 0.36, -h * 0.02);
    final p1 = Offset(isFa ? w * 0.08 : w * 0.92, h * 0.44);
    final p2 = Offset(isFa ? w * 0.64 : w * 0.36, h * 0.92);
    final u = 1.0 - t;
    final x = u * u * p0.dx + 2 * u * t * p1.dx + t * t * p2.dx;
    final y = u * u * p0.dy + 2 * u * t * p1.dy + t * t * p2.dy;
    return Offset(x, y);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final s = c.s;
    final list = c.similarTracks;
    if (list.isEmpty) return const SizedBox.shrink();

    final focusIdx = _resolveFocusIndex(list);
    final focusedTrack = list[focusIdx];
    final style = SonaGlassConfig.materialStyle;
    final isLiquid = style == GlassMaterialStyle.liquid;
    final isSoft = style == GlassMaterialStyle.soft;

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        final isFa = c.isFa;
        final heroDisc = min(w * 0.40, 158.0);

        // Sort nodes so focused disc always renders cleanly on top without clipping neighbors
        final drawOrder = List<int>.generate(list.length, (i) => i)
          ..sort((a, b) => (b - focusIdx).abs().compareTo((a - focusIdx).abs()));

        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onVerticalDragStart: (_) => _dragAccumY = 0,
          onVerticalDragUpdate: (d) => _dragAccumY += d.delta.dy,
          onVerticalDragEnd: (d) {
            final vel = d.primaryVelocity ?? 0;
            if (_dragAccumY < -40 || vel < -380) {
              _stepFocus(list, 1);
            } else if (_dragAccumY > 40 || vel > 380) {
              _stepFocus(list, -1);
            }
            _dragAccumY = 0;
          },
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Sweeping glowing orbital bezier path behind discs
              Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(
                    size: Size(w, h),
                    painter: _OrbitArcPainter(
                      isFa: isFa,
                      accentColor: focusedTrack.primaryColor,
                      softMode: isSoft,
                    ),
                  ),
                ),
              ),

              // Top close button
              Positioned(
                top: 12,
                right: isFa ? null : 18,
                left: isFa ? 18 : null,
                child: GlassIconButton(
                  icon: Icons.close_rounded,
                  size: 42,
                  iconSize: 21,
                  onTap: () => c.setTab(AppTab.player),
                ),
              ),

              // Animated editorial side label & focused track details
              Positioned(
                top: h * 0.31,
                left: isFa ? null : 20,
                right: isFa ? 20 : null,
                child: SizedBox(
                  width: w * 0.37,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.t('similar'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.w500,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 10),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, anim) => FadeTransition(
                          opacity: anim,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, 0.14),
                              end: Offset.zero,
                            ).animate(anim),
                            child: child,
                          ),
                        ),
                        child: Column(
                          key: ValueKey('meta_${focusedTrack.id}'),
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                color: focusedTrack.primaryColor.withValues(alpha: isSoft ? 0.30 : 0.34),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: isLiquid ? 0.38 : 0.22),
                                  width: 0.85,
                                ),
                              ),
                              child: Text(
                                '${AppStrings.formatDigits('${focusedTrack.matchScore}%', c.usePersianDigits)} ${s.t('similar_match')}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              focusedTrack.displayTitle(isFa),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${focusedTrack.displayArtist(isFa)} · ${focusedTrack.displayGenre(isFa)}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.68),
                                fontSize: 12.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      GlassCard(
                        borderRadius: 22,
                        tintColor: focusedTrack.primaryColor,
                        fillOpacity: 0.18,
                        borderOpacity: 0.30,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                        onTap: () => c.playTrackById(focusedTrack.id, openPlayer: true),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 19),
                            const SizedBox(width: 4),
                            Text(
                              s.t('listen_now'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Keyed floating orbital album art discs — TRUE smooth curve travel on every switch!
              ...drawOrder.map((i) {
                final track = list[i];
                final rel = i - focusIdx; // 0 = centered hero peak
                final absRel = rel.abs();
                final isFocused = rel == 0;

                // Map relative index smoothly along the bezier curve [0.10..0.90]
                final t = (0.48 + rel * 0.19).clamp(-0.18, 1.18);
                final pos = _arcPoint(w, h, isFa, t);
                final ringBox = heroDisc + 38.0;
                final targetScale = isFocused
                    ? 1.0
                    : absRel == 1
                        ? 0.50
                        : absRel == 2
                            ? 0.36
                            : 0.24;
                final targetOpacity = isFocused
                    ? 1.0
                    : absRel == 1
                        ? 0.92
                        : absRel == 2
                            ? 0.68
                            : 0.0;

                return AnimatedPositioned(
                  key: ValueKey('orbit_disc_${track.id}'),
                  duration: const Duration(milliseconds: 440),
                  curve: Curves.easeOutCubic,
                  left: pos.dx - ringBox / 2,
                  top: pos.dy - ringBox / 2,
                  child: IgnorePointer(
                    ignoring: absRel > 2,
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 300),
                      opacity: targetOpacity,
                      child: AnimatedScale(
                        duration: const Duration(milliseconds: 420),
                        curve: Curves.easeOutBack,
                        scale: targetScale,
                        child: IosPressScale(
                          pressedScale: 0.90,
                          onTap: () {
                            if (isFocused) {
                              c.playTrackById(track.id, openPlayer: true);
                            } else {
                              HapticFeedback.selectionClick();
                              setState(() => _focusedTrackId = track.id);
                            }
                          },
                          child: SizedBox(
                            width: ringBox,
                            height: ringBox,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // Fast Liquid/Soft Opal concentric glass halo (ZERO nested BackdropFilter!)
                                AnimatedOpacity(
                                  duration: const Duration(milliseconds: 300),
                                  opacity: isFocused ? 1.0 : 0.0,
                                  child: Container(
                                    width: ringBox,
                                    height: ringBox,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: RadialGradient(
                                        colors: [
                                          Colors.black.withValues(alpha: isSoft ? 0.30 : 0.42),
                                          Color.lerp(
                                            track.primaryColor,
                                            Colors.white,
                                            isSoft ? 0.45 : 0.16,
                                          )!
                                              .withValues(alpha: isSoft ? 0.28 : 0.22),
                                          Colors.white.withValues(
                                            alpha: isLiquid ? 0.32 : (isSoft ? 0.20 : 0.24),
                                          ),
                                        ],
                                        stops: const [0.54, 0.82, 1.0],
                                      ),
                                      border: Border.all(
                                        color: isLiquid
                                            ? const Color(0xFFC2F0FF).withValues(alpha: 0.62)
                                            : Colors.white.withValues(alpha: isSoft ? 0.28 : 0.40),
                                        width: isLiquid ? 1.5 : 1.0,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: track.primaryColor.withValues(alpha: 0.56),
                                          blurRadius: 34,
                                          spreadRadius: 2,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: isFocused ? 0.46 : 0.24),
                                      width: isFocused ? 1.6 : 1.2,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.46),
                                        blurRadius: 18,
                                      ),
                                    ],
                                  ),
                                  child: TrackCover(
                                    track: track,
                                    size: heroDisc,
                                    circular: true,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),

              // Smooth bottom hint pill above floating dock
              Positioned(
                left: 24,
                right: 24,
                bottom: 102,
                child: Center(
                  child: GlassCard(
                    borderRadius: 18,
                    fillOpacity: 0.08,
                    borderOpacity: 0.14,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    child: Text(
                      s.t('orbital_hint'),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.68),
                        fontSize: 11.2,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _OrbitArcPainter extends CustomPainter {
  final bool isFa;
  final Color accentColor;
  final bool softMode;

  _OrbitArcPainter({
    required this.isFa,
    required this.accentColor,
    required this.softMode,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final path = Path()
      ..moveTo(isFa ? w * 0.64 : w * 0.36, -h * 0.02)
      ..quadraticBezierTo(
        isFa ? w * 0.08 : w * 0.92,
        h * 0.44,
        isFa ? w * 0.64 : w * 0.36,
        h * 0.92,
      );

    final fillPath = Path.from(path);
    if (!isFa) {
      fillPath.lineTo(-20, h);
      fillPath.lineTo(-20, -20);
    } else {
      fillPath.lineTo(w + 20, h);
      fillPath.lineTo(w + 20, -20);
    }
    fillPath.close();

    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.015),
            accentColor.withValues(alpha: softMode ? 0.16 : 0.13),
            Colors.black.withValues(alpha: 0.05),
          ],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = accentColor.withValues(alpha: softMode ? 0.30 : 0.38)
        ..style = PaintingStyle.stroke
        ..strokeWidth = softMode ? 8 : 5.5
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, softMode ? 12 : 7),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white.withValues(alpha: softMode ? 0.16 : 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = softMode ? 1.0 : 1.4,
    );
  }

  @override
  bool shouldRepaint(covariant _OrbitArcPainter old) =>
      old.isFa != isFa || old.accentColor != accentColor || old.softMode != softMode;
}
