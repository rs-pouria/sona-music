import 'dart:math';
import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../models/music_models.dart';
import 'file_image_helper.dart';

/// Global runtime multiplier for iOS 26 Liquid Glass semi-jelly elasticity (0.0 = calm, 1.0 = lush jelly)
class JellyConfig {
  static double intensity = 0.82;
}

/// Fluid iOS 26 semi-jelly press feedback with anisotropic squish-and-stretch spring rebound
class IosPressScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final bool enableHaptic;

  const IosPressScale({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.93,
    this.enableHaptic = true,
  });

  @override
  State<IosPressScale> createState() => _IosPressScaleState();
}

class _IosPressScaleState extends State<IosPressScale>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _setPressed(bool v) {
    if (_pressed == v) return;
    setState(() => _pressed = v);
    if (!v) {
      _ctrl.forward(from: 0.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final k = JellyConfig.intensity.clamp(0.0, 1.0);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onTap != null ? (_) => _setPressed(true) : null,
      onTapUp: widget.onTap != null
          ? (_) {
              _setPressed(false);
              if (widget.enableHaptic) HapticFeedback.lightImpact();
              widget.onTap?.call();
            }
          : null,
      onTapCancel: () => _setPressed(false),
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, child) {
          double sx = 1.0;
          double sy = 1.0;
          if (_pressed) {
            final depth = (1.0 - widget.pressedScale) * (0.55 + 0.65 * k);
            // Semi-jelly squish: compress vertically slightly more and widen horizontally!
            sx = 1.0 + depth * 0.42;
            sy = 1.0 - depth * 1.15;
          } else if (_ctrl.isAnimating || _ctrl.value > 0 && _ctrl.value < 1) {
            final t = _ctrl.value;
            final decay = exp(-6.2 * t);
            final wave = sin(t * pi * 3.2) * decay * 0.068 * k;
            sx = 1.0 - wave * 0.72;
            sy = 1.0 + wave;
          }
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.diagonal3Values(sx, sy, 1.0),
            child: child,
          );
        },
        child: widget.child,
      ),
    );
  }
}

class AmbientAuroraBackground extends StatefulWidget {
  final Color primaryColor;
  final Color secondaryColor;
  final double intensity;
  final bool isPlaying;
  final Widget child;

  const AmbientAuroraBackground({
    super.key,
    required this.primaryColor,
    required this.secondaryColor,
    required this.intensity,
    this.isPlaying = true,
    required this.child,
  });

  @override
  State<AmbientAuroraBackground> createState() => _AmbientAuroraBackgroundState();
}

class _AmbientAuroraBackgroundState extends State<AmbientAuroraBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breathCtrl;

  @override
  void initState() {
    super.initState();
    _breathCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _breathCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final k = widget.intensity.clamp(0.15, 1.0);
    if (widget.isPlaying) {
      if (!_breathCtrl.isAnimating) _breathCtrl.repeat(reverse: true);
    } else {
      if (_breathCtrl.isAnimating) _breathCtrl.stop();
    }

    return Stack(
      children: [
        const Positioned.fill(
          child: ColoredBox(color: Color(0xFF030306)),
        ),
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _breathCtrl,
            builder: (_, _) {
              final drift = sin(_breathCtrl.value * 2 * pi);
              final driftCos = cos(_breathCtrl.value * 2 * pi);
              return Stack(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.easeOutCubic,
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment(0.12 * drift, -0.78 + 0.06 * driftCos),
                        radius: 1.18 + 0.08 * drift,
                        colors: [
                          widget.primaryColor.withValues(alpha: 0.78 * k),
                          widget.secondaryColor.withValues(alpha: 0.38 * k),
                          const Color(0xFF030306).withValues(alpha: 0.0),
                        ],
                        stops: const [0.0, 0.48, 1.0],
                      ),
                    ),
                  ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 1100),
                    curve: Curves.easeOutCubic,
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment(0.72 - 0.16 * driftCos, 0.38 + 0.10 * drift),
                        radius: 0.96,
                        colors: [
                          widget.secondaryColor.withValues(alpha: 0.32 * k),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 1200),
                    curve: Curves.easeOutCubic,
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment(-0.78 + 0.12 * drift, 0.12 - 0.08 * driftCos),
                        radius: 0.85,
                        colors: [
                          widget.primaryColor.withValues(alpha: 0.20 * k),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white.withValues(alpha: 0.045 * k),
                  Colors.transparent,
                  const Color(0xFF020205).withValues(alpha: 0.88),
                ],
                stops: const [0.0, 0.40, 1.0],
              ),
            ),
          ),
        ),
        Positioned.fill(child: widget.child),
      ],
    );
  }
}

