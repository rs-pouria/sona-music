import 'dart:math';
import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import '../l10n/app_strings.dart';
import '../models/music_models.dart';
import '../state/app_controller.dart';
import '../theme/glass_widgets.dart';

/// Curved orbital smart discovery screen directly inspired by reference image 3 ("Similar")
class OrbitalSimilarScreen extends StatefulWidget {
  final AppController controller;

  const OrbitalSimilarScreen({super.key, required this.controller});

  @override
  State<OrbitalSimilarScreen> createState() => _OrbitalSimilarScreenState();
}

class _OrbitalSimilarScreenState extends State<OrbitalSimilarScreen> {
  int _focusedOrbitIndex = 2;

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final s = c.s;
    final list = c.similarTracks;
    if (list.isEmpty) return const SizedBox.shrink();

    final focusIdx = _focusedOrbitIndex.clamp(0, list.length - 1);
    final focusedTrack = list[focusIdx];

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        final isFa = c.isFa;

        // Place 5 nodes along a sweeping graceful curve
        final visibleCount = min(5, list.length);
        final startOffset = (focusIdx - 2).clamp(0, max(0, list.length - visibleCount)).toInt();

        Offset nodePosition(int slot) {
          final t = slot / max(1, visibleCount - 1); // 0..1
          final y = h * (0.13 + t * 0.62);
          final curve = sin(t * pi); // peaks at middle (slot 2)
          final baseX = isFa ? (w * 0.62 - curve * w * 0.25) : (w * 0.38 + curve * w * 0.25);
          return Offset(baseX, y);
        }

        return Stack(
          children: [
            // Sweeping glowing orbital bezier path behind nodes
            CustomPaint(
              size: Size(w, h),
              painter: _OrbitArcPainter(
                isFa: isFa,
                accentColor: focusedTrack.primaryColor,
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

            // Side "Similar / مشابه" editorial label & focused track info
            Positioned(
              top: h * 0.34,
              left: isFa ? null : 20,
              right: isFa ? 20 : null,
              child: SizedBox(
                width: w * 0.34,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.t('similar'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w400,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: focusedTrack.primaryColor.withValues(alpha: 0.28),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.22),
                          width: 0.9,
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
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${focusedTrack.displayArtist(isFa)} · ${focusedTrack.displayGenre(isFa)}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.65),
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(height: 14),
                    GlassCard(
                      borderRadius: 22,
                      blurSigma: 20,
                      fillOpacity: 0.16,
                      borderOpacity: 0.28,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      onTap: () => c.playTrackById(focusedTrack.id, openPlayer: true),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 18),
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

            // Floating orbital album art discs along the arc
            ...List.generate(visibleCount, (slot) {
              final listIndex = startOffset + slot;
              final track = list[listIndex];
              final isFocused = listIndex == focusIdx;
              final distance = (listIndex - focusIdx).abs();
              final nodeSize = isFocused
                  ? min(w * 0.40, 162.0)
                  : distance == 1
                      ? 78.0
                      : 56.0;
              final pos = nodePosition(slot);
              final ringSize = nodeSize + (isFocused ? 36 : 0);

              return AnimatedPositioned(
                duration: const Duration(milliseconds: 380),
                curve: Curves.easeOutCubic,
                left: pos.dx - ringSize / 2,
                top: pos.dy - ringSize / 2,
                child: GestureDetector(
                  onTap: () {
                    if (isFocused) {
                      c.playTrackById(track.id, openPlayer: true);
                    } else {
                      setState(() => _focusedOrbitIndex = listIndex);
                    }
                  },
                  child: SizedBox(
                    width: ringSize,
                    height: ringSize,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        if (isFocused)
                          ClipOval(
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                              child: Container(
                                width: ringSize,
                                height: ringSize,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: RadialGradient(
                                    colors: [
                                      Colors.black.withValues(alpha: 0.45),
                                      Colors.white.withValues(alpha: 0.14),
                                    ],
                                    stops: const [0.6, 1.0],
                                  ),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.28),
                                    width: 1.2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: track.primaryColor.withValues(alpha: 0.55),
                                      blurRadius: 36,
                                      spreadRadius: 4,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        AnimatedOpacity(
                          duration: const Duration(milliseconds: 280),
                          opacity: isFocused ? 1.0 : (distance == 1 ? 0.9 : 0.68),
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: isFocused ? 0.35 : 0.18),
                                width: isFocused ? 1.5 : 0.8,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.45),
                                  blurRadius: 16,
                                ),
                              ],
                            ),
                            child: TrackCover(
                              track: track,
                              size: nodeSize,
                              circular: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),

            // Hint pill above bottom nav
            Positioned(
              left: 24,
              right: 24,
              bottom: 102,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    color: Colors.white.withValues(alpha: 0.06),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
                  ),
                  child: Text(
                    s.t('orbital_hint'),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.62),
                      fontSize: 11.5,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _OrbitArcPainter extends CustomPainter {
  final bool isFa;
  final Color accentColor;

  _OrbitArcPainter({required this.isFa, required this.accentColor});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final path = Path();
    if (!isFa) {
      path.moveTo(w * 0.38, -10);
      path.quadraticBezierTo(w * 0.88, h * 0.44, w * 0.38, h * 0.94);
    } else {
      path.moveTo(w * 0.62, -10);
      path.quadraticBezierTo(w * 0.12, h * 0.44, w * 0.62, h * 0.94);
    }

    // Soft glass swath under orbit arc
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
            Colors.white.withValues(alpha: 0.02),
            accentColor.withValues(alpha: 0.14),
            Colors.black.withValues(alpha: 0.05),
          ],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = accentColor.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
  }

  @override
  bool shouldRepaint(covariant _OrbitArcPainter old) =>
      old.isFa != isFa || old.accentColor != accentColor;
}
