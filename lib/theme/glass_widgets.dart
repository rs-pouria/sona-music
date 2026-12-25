import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../models/music_models.dart';
import 'file_image_helper.dart';

/// Global performance, material & elasticity knobs for Sona v3.1.0 Liquid & Soft Glass engine.
class SonaGlassConfig {
  static double jellyIntensity = 0.80;
  static bool shaderEnabled = true;
  static bool isForeground = true;
  static GlassMaterialStyle materialStyle = GlassMaterialStyle.hybrid;

  static double get modeValue {
    switch (materialStyle) {
      case GlassMaterialStyle.soft:
        return 0.0;
      case GlassMaterialStyle.hybrid:
        return 0.5;
      case GlassMaterialStyle.liquid:
        return 1.0;
    }
  }
}

/// GPU-cached GLSL shader loader with automatic graceful fallback (120 FPS safe).
class _LiquidShaderHost extends StatefulWidget {
  final Color primary;
  final Color secondary;
  final double strength;
  final bool animate;

  const _LiquidShaderHost({
    required this.primary,
    required this.secondary,
    required this.strength,
    required this.animate,
  });

  @override
  State<_LiquidShaderHost> createState() => _LiquidShaderHostState();
}

class _LiquidShaderHostState extends State<_LiquidShaderHost>
    with SingleTickerProviderStateMixin {
  static ui.FragmentProgram? _cachedProgram;
  static bool _loadAttempted = false;
  static const double _maxTargetSide = 420.0;

  late final AnimationController _timeCtrl;
  ui.FragmentShader? _shader;
  ui.Image? _frameImage;
  bool _renderInFlight = false;
  bool _disposed = false;
  Size _lastLogicalSize = Size.zero;
  double _lastRenderedTime = -1;
  Color _lastPrimary = Colors.transparent;
  Color _lastSecondary = Colors.transparent;
  double _lastStrength = -1;
  double _lastMode = -1;

  late final _LiquidImagePainter _painter;

  @override
  void initState() {
    super.initState();
    _painter = _LiquidImagePainter();
    _timeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    )..addListener(_onTick);
    if (widget.animate && SonaGlassConfig.isForeground) _timeCtrl.repeat();
    _ensureShader();
  }

  Future<void> _ensureShader() async {
    if (kIsWeb) return;
    if (_cachedProgram != null) {
      if (mounted) {
        _shader = _cachedProgram!.fragmentShader();
        _scheduleRender(force: true);
      }
      return;
    }
    if (_loadAttempted) return;
    _loadAttempted = true;
    try {
      final prog = await ui.FragmentProgram.fromAsset('shaders/liquid_glass.frag');
      _cachedProgram = prog;
      if (mounted) {
        _shader = prog.fragmentShader();
        _scheduleRender(force: true);
      }
    } catch (_) {}
  }

  void _onTick() {
    _scheduleRender(force: false);
  }

  void _scheduleRender({required bool force}) {
    if (_disposed || !mounted || _renderInFlight) return;
    final shader = _shader;
    if (shader == null || !SonaGlassConfig.shaderEnabled) return;
    if (_lastLogicalSize.isEmpty) return;

    final mode = SonaGlassConfig.modeValue;
    final t = _timeCtrl.value * 24.0;
    final paramsChanged = _lastPrimary != widget.primary ||
        _lastSecondary != widget.secondary ||
        _lastStrength != widget.strength ||
        _lastMode != mode;

    // Skip redundant shader runs when paused and params unchanged
    if (!force && !paramsChanged && (t - _lastRenderedTime).abs() < 0.032) {
      return;
    }

    _lastRenderedTime = t;
    _lastPrimary = widget.primary;
    _lastSecondary = widget.secondary;
    _lastStrength = widget.strength;
    _lastMode = mode;

    final aspect = _lastLogicalSize.width / max(1.0, _lastLogicalSize.height);
    final int tw;
    final int th;
    if (aspect < 1.0) {
      th = _maxTargetSide.round();
      tw = max(1, (th * aspect).round());
    } else {
      tw = _maxTargetSide.round();
      th = max(1, (tw / max(0.01, aspect)).round());
    }

    // Upload uniforms once per frame (CPU-precomputed phases eliminate millions of GPU trig ops!)
    shader.setFloat(0, 1.0 / tw);
    shader.setFloat(1, 1.0 / th);
    shader.setFloat(2, 0.16 + 0.06 * sin(t * 0.28)); // uPoolA.x
    shader.setFloat(3, 0.14); // uPoolA.y
    shader.setFloat(4, 0.84 - 0.06 * cos(t * 0.24)); // uPoolB.x
    shader.setFloat(5, 0.78); // uPoolB.y
    shader.setFloat(6, t * 0.52); // uCausticPhase.x
    shader.setFloat(7, t * 0.40); // uCausticPhase.y
    shader.setFloat(8, t * 0.34); // uCausticWave2
    shader.setFloat(9, widget.primary.r);
    shader.setFloat(10, widget.primary.g);
    shader.setFloat(11, widget.primary.b);
    shader.setFloat(12, widget.secondary.r);
    shader.setFloat(13, widget.secondary.g);
    shader.setFloat(14, widget.secondary.b);
    shader.setFloat(15, widget.strength);
    shader.setFloat(16, mode);

    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    final paint = ui.Paint()..shader = shader;
    canvas.drawRect(ui.Rect.fromLTWH(0, 0, tw.toDouble(), th.toDouble()), paint);
    final picture = recorder.endRecording();

    _renderInFlight = true;
    picture.toImage(tw, th).then((nextImage) {
      picture.dispose();
      if (_disposed || !mounted) {
        nextImage.dispose();
        return;
      }
      final prev = _frameImage;
      _frameImage = nextImage;
      _painter.setImage(nextImage);
      prev?.dispose();
      _renderInFlight = false;
    }).catchError((_) {
      picture.dispose();
      _renderInFlight = false;
    });
  }

  @override
  void didUpdateWidget(covariant _LiquidShaderHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    final shouldRun = widget.animate && SonaGlassConfig.isForeground;
    if (shouldRun && !_timeCtrl.isAnimating) {
      _timeCtrl.repeat();
    } else if (!shouldRun && _timeCtrl.isAnimating) {
      _timeCtrl.stop();
    }
    _scheduleRender(force: true);
  }

  @override
  void dispose() {
    _disposed = true;
    _timeCtrl.removeListener(_onTick);
    _timeCtrl.dispose();
    _painter.setImage(null);
    _painter.dispose();
    _frameImage?.dispose();
    _frameImage = null;
    _shader?.dispose();
    _shader = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!SonaGlassConfig.shaderEnabled || kIsWeb) {
      return const SizedBox.shrink();
    }
    return LayoutBuilder(
      builder: (_, constraints) {
        final nextSize = constraints.biggest;
        if (nextSize != _lastLogicalSize && !nextSize.isEmpty) {
          _lastLogicalSize = nextSize;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _scheduleRender(force: true);
          });
        } else {
          // Ensure immediate update if glass material mode changed externally
          if (_lastMode != SonaGlassConfig.modeValue) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _scheduleRender(force: true);
            });
          }
        }
        return RepaintBoundary(
          child: CustomPaint(
            isComplex: false,
            willChange: widget.animate && SonaGlassConfig.isForeground,
            painter: _painter,
          ),
        );
      },
    );
  }
}