/// Subtle progressive vertical dissolve so scrolling content melts softly under iOS floating glass bars
class ProgressiveBottomEdgeFade extends StatelessWidget {
  final double height;

  const ProgressiveBottomEdgeFade({super.key, this.height = 175});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              const Color(0xFF040408).withValues(alpha: 0.45),
              const Color(0xFF040408).withValues(alpha: 0.86),
            ],
            stops: const [0.0, 0.52, 1.0],
          ),
        ),
      ),
    );
  }
}

class GlassCard extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final double blurSigma;
  final EdgeInsetsGeometry? padding;
  final Color? tintColor;
  final double fillOpacity;
  final double borderOpacity;
  final VoidCallback? onTap;

  const GlassCard({
    super.key,
    required this.child,
    this.borderRadius = 24,
    this.blurSigma = 24,
    this.padding,
    this.tintColor,
    this.fillOpacity = 0.075,
    this.borderOpacity = 0.16,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tint = tintColor ?? Colors.white;
    final bodyOpacity = (fillOpacity * 0.92).clamp(0.055, 0.28);
    final rimBright = (borderOpacity * 1.95).clamp(0.18, 0.44);
    final rimMid = (borderOpacity * 0.72).clamp(0.08, 0.20);
    final rimLow = (borderOpacity * 0.42).clamp(0.06, 0.14);

    final box = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            // Dual-edge optical refraction rim
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: rimBright),
                tint.withValues(alpha: rimMid),
                Colors.white.withValues(alpha: rimLow),
                Colors.white.withValues(alpha: rimMid * 1.25),
              ],
              stops: const [0.0, 0.34, 0.70, 1.0],
            ),
          ),
          padding: const EdgeInsets.all(0.95),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(max(0, borderRadius - 1)),
            child: Stack(
              children: [
                // Uniform airy frosted glass body (zero dark half-band artifacts!)
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          tint.withValues(alpha: bodyOpacity + 0.055),
                          const Color(0xFF151423).withValues(alpha: 0.34),
                          const Color(0xFF0E0D19).withValues(alpha: 0.46),
                        ],
                        stops: const [0.0, 0.42, 1.0],
                      ),
                    ),
                  ),
                ),
                // Curved top optical specular catchlight (iOS 26 Liquid Glass lens sheen!)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 36,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white.withValues(alpha: 0.14),
                            Colors.white.withValues(alpha: 0.03),
                            Colors.transparent,
                          ],
                          stops: const [0.0, 0.45, 1.0],
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: padding ?? EdgeInsets.zero,
                  child: child,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (onTap == null) return box;
    return IosPressScale(
      pressedScale: 0.96,
      onTap: onTap,
      child: box,
    );
  }
}

class GlassIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final double size;
  final double iconSize;
  final Color? iconColor;
  final bool active;
  final Color? accentColor;

  const GlassIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.size = 42,
    this.iconSize = 20,
    this.iconColor,
    this.active = false,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final accent = accentColor ?? const Color(0xFFB388FF);
    return GlassCard(
      borderRadius: size / 2,
      blurSigma: 18,
      tintColor: active ? accent : Colors.white,
      fillOpacity: active ? 0.22 : 0.08,
      borderOpacity: active ? 0.42 : 0.16,
      onTap: onTap,
      child: SizedBox(
        width: size,
        height: size,
        child: Icon(
          icon,
          size: iconSize,
          color: iconColor ?? (active ? Colors.white : Colors.white.withValues(alpha: 0.88)),
        ),
      ),
    );
  }
}

class TrackCover extends StatelessWidget {
  final Track track;
  final double size;
  final double borderRadius;
  final bool circular;

  const TrackCover({
    super.key,
    required this.track,
    required this.size,
    this.borderRadius = 14,
    this.circular = false,
  });

  @override
  Widget build(BuildContext context) {
    final assetImg = Image.asset(
      track.coverAsset,
      width: size,
      height: size,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [track.primaryColor, track.secondaryColor]),
        ),
      ),
    );

    final content = (track.coverFilePath != null && track.coverFilePath!.isNotEmpty)
        ? Stack(
            fit: StackFit.expand,
            children: [
              assetImg,
              buildLocalCoverImage(track.coverFilePath!, BoxFit.cover),
            ],
          )
        : assetImg;

    if (circular) {
      return ClipOval(
        child: SizedBox(width: size, height: size, child: content),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(width: size, height: size, child: content),
    );
  }
}

class AnimatedEqualizerBars extends StatefulWidget {
  final bool playing;
  final Color color;
  final double height;

