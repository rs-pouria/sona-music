import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../data/demo_library.dart';
import '../l10n/app_strings.dart';
import '../state/app_controller.dart';
import '../theme/glass_widgets.dart';

class SmartGuardScreen extends StatelessWidget {
  final AppController controller;

  const SmartGuardScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final s = c.s;
    final isFa = c.isFa;
    final useFaDigits = c.usePersianDigits;

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 185),
      children: [
        // Header
        Text(
          s.t('smart_center_title'),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 26,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          s.t('smart_center_sub'),
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.62),
            fontSize: 12.5,
          ),
        ),
        const SizedBox(height: 18),

        // Smart Radar Stats Dashboard Card
        GlassCard(
          borderRadius: 28,
          blurSigma: c.glassBlurSigma,
          tintColor: const Color(0xFF39D2FF),
          fillOpacity: 0.12,
          borderOpacity: 0.24,
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              Row(
                children: [
                  _StatTile(
                    icon: Icons.library_music_rounded,
                    value: AppStrings.formatDigits('${c.tracks.length}', useFaDigits),
                    label: s.t('stat_indexed'),
                    accent: const Color(0xFF7BE3FF),
                  ),
                  const SizedBox(width: 10),
                  _StatTile(
                    icon: Icons.new_releases_rounded,
                    value: AppStrings.formatDigits('${c.newAddedCount}', useFaDigits),
                    label: s.t('stat_auto_added'),
                    accent: const Color(0xFF56FFB8),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _StatTile(
                    icon: Icons.shield_rounded,
                    value: AppStrings.formatDigits('${c.blockedDuplicates.length}', useFaDigits),
                    label: s.t('stat_blocked'),
                    accent: const Color(0xFFFF7BA8),
                  ),
                  const SizedBox(width: 10),
                  _StatTile(
                    icon: Icons.image_rounded,
                    value: AppStrings.formatDigits('${c.extractedCoversCount}', useFaDigits),
                    label: s.t('stat_covers'),
                    accent: const Color(0xFFC084FC),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: c.isScanning ? null : () => c.runDeviceScan(),
                      child: Container(
                        height: 46,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.white.withValues(alpha: 0.22),
                              blurRadius: 16,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              c.isScanning ? Icons.sync_rounded : Icons.radar_rounded,
                              color: const Color(0xFF0A0A12),
                              size: 19,
                            ),
                            const SizedBox(width: 7),
                            Flexible(
                              child: Text(
                                s.t(c.isScanning ? 'scanning' : 'deep_scan'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFF0A0A12),
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GlassCard(
                      borderRadius: 22,
                      blurSigma: 18,
                      fillOpacity: 0.14,
                      borderOpacity: 0.26,
                      onTap: c.simulateDuplicateOrDiscovery,
                      child: SizedBox(
                        height: 46,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.verified_user_outlined,
                                color: Color(0xFF91E3FF), size: 18),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                s.t('test_dupe'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 22),

        // Blocked Duplicates Audit Log
        Text(
          s.t('duplicate_log'),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        if (c.blockedDuplicates.isEmpty)
          GlassCard(
            borderRadius: 20,
            blurSigma: 18,
            padding: const EdgeInsets.all(16),
            child: Text(
              s.t('no_dupes_yet'),
              style: TextStyle(color: Colors.white.withValues(alpha: 0.68), fontSize: 13),
            ),
          )
        else
          ...c.blockedDuplicates.take(4).map((d) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: GlassCard(
                borderRadius: 18,
                blurSigma: 18,
                tintColor: const Color(0xFFFF5E97),
                fillOpacity: 0.08,
                borderOpacity: 0.16,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: const Color(0xFFFF5E97).withValues(alpha: 0.18),
                      ),
                      child: const Icon(Icons.block_rounded, color: Color(0xFFFF88B2), size: 19),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            d.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            s.t('reason_${d.reasonKey}'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.62),
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(9),
                        color: Colors.black.withValues(alpha: 0.34),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
                      ),
                      child: Text(
                        d.fingerprint.substring(0, min(6, d.fingerprint.length)),
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.72),
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),

        const SizedBox(height: 22),

        // Home Screen Widget & Notification Controls Showcase Card (New in Sona v1.1!)
        Text(
          s.t('widget_section'),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        GlassCard(
          borderRadius: 26,
          blurSigma: c.glassBlurSigma,
          tintColor: c.currentTrack.primaryColor,
          fillOpacity: 0.14,
          borderOpacity: 0.24,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Live Glass Preview of the actual Android Home Screen Widget
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      c.currentTrack.primaryColor.withValues(alpha: 0.42),
                      const Color(0xFF0A0814).withValues(alpha: 0.92),
                    ],
                  ),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.22),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    TrackCover(track: c.currentTrack, size: 46, borderRadius: 13),
                    const SizedBox(width: 12),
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
                            '${c.currentTrack.displayArtist(isFa)} · ${s.t('app_name')}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.65),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: c.previousTrack,
                      icon: const Icon(Icons.skip_previous_rounded, color: Colors.white, size: 22),
                    ),
                    GestureDetector(
                      onTap: c.togglePlayPause,
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                        ),
                        child: Icon(
                          c.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                          color: const Color(0xFF0A0814),
                          size: 22,
                        ),
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: c.nextTrack,
                      icon: const Icon(Icons.skip_next_rounded, color: Colors.white, size: 22),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                s.t('widget_desc'),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.65),
                  fontSize: 11.5,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 6),
              _SwitchRow(
                label: s.t('notif_controls_setting'),
                value: c.showNotificationControls,
                onChanged: c.setShowNotificationControls,
              ),
            ],
          ),
        ),

        const SizedBox(height: 22),

        // Bilingual Language & Glass Settings Card
        Text(
          s.t('settings_title'),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        GlassCard(
          borderRadius: 26,
          blurSigma: c.glassBlurSigma,
          fillOpacity: 0.08,
          borderOpacity: 0.16,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.t('language'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              // Segmented FA / EN toggle
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  color: Colors.black.withValues(alpha: 0.35),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _LangPill(
                        label: 'فارسی (RTL)',
                        active: isFa,
                        onTap: () => c.setLanguage('fa'),
                      ),
                    ),
                    Expanded(
                      child: _LangPill(
                        label: 'English (LTR)',
                        active: !isFa,
                        onTap: () => c.setLanguage('en'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _SwitchRow(
                label: s.t('auto_watch_setting'),
                value: c.autoWatchEnabled,
                onChanged: c.setAutoWatchEnabled,
              ),
              _SwitchRow(
                label: s.t('strict_dupe_setting'),
                value: c.strictDupeGuard,
                onChanged: c.setStrictDupeGuard,
              ),
              _SwitchRow(
                label: s.t('show_demo_tracks'),
                value: c.showDemoTracks,
                onChanged: c.setShowDemoTracks,
              ),
              if (c.isAndroidDevice) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: Colors.black.withValues(alpha: 0.32),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.t('scan_sources'),
                        style: const TextStyle(
                          color: Color(0xFF9BE6FF),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Permission: ${c.hasAudioPermission ? "OK" : "DENIED"}  ·  API ${c.androidSdk}\n'
                        'MediaStore: ${c.mediaStoreCount}  ·  Files: ${c.filesQueryCount}  ·  Folders: ${c.directScanCount}  ·  Volumes: ${c.volumeCount}',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.72),
                          fontSize: 10.5,
                          height: 1.45,
                        ),
                      ),
                      if (c.lastScanError != null && c.lastScanError!.isNotEmpty)
                        Text(
                          'Error: ${c.lastScanError}',
                          style: const TextStyle(color: Color(0xFFFF88B2), fontSize: 10.5),
                        ),
                      if (!c.hasAudioPermission)
                        TextButton(
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(0, 28),
                          ),
                          onPressed: c.openAppSettings,
                          child: Text(
                            s.t('open_settings'),
                            style: const TextStyle(color: Color(0xFF9BE6FF), fontSize: 11.5),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              if (isFa)
                _SwitchRow(
                  label: s.t('persian_digits'),
                  value: c.usePersianDigits,
                  onChanged: c.setUsePersianDigits,
                ),
              const SizedBox(height: 8),
              _SliderRow(
                label: s.t('glass_blur'),
                value: c.glassBlurSigma,
                min: 6,
                max: 36,
                onChanged: c.setGlassBlurSigma,
              ),
              _SliderRow(
                label: s.t('ambient_glow'),
                value: c.ambientIntensity,
                min: 0.2,
                max: 1.0,
                onChanged: c.setAmbientIntensity,
              ),
            ],
          ),
        ),

        const SizedBox(height: 22),

        // 5-Band Equalizer & Audio Signature Glass Card
        Text(
          s.t('eq_title'),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        GlassCard(
          borderRadius: 24,
          blurSigma: 20,
          tintColor: c.currentTrack.primaryColor,
          fillOpacity: 0.12,
          borderOpacity: 0.2,
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              SizedBox(
                height: 76,
                width: double.infinity,
                child: CustomPaint(
                  painter: _EqCurvePainter(
                    gains: c.activeEq.gains,
                    accentColor: const Color(0xFF9BE6FF),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: DemoLibrary.eqPresets.map((p) {
                  final active = p.id == c.activeEqId;
                  return GestureDetector(
                    onTap: () => c.setEqPreset(p.id),
                    child: Container(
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
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color accent;

  const _StatTile({
    required this.icon,
    required this.value,
    required this.label,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: Colors.black.withValues(alpha: 0.28),
          border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
        ),
        child: Row(
          children: [
            Icon(icon, color: accent, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.58),
                      fontSize: 10.5,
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

class _LangPill extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _LangPill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: active ? Colors.white : Colors.transparent,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: active ? const Color(0xFF0A0A12) : Colors.white.withValues(alpha: 0.72),
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.86),
                fontSize: 13,
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: Colors.white,
            activeTrackColor: const Color(0xFF6B5CE7),
            inactiveThumbColor: Colors.white54,
            inactiveTrackColor: Colors.white12,
          ),
        ],
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  const _SliderRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.78),
            fontSize: 12.5,
          ),
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: const Color(0xFF9BE6FF),
            inactiveTrackColor: Colors.white.withValues(alpha: 0.14),
            thumbColor: Colors.white,
            trackHeight: 2.5,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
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

    // Baseline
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
        ..color = accentColor.withValues(alpha: 0.4)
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
      canvas.drawCircle(
        p,
        8,
        Paint()..color = accentColor.withValues(alpha: 0.25),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _EqCurvePainter old) => old.gains != gains;
}