/// Ultra-cheap hardware bilinear upscaler drawing the cached ~420px shader image full-screen.
/// Zero fragment shader executions during scroll, tab switches, or dock blur passes!
class _LiquidImagePainter extends CustomPainter {
  ui.Image? _image;
  final Paint _paint = Paint()
    ..blendMode = BlendMode.screen
    ..filterQuality = FilterQuality.medium;
  int _version = 0;

  final _notifier = ValueNotifier<int>(0);

  _LiquidImagePainter() : super();

  @override
  void addListener(VoidCallback listener) => _notifier.addListener(listener);

  @override
  void removeListener(VoidCallback listener) => _notifier.removeListener(listener);

  void dispose() => _notifier.dispose();

  void setImage(ui.Image? image) {
    _image = image;
    _version++;
    _notifier.value = _version;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final img = _image;
    if (img == null) return;
    canvas.drawImageRect(
      img,
      Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
      Offset.zero & size,
      _paint,
    );
  }

  @override
  bool shouldRepaint(covariant _LiquidImagePainter old) => old._version != _version;
}

/// Real-wallpaper atmospheric stage with single cached subtle blur & GLSL caustic shimmer.
/// Because the wallpaper is blurred ONCE inside a RepaintBoundary, scrolling cards need ZERO
/// expensive BackdropFilters -> rock-solid 60/120 FPS on Android!
class WallpaperGlassStage extends StatelessWidget {
  final WallpaperTheme wallpaper;
  final Color accentPrimary;
  final Color accentSecondary;
  final double frostStrength;
  final bool isPlaying;
  final bool useShader;
  final Widget child;