  const AnimatedEqualizerBars({
    super.key,
    required this.playing,
    this.color = Colors.white,
    this.height = 16,
  });

  @override
  State<AnimatedEqualizerBars> createState() => _AnimatedEqualizerBarsState();
}

class _AnimatedEqualizerBarsState extends State<AnimatedEqualizerBars>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, _) {
        final t = _ctrl.value * 2 * pi;
        final heights = widget.playing
            ? [
                0.35 + 0.55 * (0.5 + 0.5 * sin(t)),
                0.30 + 0.68 * (0.5 + 0.5 * sin(t + 1.8)),
                0.28 + 0.52 * (0.5 + 0.5 * sin(t + 3.4)),
                0.32 + 0.60 * (0.5 + 0.5 * sin(t + 4.9)),
              ]
            : [0.3, 0.5, 0.35, 0.25];
        return SizedBox(
          height: widget.height,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(4, (i) {
              return Container(
                width: 2.6,
                height: widget.height * heights[i],
                margin: const EdgeInsets.symmetric(horizontal: 1.2),
                decoration: BoxDecoration(
                  color: widget.color,
                  borderRadius: BorderRadius.circular(2),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}

/// Floating glass mini-player stacked gracefully above the glass pill bottom dock
class FloatingGlassMiniPlayer extends StatelessWidget {
  final Track track;
  final bool isFa;
  final bool isPlaying;
  final double progress;
  final double blurSigma;
  final VoidCallback onTap;
  final VoidCallback onTogglePlay;
  final VoidCallback onNext;

  const FloatingGlassMiniPlayer({
    super.key,
    required this.track,
    required this.isFa,
    required this.isPlaying,
    required this.progress,
    required this.blurSigma,
    required this.onTap,
    required this.onTogglePlay,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final alignStart = isFa ? Alignment.bottomRight : Alignment.bottomLeft;
    return IosPressScale(
      pressedScale: 0.96,
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: Container(
            height: 68,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.34),
                  track.primaryColor.withValues(alpha: 0.24),
                  Colors.white.withValues(alpha: 0.14),
                ],
              ),
            ),
            padding: const EdgeInsets.all(0.95),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(27),
              child: Stack(
                children: [
                  // Uniform airy tinted Liquid Glass base (zero harsh vertical split!)
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            track.primaryColor.withValues(alpha: 0.20),
                            const Color(0xFF161526).withValues(alpha: 0.56),
                            const Color(0xFF0E0D19).withValues(alpha: 0.72),
                          ],
                          stops: const [0.0, 0.45, 1.0],
                        ),
                      ),
                    ),
                  ),
                  // Top optical curved lens sheen
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: 24,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.white.withValues(alpha: 0.16),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Sleek glowing hairline progress rail along bottom edge
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 0,
                    child: Container(
                      height: 2.6,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: Align(
                        alignment: alignStart,
                        child: FractionallySizedBox(
                          widthFactor: progress.clamp(0.02, 1.0),
                          heightFactor: 1.0,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(2),
                              gradient: LinearGradient(
                                colors: [
                                  track.primaryColor.withValues(alpha: 0.9),
                                  Colors.white,
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: track.primaryColor.withValues(alpha: 0.8),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: track.primaryColor.withValues(alpha: 0.45),
                                blurRadius: 14,
                              ),
                            ],
                          ),
                          child: TrackCover(track: track, size: 46, borderRadius: 14),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                track.displayTitle(isFa),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  AnimatedEqualizerBars(
                                    playing: isPlaying,
                                    color: const Color(0xFF9BE6FF),
                                    height: 11,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      track.displayArtist(isFa),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Colors.white.withValues(alpha: 0.68),
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        IosPressScale(
                          pressedScale: 0.84,
                          onTap: onTogglePlay,
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.14),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.22),
                                width: 0.8,
                              ),
                            ),
                            child: Icon(
                              isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        IosPressScale(
                          pressedScale: 0.84,
                          onTap: onNext,
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: Icon(
                              isFa ? Icons.skip_previous_rounded : Icons.skip_next_rounded,
                              color: Colors.white.withValues(alpha: 0.92),
                              size: 25,
                            ),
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
      ),
    );
  }
}

/// iOS 26 Liquid Glass morphing pill dock with a sliding translucent jelly bubble lens
class FloatingGlassDock extends StatelessWidget {
  final AppTab activeTab;
  final Track currentTrack;
  final double blurSigma;
  final ValueChanged<AppTab> onSelect;

  const FloatingGlassDock({
    super.key,
    required this.activeTab,
    required this.currentTrack,
    required this.blurSigma,
    required this.onSelect,
  });

