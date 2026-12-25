import 'dart:math';
import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../models/music_models.dart';
import 'file_image_helper.dart';

/// Fluid Apple-style spring scale press feedback with subtle haptic tap
class IosPressScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final bool enableHaptic;

  const IosPressScale({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.94,
    this.enableHaptic = true,
  });

  @override
  State<IosPressScale> createState() => _IosPressScaleState();
}

class _IosPressScaleState extends State<IosPressScale> {
  bool _pressed = false;

  void _setPressed(bool v) {
    if (_pressed == v) return;
    setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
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
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: Duration(milliseconds: _pressed ? 90 : 210),
        curve: _pressed ? Curves.easeOut : Curves.easeOutBack,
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
    final box = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: (borderOpacity * 1.45).clamp(0.08, 0.34)),
                Colors.white.withValues(alpha: borderOpacity * 0.48),
                Colors.white.withValues(alpha: borderOpacity * 0.18),
              ],
            ),
          ),
          padding: const EdgeInsets.all(0.95),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(max(0, borderRadius - 1)),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  tint.withValues(alpha: fillOpacity + 0.045),
                  const Color(0xFF0E0C16).withValues(alpha: 0.42),
                  const Color(0xFF06050B).withValues(alpha: 0.56),
                ],
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
    if (onTap == null) return box;
    return IosPressScale(
      pressedScale: 0.975,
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
    final alignStart = isFa ? Alignment.centerRight : Alignment.centerLeft;
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Container(
              height: 68,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                color: const Color(0xFF0E0C18).withValues(alpha: 0.68),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.16),
                  width: 1,
                ),
              ),
              child: Stack(
                children: [
                  // Inline translucent progress fill wash matching cover ambient color
                  Align(
                    alignment: alignStart,
                    child: FractionallySizedBox(
                      widthFactor: progress.clamp(0.0, 1.0),
                      heightFactor: 1.0,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: isFa ? Alignment.centerRight : Alignment.centerLeft,
                            end: isFa ? Alignment.centerLeft : Alignment.centerRight,
                            colors: [
                              track.primaryColor.withValues(alpha: 0.44),
                              track.primaryColor.withValues(alpha: 0.16),
                            ],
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
                                blurRadius: 12,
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
                              Text(
                                track.displayArtist(isFa),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.62),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: onTogglePlay,
                          icon: Icon(
                            isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        IconButton(
                          onPressed: onNext,
                          icon: Icon(
                            isFa ? Icons.skip_previous_rounded : Icons.skip_next_rounded,
                            color: Colors.white.withValues(alpha: 0.9),
                            size: 25,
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

/// Floating glass pill dock matching AmazingUI's 5-slot orbital orb navbar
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

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(36),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Container(
          height: 66,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(36),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withValues(alpha: 0.11),
                const Color(0xFF0A0912).withValues(alpha: 0.78),
              ],
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.16),
              width: 1.0,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _DockIcon(
                icon: activeTab == AppTab.home ? Icons.home_rounded : Icons.home_outlined,
                active: activeTab == AppTab.home,
                accent: currentTrack.primaryColor,
                onTap: () => onSelect(AppTab.home),
              ),
              _DockIcon(
                icon: activeTab == AppTab.library
                    ? Icons.library_music_rounded
                    : Icons.queue_music_rounded,
                active: activeTab == AppTab.library,
                accent: currentTrack.primaryColor,
                onTap: () => onSelect(AppTab.library),
              ),
              // Central Glowing Circular Artwork Orb -> Now Playing
              GestureDetector(
                onTap: () => onSelect(AppTab.player),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 280),
                  width: activeTab == AppTab.player ? 48 : 44,
                  height: activeTab == AppTab.player ? 48 : 44,
                  padding: const EdgeInsets.all(2.5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: activeTab == AppTab.player
                          ? [Colors.white, currentTrack.primaryColor.withValues(alpha: 0.9)]
                          : [
                              currentTrack.primaryColor.withValues(alpha: 0.8),
                              Colors.white.withValues(alpha: 0.35),
                            ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: currentTrack.primaryColor.withValues(
                          alpha: activeTab == AppTab.player ? 0.75 : 0.42,
                        ),
                        blurRadius: activeTab == AppTab.player ? 20 : 12,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: TrackCover(track: currentTrack, size: 42, circular: true),
                ),
              ),
              _DockIcon(
                icon: Icons.graphic_eq_rounded,
                active: activeTab == AppTab.similar,
                accent: currentTrack.primaryColor,
                onTap: () => onSelect(AppTab.similar),
              ),
              _DockIcon(
                icon: activeTab == AppTab.smartGuard
                    ? Icons.tune_rounded
                    : Icons.tune_outlined,
                active: activeTab == AppTab.smartGuard,
                accent: currentTrack.primaryColor,
                onTap: () {
                  HapticFeedback.selectionClick();
                  onSelect(AppTab.smartGuard);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DockIcon extends StatelessWidget {
  final IconData icon;
  final bool active;
  final Color accent;
  final VoidCallback onTap;

  const _DockIcon({
    required this.icon,
    required this.active,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 48,
        height: 48,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (active)
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      accent.withValues(alpha: 0.45),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            Icon(
              icon,
              size: 24,
              color: active ? Colors.white : Colors.white.withValues(alpha: 0.56),
            ),
          ],
        ),
      ),
    );
  }
}