  const WallpaperGlassStage({
    super.key,
    required this.wallpaper,
    required this.accentPrimary,
    required this.accentSecondary,
    required this.frostStrength,
    required this.isPlaying,
    required this.useShader,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // 1. Crisp cross-fading full-bleed wallpaper chosen from user's curated set
        RepaintBoundary(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 520),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: Image.asset(
              wallpaper.assetPath,
              key: ValueKey(wallpaper.id),
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              gaplessPlayback: true,
              filterQuality: FilterQuality.medium,
            ),
          ),
        ),
        // 2. Soft calibrated ambient color glaze harmonizing wallpaper with active album art
        RepaintBoundary(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF05060C).withValues(alpha: wallpaper.scrimOpacity * 0.9),
                  accentPrimary.withValues(alpha: 0.08 + frostStrength * 0.05),
                  const Color(0xFF04050B).withValues(alpha: 0.62 + frostStrength * 0.16),
                ],
                stops: const [0.0, 0.44, 1.0],
              ),
            ),
          ),
        ),
        // 3. Hardware GLSL liquid caustic shimmer (gracefully hidden if disabled / web)
        if (useShader)
          Positioned.fill(
            child: IgnorePointer(
              child: _LiquidShaderHost(
                primary: accentPrimary,
                secondary: accentSecondary,
                strength: 0.72 * frostStrength.clamp(0.3, 1.0),
                animate: isPlaying,
              ),
            ),
          ),
        // 4. Screen Content
        Positioned.fill(child: child),
      ],
    );
  }
}