  int _tabIndex(AppTab tab) {
    switch (tab) {
      case AppTab.home:
        return 0;
      case AppTab.library:
        return 1;
      case AppTab.player:
        return 2;
      case AppTab.similar:
        return 3;
      case AppTab.smartGuard:
        return 4;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final idx = _tabIndex(activeTab);
    final alignX = -1.0 + (idx / 4.0) * 2.0; // -1..1 in logical order
    final physicalAlignX = isRtl ? -alignX : alignX;
    final accent = currentTrack.primaryColor;

    return ClipRRect(
      borderRadius: BorderRadius.circular(36),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Container(
          height: 68,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(36),
            // Luminous dual-edge glass refraction border
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.36),
                accent.withValues(alpha: 0.22),
                Colors.white.withValues(alpha: 0.14),
              ],
            ),
          ),
          padding: const EdgeInsets.all(1.0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(35),
            child: Stack(
              children: [
                // Uniform deep translucent frosted pill body
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withValues(alpha: 0.13),
                          const Color(0xFF131222).withValues(alpha: 0.64),
                          const Color(0xFF0A0914).withValues(alpha: 0.80),
                        ],
                      ),
                    ),
                  ),
                ),
                // Top curved specular glass reflection
                Positioned(
                  top: 0,
                  left: 16,
                  right: 16,
                  height: 22,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white.withValues(alpha: 0.18),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                // Sliding Liquid Jelly Bubble Lens — exact sub-pixel centered over each of 5 equal slots!
                if (activeTab != AppTab.player)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    child: AnimatedAlign(
                      duration: const Duration(milliseconds: 420),
                      curve: Curves.easeOutBack,
                      alignment: Alignment(physicalAlignX, 0),
                      child: FractionallySizedBox(
                        widthFactor: 0.20,
                        child: Center(
                          child: Container(
                            width: 56,
                            height: 48,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(25),
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.white.withValues(alpha: 0.26),
                                  accent.withValues(alpha: 0.22),
                                ],
                              ),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.34),
                                width: 0.9,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: accent.withValues(alpha: 0.42),
                                  blurRadius: 16,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Center(
                          child: _DockIcon(
                            icon: activeTab == AppTab.home ? Icons.home_rounded : Icons.home_outlined,
                            active: activeTab == AppTab.home,
                            onTap: () => onSelect(AppTab.home),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: _DockIcon(
                            icon: activeTab == AppTab.library
                                ? Icons.library_music_rounded
                                : Icons.queue_music_rounded,
                            active: activeTab == AppTab.library,
                            onTap: () => onSelect(AppTab.library),
                          ),
                        ),
                      ),
                      // Central Luminous Jelly Artwork Orb -> Now Playing
                      Expanded(
                        child: Center(
                          child: IosPressScale(
                            pressedScale: 0.85,
                            onTap: () {
                              HapticFeedback.mediumImpact();
                              onSelect(AppTab.player);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 320),
                              curve: Curves.easeOutBack,
                              width: activeTab == AppTab.player ? 50 : 46,
                              height: activeTab == AppTab.player ? 50 : 46,
                              padding: const EdgeInsets.all(2.5),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: activeTab == AppTab.player
                                      ? [Colors.white, accent.withValues(alpha: 0.95)]
                                      : [
                                          accent.withValues(alpha: 0.88),
                                          Colors.white.withValues(alpha: 0.44),
                                        ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: accent.withValues(
                                      alpha: activeTab == AppTab.player ? 0.80 : 0.46,
                                    ),
                                    blurRadius: activeTab == AppTab.player ? 22 : 14,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                              child: TrackCover(track: currentTrack, size: 44, circular: true),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: _DockIcon(
                            icon: Icons.graphic_eq_rounded,
                            active: activeTab == AppTab.similar,
                            onTap: () => onSelect(AppTab.similar),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: _DockIcon(
                            icon: activeTab == AppTab.smartGuard
                                ? Icons.tune_rounded
                                : Icons.tune_outlined,
                            active: activeTab == AppTab.smartGuard,
                            onTap: () => onSelect(AppTab.smartGuard),
                          ),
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
  }
}

class _DockIcon extends StatelessWidget {
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _DockIcon({
    required this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return IosPressScale(
      pressedScale: 0.84,
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: SizedBox(
        width: 52,
        height: 52,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: active ? 1.12 : 1.0,
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutBack,
              child: Icon(
                icon,
                size: 24,
                color: active ? Colors.white : Colors.white.withValues(alpha: 0.56),
              ),
            ),
            const SizedBox(height: 3),
            AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              width: active ? 5 : 0,
              height: active ? 5 : 0,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.9),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
