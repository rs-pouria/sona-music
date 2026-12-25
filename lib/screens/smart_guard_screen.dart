import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../data/demo_library.dart';
import '../l10n/app_strings.dart';
import '../models/music_models.dart';
import '../state/app_controller.dart';
import '../theme/glass_widgets.dart';

/// Flagship iOS Liquid & Soft Glass Settings screen — pure, clean, zero clutter.
class SmartGuardScreen extends StatelessWidget {
  final AppController controller;

  const SmartGuardScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final s = c.s;
    final isFa = c.isFa;
    final useFaDigits = c.usePersianDigits;
    final trackCountText =
        '${AppStrings.formatDigits('${c.tracks.length}', useFaDigits)} ${s.t('library_subtitle_suffix')}';

    // Tuned velvety ambient notification preview gradient matching native SonaPlaybackService
    final hsv = HSVColor.fromColor(c.currentTrack.primaryColor);
    final notifBgStart = hsv
        .withSaturation(hsv.saturation.clamp(0.38, 0.62))
        .withValue(hsv.value.clamp(0.24, 0.36))
        .toColor();
    final notifBgEnd = Color.fromARGB(
      255,
      (notifBgStart.r * 255 * 0.42).round(),
      (notifBgStart.g * 255 * 0.42).round(),
      (notifBgStart.b * 255 * 0.52).round(),
    );

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 190),
      children: [
        // iOS Large Title Header
        Text(
          s.t('settings_title'),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 16),

        // Minimal Sona identity & library summary glass card
        IosPressScale(
          pressedScale: 0.98,
          onTap: () {
            HapticFeedback.lightImpact();
            c.runDeviceScan();
          },
          child: GlassCard(
            borderRadius: 28,
            tintColor: c.currentTrack.primaryColor,
            fillOpacity: 0.16,
            borderOpacity: 0.24,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withValues(alpha: 0.80),
                        c.currentTrack.primaryColor,
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: c.currentTrack.primaryColor.withValues(alpha: 0.42),
                        blurRadius: 16,
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/icon_512.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isFa ? 'سُنا · Sona' : 'Sona · سُنا',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        trackCountText,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.66),
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  c.isScanning ? Icons.sync_rounded : Icons.refresh_rounded,
                  color: Colors.white.withValues(alpha: 0.78),
                  size: 22,
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 24),

        // Curated Wallpaper Theme Gallery
        _SectionLabel(label: s.t('wallpaper_section')),
        SizedBox(
          height: 118,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: WallpaperTheme.presets.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (_, i) {
              final w = WallpaperTheme.presets[i];
              final selected = c.wallpaperId == w.id;
              return IosPressScale(
                pressedScale: 0.92,
                onTap: () => c.setWallpaper(w.id),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  width: 82,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: selected
                          ? w.primaryColor
                          : Colors.white.withValues(alpha: 0.16),
                      width: selected ? 2.0 : 0.9,
                    ),
                    boxShadow: selected
                        ? [
                            BoxShadow(
                              color: w.primaryColor.withValues(alpha: 0.45),
                              blurRadius: 14,
                            ),
                          ]
                        : null,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          w.assetPath,
                          fit: BoxFit.cover,
                          cacheWidth: 180,
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.72),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 4,
                          right: 4,
                          bottom: 6,
                          child: Text(
                            w.label(isFa),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (selected)
                          const Positioned(
                            top: 6,
                            right: 6,
                            child: Icon(
                              Icons.check_circle_rounded,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 22),

        // SECTION 1: Appearance, Glass Material & Language
        _SectionLabel(label: s.t('settings_sec_appearance')),
        GlassCard(
          borderRadius: 26,
          fillOpacity: 0.12,
          borderOpacity: 0.22,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 3-Way Liquid / Hybrid / Soft Opal Glass Material Picker
              Text(
                s.t('glass_style_label'),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.74),
                  fontSize: 12.2,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(3.5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Colors.black.withValues(alpha: 0.36),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _IosSegmentPill(
                        label: s.t('glass_liquid'),
                        active: c.glassStyle == GlassMaterialStyle.liquid,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          c.setGlassStyle(GlassMaterialStyle.liquid);
                        },
                      ),
                    ),
                    Expanded(
                      child: _IosSegmentPill(
                        label: s.t('glass_hybrid'),
                        active: c.glassStyle == GlassMaterialStyle.hybrid,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          c.setGlassStyle(GlassMaterialStyle.hybrid);
                        },
                      ),
                    ),
                    Expanded(
                      child: _IosSegmentPill(
                        label: s.t('glass_soft'),
                        active: c.glassStyle == GlassMaterialStyle.soft,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          c.setGlassStyle(GlassMaterialStyle.soft);
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              // iOS Sliding Segmented Control for FA / EN (lives ONLY in Settings!)
              Text(
                s.t('language'),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.74),
                  fontSize: 12.2,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(3.5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: Colors.black.withValues(alpha: 0.36),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _IosSegmentPill(
                        label: 'فارسی',
                        active: isFa,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          c.setLanguage('fa');
                        },
                      ),
                    ),
                    Expanded(
                      child: _IosSegmentPill(
                        label: 'English',
                        active: !isFa,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          c.setLanguage('en');
                        },
                      ),
                    ),
                  ],
                ),
              ),
              if (isFa) ...[
                const SizedBox(height: 12),
                _IosSwitchTile(
                  icon: Icons.pin_rounded,
                  iconBg: const Color(0xFF5E5CE6),
                  label: s.t('persian_digits'),
                  value: c.usePersianDigits,
                  onChanged: c.setUsePersianDigits,
                ),
              ],
              _Hairline(),
              _IosSwitchTile(
                icon: Icons.auto_awesome_rounded,
                iconBg: const Color(0xFF64D2FF),
                label: s.t('shader_setting'),
                value: c.useLiquidShader,
                onChanged: c.setUseLiquidShader,
              ),
              _Hairline(),
              _IosSliderTile(
                icon: Icons.blur_on_rounded,
                iconBg: const Color(0xFF32ADE6),
                label: s.t('glass_blur'),
                value: c.glassBlurSigma.clamp(6.0, 18.0),
                min: 6,
                max: 18,
                onChanged: c.setGlassBlurSigma,
              ),
              _Hairline(),
              _IosSliderTile(
                icon: Icons.brightness_6_rounded,
                iconBg: const Color(0xFFBF5AF2),
                label: s.t('glass_frost_label'),
                value: c.ambientIntensity,
                min: 0.2,
                max: 1.0,
                onChanged: c.setAmbientIntensity,
              ),
              _Hairline(),
              _IosSliderTile(
                icon: Icons.bubble_chart_rounded,
                iconBg: const Color(0xFF30D158),
                label: s.t('jelly_mode'),
                value: c.jellyIntensity,
                min: 0.0,
                max: 1.0,
                onChanged: c.setJellyIntensity,
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // SECTION 2: Audio & Playback (Rich Velvety Notification Preview & Equalizer)
        _SectionLabel(label: s.t('settings_sec_audio')),
        GlassCard(
          borderRadius: 26,
          tintColor: c.currentTrack.primaryColor,
          fillOpacity: 0.11,
          borderOpacity: 0.18,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Rich velvety ambient media notification preview matching native Android card
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [notifBgStart, notifBgEnd],
                  ),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.22),
                    width: 0.9,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: notifBgStart.withValues(alpha: 0.45),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.26),
                              width: 0.8,
                            ),
                          ),
                          child: TrackCover(track: c.currentTrack, size: 46, borderRadius: 12),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                c.currentTrack.displayTitle(isFa),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                c.currentTrack.displayArtist(isFa),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.78),
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IosPressScale(
                          onTap: c.previousTrack,
                          child: const Padding(
                            padding: EdgeInsets.all(5),
                            child: Icon(Icons.skip_previous_rounded, color: Colors.white, size: 22),
                          ),
                        ),
                        IosPressScale(
                          onTap: c.togglePlayPause,
                          child: Container(
                            width: 36,
                            height: 36,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                            ),
                            child: Icon(
                              c.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                              color: const Color(0xFF0A0814),
                              size: 21,
                            ),
                          ),
                        ),
                        IosPressScale(
                          onTap: c.nextTrack,
                          child: const Padding(
                            padding: EdgeInsets.all(5),
                            child: Icon(Icons.skip_next_rounded, color: Colors.white, size: 22),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: SizedBox(
                        height: 3.5,
                        child: Stack(
                          children: [
                            Container(color: Colors.white.withValues(alpha: 0.22)),
                            FractionallySizedBox(
                              widthFactor: c.progress.clamp(0.05, 1.0),
                              child: Container(color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                s.t('widget_desc'),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.56),
                  fontSize: 11,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 10),
              _IosSwitchTile(
                icon: Icons.notifications_active_rounded,
                iconBg: const Color(0xFFFF375F),
                label: s.t('notif_controls_setting'),
                value: c.showNotificationControls,
                onChanged: c.setShowNotificationControls,
              ),
              _Hairline(),
              const SizedBox(height: 6),
              Row(
                children: [
                  _ColoredIconBadge(icon: Icons.graphic_eq_rounded, color: const Color(0xFF30D158)),
                  const SizedBox(width: 12),
                  Text(
                    s.t('eq_title'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 66,
                width: double.infinity,
                child: CustomPaint(
                  painter: _EqCurvePainter(
                    gains: c.activeEq.gains,
                    accentColor: const Color(0xFF9BE6FF),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: DemoLibrary.eqPresets.map((p) {
                  final active = p.id == c.activeEqId;
                  return IosPressScale(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      c.setEqPreset(p.id);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        color: active ? Colors.white : Colors.white.withValues(alpha: 0.08),
                      ),
                      child: Text(
                        p.name(isFa),
                        style: TextStyle(
                          color: active ? const Color(0xFF0A0A12) : Colors.white,
                          fontSize: 11.5,
                          fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),
        Center(
          child: Text(
            'Sona v3.1.0 · Liquid & Soft Glass',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.40),
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
      child: Text(
        label,
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.58),
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

class _Hairline extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 16,
      thickness: 0.6,
      color: Colors.white.withValues(alpha: 0.09),
    );
  }
}

class _ColoredIconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  const _ColoredIconBadge({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: Colors.white, size: 17),
    );
  }
}

class _IosSegmentPill extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _IosSegmentPill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.5),
          color: active ? Colors.white : Colors.transparent,
          boxShadow: active
              ? [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 8)]
              : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: active ? const Color(0xFF0A0A12) : Colors.white.withValues(alpha: 0.72),
            fontSize: 13,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _IosSwitchTile extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _IosSwitchTile({
    required this.icon,
    required this.iconBg,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          _ColoredIconBadge(icon: icon, color: iconBg),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              onChanged(!value);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              width: 48,
              height: 28,
              padding: const EdgeInsets.all(2.5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: value
                    ? const Color(0xFF30D158)
                    : Colors.white.withValues(alpha: 0.16),
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutBack,
                alignment: value ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
                child: Container(
                  width: 23,
                  height: 23,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.28),
                        blurRadius: 5,
                        offset: const Offset(0, 1.5),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IosSliderTile extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  const _IosSliderTile({
    required this.icon,
    required this.iconBg,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            _ColoredIconBadge(icon: icon, color: iconBg),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: Colors.white,
            inactiveTrackColor: Colors.white.withValues(alpha: 0.16),
            thumbColor: Colors.white,
            trackHeight: 3,
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7.5),
          ),
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

class _EqCurvePainter extends CustomPainter {
  final List<double> gains;
  final Color accentColor;

  _EqCurvePainter({required this.gains, required this.accentColor});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final midY = h * 0.55;

    canvas.drawLine(
      Offset(0, midY),
      Offset(w, midY),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.12)
        ..strokeWidth = 1,
    );

    final pts = <Offset>[];
    for (var i = 0; i < gains.length; i++) {
      final x = (i / (gains.length - 1)) * (w - 28) + 14;
      final y = midY - gains[i] * (h * 0.36);
      pts.add(Offset(x, y));
    }

    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 0; i < pts.length - 1; i++) {
      final mx = (pts[i].dx + pts[i + 1].dx) / 2;
      path.cubicTo(mx, pts[i].dy, mx, pts[i + 1].dy, pts[i + 1].dx, pts[i + 1].dy);
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = accentColor.withValues(alpha: 0.42)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = accentColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );

    for (final p in pts) {
      canvas.drawCircle(p, 4.5, Paint()..color = Colors.white);
      canvas.drawCircle(p, 8, Paint()..color = accentColor.withValues(alpha: 0.25));
    }
  }

  @override
  bool shouldRepaint(covariant _EqCurvePainter old) => old.gains != gains;
}