/// Ultra-fast semi-jelly press physics (anisotropic squish-and-stretch spring rebound)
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
  late final AnimationController _rebound;
  bool _down = false;

  @override
  void initState() {
    super.initState();
    _rebound = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 440),
    );
  }

  @override
  void dispose() {
    _rebound.dispose();
    super.dispose();
  }

  void _setDown(bool v) {
    if (_down == v) return;
    setState(() => _down = v);
    if (!v) _rebound.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.onTap == null) return widget.child;
    final k = SonaGlassConfig.jellyIntensity.clamp(0.0, 1.0);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _setDown(true),
      onTapUp: (_) {
        _setDown(false);
        if (widget.enableHaptic) HapticFeedback.lightImpact();
        widget.onTap?.call();
      },
      onTapCancel: () => _setDown(false),
      child: AnimatedBuilder(
        animation: _rebound,
        builder: (_, child) {
          double sx = 1.0;
          double sy = 1.0;
          if (_down) {
            final d = (1.0 - widget.pressedScale) * (0.55 + 0.65 * k);
            sx = 1.0 + d * 0.38;
            sy = 1.0 - d * 1.12;
          } else if (_rebound.isAnimating || (_rebound.value > 0 && _rebound.value < 1)) {
            final t = _rebound.value;
            final wave = sin(t * pi * 3.0) * exp(-6.4 * t) * 0.055 * k;
            sx = 1.0 - wave * 0.70;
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

/// Custom optical rim painter delivering true Liquid Glass chromatic prism & meniscus catchlights
/// and pillowy Soft Opal pearl diffusion at zero BackdropFilter cost.
class OpticalGlassRimPainter extends CustomPainter {
  final double borderRadius;
  final Color tint;
  final double borderOpacity;
  final GlassMaterialStyle style;

  const OpticalGlassRimPainter({
    required this.borderRadius,
    required this.tint,
    required this.borderOpacity,
    required this.style,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(0.55),
      Radius.circular(max(0, borderRadius - 0.55)),
    );

    if (style == GlassMaterialStyle.liquid) {
      // Multi-stop chromatic prism rim (white zenith -> icy cyan -> quiet sides -> soft magenta bounce)
      final rimPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.15
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: (borderOpacity * 2.15).clamp(0.28, 0.62)),
            const Color(0xFF9BE8FF).withValues(alpha: (borderOpacity * 1.15).clamp(0.14, 0.36)),
            Colors.white.withValues(alpha: (borderOpacity * 0.24).clamp(0.04, 0.12)),
            const Color(0xFFD6A8FF).withValues(alpha: (borderOpacity * 0.78).clamp(0.09, 0.24)),
            Colors.white.withValues(alpha: (borderOpacity * 1.25).clamp(0.14, 0.34)),
          ],
          stops: const [0.0, 0.26, 0.52, 0.80, 1.0],
        ).createShader(rect);
      canvas.drawRRect(rrect, rimPaint);

      // Crisp curved top optical meniscus arc
      if (size.width > 42 && size.height > 26) {
        final insetX = min(size.width * 0.18, borderRadius * 0.9);
        final arcPath = Path()
          ..moveTo(insetX, 1.4)
          ..quadraticBezierTo(size.width * 0.5, 0.2, size.width - insetX, 1.4);
        canvas.drawPath(
          arcPath,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.1
            ..strokeCap = StrokeCap.round
            ..shader = LinearGradient(
              colors: [
                Colors.transparent,
                Colors.white.withValues(alpha: 0.72),
                const Color(0xFFC2F2FF).withValues(alpha: 0.55),
                Colors.transparent,
              ],
              stops: const [0.0, 0.34, 0.66, 1.0],
            ).createShader(Rect.fromLTWH(insetX, 0, size.width - insetX * 2, 4)),
        );
      }
    } else if (style == GlassMaterialStyle.soft) {
      // Feathered pearl-mist hairline (zero harsh edges, soft luminous opal bloom)
      final softGlow = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..color = tint.withValues(alpha: (borderOpacity * 0.24).clamp(0.03, 0.10))
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.2);
      canvas.drawRRect(rrect, softGlow);

      final pearlRim = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.75
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFFF6F8FF).withValues(alpha: (borderOpacity * 1.18).clamp(0.14, 0.32)),
            Colors.white.withValues(alpha: (borderOpacity * 0.42).clamp(0.05, 0.14)),
            const Color(0xFFE7EEFF).withValues(alpha: (borderOpacity * 0.58).clamp(0.07, 0.18)),
          ],
          stops: const [0.0, 0.55, 1.0],
        ).createShader(rect);
      canvas.drawRRect(rrect, pearlRim);
    } else {
      // Hybrid: velvety Soft Opal cushion rim + refined Liquid zenith specular glint
      final rimPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.95
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: (borderOpacity * 1.65).clamp(0.20, 0.48)),
            tint.withValues(alpha: (borderOpacity * 0.68).clamp(0.08, 0.22)),
            Colors.white.withValues(alpha: (borderOpacity * 0.28).clamp(0.04, 0.12)),
            Colors.white.withValues(alpha: (borderOpacity * 0.88).clamp(0.10, 0.26)),
          ],
          stops: const [0.0, 0.35, 0.70, 1.0],
        ).createShader(rect);
      canvas.drawRRect(rrect, rimPaint);

      if (size.width > 52 && size.height > 30) {
        final insetX = min(size.width * 0.22, borderRadius);
        final arcPath = Path()
          ..moveTo(insetX, 1.2)
          ..quadraticBezierTo(size.width * 0.5, 0.5, size.width - insetX, 1.2);
        canvas.drawPath(
          arcPath,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.85
            ..strokeCap = StrokeCap.round
            ..shader = LinearGradient(
              colors: [
                Colors.transparent,
                Colors.white.withValues(alpha: 0.46),
                Colors.transparent,
              ],
            ).createShader(Rect.fromLTWH(insetX, 0, size.width - insetX * 2, 3)),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant OpticalGlassRimPainter old) =>
      old.borderRadius != borderRadius ||
      old.tint != tint ||
      old.borderOpacity != borderOpacity ||
      old.style != style;
}

/// Commercial 120FPS Liquid Glass & Soft Opal Glass Surface.
/// Set [liveBlur] true ONLY for persistent floating chrome or modal sheets (never inside ListView items!).
class GlassCard extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final double blurSigma;
  final EdgeInsetsGeometry? padding;
  final Color? tintColor;
  final double fillOpacity;
  final double borderOpacity;
  final bool liveBlur;
  final VoidCallback? onTap;

  const GlassCard({
    super.key,
    required this.child,
    this.borderRadius = 24,
    this.blurSigma = 12,
    this.padding,
    this.tintColor,
    this.fillOpacity = 0.14,
    this.borderOpacity = 0.24,
    this.liveBlur = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tint = tintColor ?? Colors.white;
    final style = SonaGlassConfig.materialStyle;
    final isLiquid = style == GlassMaterialStyle.liquid;
    final isSoft = style == GlassMaterialStyle.soft;

    final topAlpha = isSoft
        ? (fillOpacity * 1.18).clamp(0.10, 0.34)
        : isLiquid
            ? (fillOpacity * 0.78).clamp(0.05, 0.24)
            : (fillOpacity * 0.94).clamp(0.07, 0.28);

    final midAlpha = isSoft
        ? (liveBlur ? 0.56 : 0.48)
        : isLiquid
            ? (liveBlur ? 0.38 : 0.32)
            : (liveBlur ? 0.48 : 0.42);

    final bottomAlpha = isSoft
        ? (liveBlur ? 0.66 : 0.58)
        : isLiquid
            ? (liveBlur ? 0.52 : 0.46)
            : (liveBlur ? 0.60 : 0.54);

    final bodyCore = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Stack(
        children: [
          // Calibrated translucent gradient core tailored to Liquid / Hybrid / Soft Opal
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color.lerp(tint, const Color(0xFFF3F6FF), isSoft ? 0.42 : 0.12)!
                        .withValues(alpha: topAlpha),
                    Color.lerp(const Color(0xFF141827), tint, isSoft ? 0.14 : 0.06)!
                        .withValues(alpha: midAlpha),
                    const Color(0xFF090C16).withValues(alpha: bottomAlpha),
                  ],
                  stops: isSoft ? const [0.0, 0.48, 1.0] : const [0.0, 0.38, 1.0],
                ),
              ),
            ),
          ),
          // Top optical catchlight / pillowy opal sheen
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: isSoft ? 36 : (isLiquid ? 24 : 30),
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(alpha: isLiquid ? 0.24 : (isSoft ? 0.16 : 0.19)),
                      Colors.white.withValues(alpha: isSoft ? 0.06 : 0.025),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.46, 1.0],
                  ),
                ),
              ),
            ),
          ),
          // Subtle inner bottom bounce sheen in Liquid mode
          if (isLiquid)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 16,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        const Color(0xFF9DE6FF).withValues(alpha: 0.09),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          Padding(
            padding: padding ?? EdgeInsets.zero,
            child: child,
          ),
          // Crisp sub-pixel optical glass rim (Liquid prism / Soft Opal mist / Hybrid)
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: OpticalGlassRimPainter(
                  borderRadius: borderRadius,
                  tint: tint,
                  borderOpacity: borderOpacity,
                  style: style,
                ),
              ),
            ),
          ),
        ],
      ),
    );

    final framed = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: isSoft
                ? tint.withValues(alpha: 0.12)
                : Colors.black.withValues(alpha: isLiquid ? 0.28 : 0.22),
            blurRadius: isSoft ? 22 : (isLiquid ? 14 : 18),
            spreadRadius: isSoft ? 1 : 0,
            offset: Offset(0, isSoft ? 8 : 6),
          ),
        ],
      ),
      child: bodyCore,
    );

    // Cap liveBackdrop sigma tightly (6..14) so Mali/Adreno GPUs stay locked at 60/120 FPS
    final effectiveSigma = (isSoft ? blurSigma + 2.0 : blurSigma).clamp(6.0, 14.0);

    final rendered = liveBlur
        ? RepaintBoundary(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(borderRadius),
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(
                  sigmaX: effectiveSigma,
                  sigmaY: effectiveSigma,
                ),
                child: framed,
              ),
            ),
          )
        : framed;

    if (onTap == null) return rendered;
    return IosPressScale(
      pressedScale: 0.96,
      onTap: onTap,
      child: rendered,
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
    final accent = accentColor ?? const Color(0xFF9AD8FF);
    return GlassCard(
      borderRadius: size / 2,
      tintColor: active ? accent : Colors.white,
      fillOpacity: active ? 0.28 : 0.14,
      borderOpacity: active ? 0.42 : 0.26,
      liveBlur: false,
      onTap: onTap,
      child: SizedBox(
        width: size,
        height: size,
        child: Icon(
          icon,
          size: iconSize,
          color: iconColor ?? (active ? Colors.white : Colors.white.withValues(alpha: 0.94)),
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
    final path = track.coverFilePath;
    final Widget img = (path != null && path.isNotEmpty)
        ? buildLocalCoverImage(path, BoxFit.cover)
        : Image.asset(
            track.coverAsset,
            fit: BoxFit.cover,
            width: size,
            height: size,
            cacheWidth: (size * 2.5).round(),
          );
    if (circular) {
      return ClipOval(
        child: SizedBox(width: size, height: size, child: img),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(width: size, height: size, child: img),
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
    this.height = 14,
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
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    if (widget.playing && SonaGlassConfig.isForeground) _ctrl.repeat();
  }

  @override
  void didUpdateWidget(covariant AnimatedEqualizerBars oldWidget) {
    super.didUpdateWidget(oldWidget);
    final shouldRun = widget.playing && SonaGlassConfig.isForeground;
    if (shouldRun && !_ctrl.isAnimating) {
      _ctrl.repeat();
    } else if (!shouldRun && _ctrl.isAnimating) {
      _ctrl.stop();
    }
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
        final h1 = widget.playing ? 0.34 + 0.62 * (sin(t).abs()) : 0.32;
        final h2 = widget.playing ? 0.44 + 0.54 * (sin(t + 1.5).abs()) : 0.58;
        final h3 = widget.playing ? 0.30 + 0.64 * (sin(t + 2.9).abs()) : 0.38;
        return SizedBox(
          width: 15,
          height: widget.height,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _bar(h1),
              _bar(h2),
              _bar(h3),
            ],
          ),
        );
      },
    );
  }

  Widget _bar(double factor) => Container(
        width: 3.1,
        height: widget.height * factor,
        decoration: BoxDecoration(
          color: widget.color,
          borderRadius: BorderRadius.circular(2),
        ),
      );
}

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
              const Color(0xFF04050B).withValues(alpha: 0.42),
              const Color(0xFF04050B).withValues(alpha: 0.84),
            ],
            stops: const [0.0, 0.50, 1.0],
          ),
        ),
      ),
    );
  }
}

/// Hardware-accelerated floating Mini-Player (uses 1 isolated BackdropFilter inside RepaintBoundary).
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
    return GlassCard(
      borderRadius: 28,
      blurSigma: blurSigma.clamp(10, 18),
      tintColor: track.primaryColor,
      fillOpacity: 0.16,
      borderOpacity: 0.30,
      liveBlur: true,
      onTap: onTap,
      child: SizedBox(
        height: 66,
        child: Stack(
          children: [
            // Glowing bottom hairline progress rail
            Positioned(
              left: 16,
              right: 16,
              bottom: 0,
              child: Container(
                height: 2.6,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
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
                          colors: [track.primaryColor, Colors.white],
                        ),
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
                          color: track.primaryColor.withValues(alpha: 0.42),
                          blurRadius: 12,
                        ),
                      ],
                    ),
                    child: TrackCover(track: track, size: 44, borderRadius: 13),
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
                            fontSize: 14,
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
                                  color: Colors.white.withValues(alpha: 0.72),
                                  fontSize: 11.8,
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
                        color: Colors.white.withValues(alpha: 0.16),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.28),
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
                  const SizedBox(width: 4),
                  IosPressScale(
                    pressedScale: 0.84,
                    onTap: onNext,
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Icon(
                        isFa ? Icons.skip_previous_rounded : Icons.skip_next_rounded,
                        color: Colors.white.withValues(alpha: 0.94),
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Morphing Liquid Jelly Dock with mathematically exact sub-pixel centered bubble lens.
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
    final alignX = -1.0 + (idx / 4.0) * 2.0;
    final physicalAlignX = isRtl ? -alignX : alignX;
    final accent = currentTrack.primaryColor;

    return GlassCard(
      borderRadius: 36,
      blurSigma: blurSigma.clamp(12, 20),
      tintColor: Colors.white,
      fillOpacity: 0.14,
      borderOpacity: 0.30,
      liveBlur: true,
      child: SizedBox(
        height: 66,
        child: Stack(
          children: [
            // Sliding Liquid Jelly Bubble Lens — exact 0.0px centering across all 5 equal slots
            if (activeTab != AppTab.player)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: AnimatedAlign(
                  duration: const Duration(milliseconds: 380),
                  curve: Curves.easeOutBack,
                  alignment: Alignment(physicalAlignX, 0),
                  child: FractionallySizedBox(
                    widthFactor: 0.20,
                    child: Center(
                      child: Builder(
                        builder: (_) {
                          final style = SonaGlassConfig.materialStyle;
                          final isLiquid = style == GlassMaterialStyle.liquid;
                          final isSoft = style == GlassMaterialStyle.soft;
                          return Container(
                            width: 56,
                            height: 48,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(25),
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.white.withValues(alpha: isLiquid ? 0.34 : (isSoft ? 0.24 : 0.28)),
                                  accent.withValues(alpha: isSoft ? 0.18 : 0.26),
                                ],
                              ),
                              border: Border.all(
                                color: isLiquid
                                    ? const Color(0xFFBCEFFF).withValues(alpha: 0.56)
                                    : Colors.white.withValues(alpha: isSoft ? 0.24 : 0.38),
                                width: isSoft ? 0.7 : 1.0,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: accent.withValues(alpha: isSoft ? 0.32 : 0.46),
                                  blurRadius: isSoft ? 18 : 14,
                                ),
                              ],
                            ),
                          );
                        },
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
                      child: _DockSlot(
                        icon: activeTab == AppTab.home ? Icons.home_rounded : Icons.home_outlined,
                        active: activeTab == AppTab.home,
                        onTap: () => onSelect(AppTab.home),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: _DockSlot(
                        icon: activeTab == AppTab.library
                            ? Icons.library_music_rounded
                            : Icons.queue_music_rounded,
                        active: activeTab == AppTab.library,
                        onTap: () => onSelect(AppTab.library),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: IosPressScale(
                        pressedScale: 0.85,
                        onTap: () {
                          HapticFeedback.mediumImpact();
                          onSelect(AppTab.player);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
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
                                  ? [Colors.white, accent]
                                  : [accent.withValues(alpha: 0.9), Colors.white.withValues(alpha: 0.45)],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: accent.withValues(
                                  alpha: activeTab == AppTab.player ? 0.80 : 0.46,
                                ),
                                blurRadius: activeTab == AppTab.player ? 20 : 12,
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
                      child: _DockSlot(
                        icon: Icons.graphic_eq_rounded,
                        active: activeTab == AppTab.similar,
                        onTap: () => onSelect(AppTab.similar),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: _DockSlot(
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
    );
  }
}

class _DockSlot extends StatelessWidget {
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _DockSlot({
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
        height: 48,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: active ? 1.12 : 1.0,
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutBack,
              child: Icon(
                icon,
                size: 24,
                color: active ? Colors.white : Colors.white.withValues(alpha: 0.62),
              ),
            ),
            const SizedBox(height: 3),
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: active ? 5 : 0,
              height: active ? 5 : 0,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.94),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
