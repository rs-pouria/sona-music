import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../data/demo_library.dart';
import '../l10n/app_strings.dart';
import '../models/music_models.dart';
import '../state/app_controller.dart';
import '../theme/glass_widgets.dart';

/// Flagship iOS Liquid Glass Settings screen — clean, tactile, zero clutter!
class SmartGuardScreen extends StatelessWidget {
  final AppController controller;

  const SmartGuardScreen({super.key, required this.controller});

  void _openScanDetailsSheet(BuildContext context) {
    final c = controller;
    final s = c.s;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Directionality(
        textDirection: c.isFa ? TextDirection.rtl : TextDirection.ltr,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: const Color(0xFF0E0B1A).withValues(alpha: 0.88),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 38,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      s.t('scan_info_title'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _DetailRow(label: 'Android API', value: '${c.androidSdk > 0 ? c.androidSdk : "Web"}'),
                    _DetailRow(label: 'Audio Permission', value: c.hasAudioPermission ? 'Granted' : 'Denied'),
                    _DetailRow(label: 'MediaStore', value: '${c.mediaStoreCount}'),
                    _DetailRow(label: 'MediaStore.Files', value: '${c.filesQueryCount}'),
                    _DetailRow(label: 'Direct Folders', value: '${c.directScanCount}'),
                    _DetailRow(label: 'Storage Volumes', value: '${c.volumeCount}'),
                    if (c.lastScanError != null && c.lastScanError!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        c.lastScanError!,
                        style: const TextStyle(color: Color(0xFFFF88B2), fontSize: 12),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Text(
                      s.t('auto_clean_note'),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.56),
                        fontSize: 11.5,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF0A0A12),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                          elevation: 0,
                        ),
                        onPressed: () {
                          Navigator.pop(ctx);
                          c.openAppSettings();
                        },
                        child: Text(
                          s.t('open_settings'),
                          style: const TextStyle(
                            color: Color(0xFF0A0A12),
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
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
  }

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final s = c.s;
    final isFa = c.isFa;
    final useFaDigits = c.usePersianDigits;
    final trackCountText =
        '${AppStrings.formatDigits('${c.tracks.length}', useFaDigits)} ${s.t('library_subtitle_suffix')}';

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

        // Apple-style Hero Profile / Library Summary Glass Card
        IosPressScale(
          pressedScale: 0.98,
          onTap: () {
            HapticFeedback.mediumImpact();
            c.runDeviceScan();
          },
          child: GlassCard(
            borderRadius: 28,
            blurSigma: c.glassBlurSigma,
            tintColor: c.currentTrack.primaryColor,
            fillOpacity: 0.16,
            borderOpacity: 0.24,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  padding: const EdgeInsets.all(2.5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withValues(alpha: 0.85),
                        c.currentTrack.primaryColor,
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: c.currentTrack.primaryColor.withValues(alpha: 0.5),
                        blurRadius: 18,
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
                          color: Colors.white.withValues(alpha: 0.65),
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    color: Colors.white,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        c.isScanning ? Icons.sync_rounded : Icons.refresh_rounded,
                        color: const Color(0xFF0A0A12),
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        s.t(c.isScanning ? 'scanning' : 'stat_auto_added'),
                        style: const TextStyle(
                          color: Color(0xFF0A0A12),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 24),

        // SECTION 0: Curated Wallpaper Theme Gallery (user's 6 selected backgrounds!)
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

        // SECTION 1: Appearance & Language (iOS Inset Grouped Glass!)
        _SectionLabel(label: s.t('settings_sec_appearance')),
        GlassCard(
          borderRadius: 26,
          blurSigma: c.glassBlurSigma,
          fillOpacity: 0.12,
          borderOpacity: 0.22,
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // iOS Sliding Segmented Control for FA / EN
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
                value: c.glassBlurSigma.clamp(8.0, 22.0),
                min: 8,
                max: 22,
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

        // SECTION 2: Audio & Playback (Notification, Widget & Studio Equalizer!)
        _SectionLabel(label: s.t('settings_sec_audio')),
        GlassCard(
          borderRadius: 26,
          blurSigma: c.glassBlurSigma,
          tintColor: c.currentTrack.primaryColor,
          fillOpacity: 0.11,
          borderOpacity: 0.18,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Sleek Live Preview of Sona Media Shade / Home Widget
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      c.currentTrack.primaryColor.withValues(alpha: 0.50),
                      const Color(0xFF0A0816).withValues(alpha: 0.90),
                    ],
                  ),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.22),
                    width: 0.9,
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        TrackCover(track: c.currentTrack, size: 46, borderRadius: 13),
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
                                  color: Colors.white.withValues(alpha: 0.72),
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
                    // Subtle animated wavy/linear progress bar echoing Android 16/17 & HyperOS!
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: SizedBox(
                        height: 3.5,
                        child: Stack(
                          children: [
                            Container(color: Colors.white.withValues(alpha: 0.18)),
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

        const SizedBox(height: 24),

        // SECTION 3: Library & Storage (Clean iOS Rows — NO ugly duplicate bar!)
        _SectionLabel(label: s.t('settings_sec_library')),
        GlassCard(
          borderRadius: 26,
          blurSigma: c.glassBlurSigma,
          fillOpacity: 0.085,
          borderOpacity: 0.16,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            children: [
              _IosActionTile(
                icon: c.isScanning ? Icons.sync_rounded : Icons.library_music_rounded,
                iconBg: const Color(0xFF0A84FF),
                label: s.t(c.isScanning ? 'scanning' : 'rescan_library'),
                trailingText: AppStrings.formatDigits('${c.tracks.length}', useFaDigits),
                isFa: isFa,
                onTap: () {
                  HapticFeedback.mediumImpact();
                  c.runDeviceScan();
                },
              ),
              _Hairline(),
              _IosSwitchTile(
                icon: Icons.bolt_rounded,
                iconBg: const Color(0xFFFF9F0A),
                label: s.t('auto_watch_setting'),
                value: c.autoWatchEnabled,
                onChanged: c.setAutoWatchEnabled,
              ),
              _Hairline(),
              _IosSwitchTile(
                icon: Icons.layers_clear_rounded,
                iconBg: const Color(0xFF64D2FF),
                label: s.t('strict_dupe_setting'),
                value: c.strictDupeGuard,
                onChanged: c.setStrictDupeGuard,
              ),
              _Hairline(),
              _IosSwitchTile(
                icon: Icons.album_rounded,
                iconBg: const Color(0xFFFF6482),
                label: s.t('show_demo_tracks'),
                value: c.showDemoTracks,
                onChanged: c.setShowDemoTracks,
              ),
              _Hairline(),
              _IosActionTile(
                icon: Icons.info_outline_rounded,
                iconBg: const Color(0xFF8E8E93),
                label: s.t('scan_info_title'),
                trailingText: 'v3.0.0',
                isFa: isFa,
                onTap: () => _openScanDetailsSheet(context),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // SECTION 4: Xiaomi HyperOS 3+ & System Permissions
        _SectionLabel(label: s.t('sec_hyperos')),
        GlassCard(
          borderRadius: 26,
          blurSigma: c.glassBlurSigma,
          fillOpacity: 0.095,
          borderOpacity: 0.18,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            children: [
              _IosActionTile(
                icon: Icons.notifications_active_rounded,
                iconBg: c.hasNotificationPermission
                    ? const Color(0xFF30D158)
                    : const Color(0xFFFF453A),
                label: s.t('notif_perm_label'),
                trailingText: s.t(c.hasNotificationPermission ? 'notif_granted' : 'notif_denied'),
                isFa: isFa,
                onTap: c.requestNotificationPermission,
              ),
              _Hairline(),
              _IosActionTile(
                icon: Icons.folder_copy_rounded,
                iconBg: c.hasAudioPermission
                    ? const Color(0xFF30D158)
                    : const Color(0xFFFF9F0A),
                label: s.t('audio_perm_label'),
                trailingText: s.t(c.hasAudioPermission ? 'notif_granted' : 'notif_denied'),
                isFa: isFa,
                onTap: () => c.requestAllPermissions(),
              ),
              _Hairline(),
              _IosActionTile(
                icon: Icons.tune_rounded,
                iconBg: const Color(0xFF5E5CE6),
                label: s.t('hyperos_notif_settings'),
                isFa: isFa,
                onTap: c.openNotificationSettings,
              ),
              _Hairline(),
              _IosActionTile(
                icon: Icons.battery_charging_full_rounded,
                iconBg: const Color(0xFF64D2FF),
                label: s.t('hyperos_battery'),
                isFa: isFa,
                onTap: c.openBatterySettings,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            s.t('hyperos_tip'),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.48),
              fontSize: 11,
              height: 1.45,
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

class _IosActionTile extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final String label;
  final String? trailingText;
  final bool isFa;
  final VoidCallback onTap;

  const _IosActionTile({
    required this.icon,
    required this.iconBg,
    required this.label,
    this.trailingText,
    required this.isFa,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return IosPressScale(
      pressedScale: 0.98,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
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
            if (trailingText != null) ...[
              Text(
                trailingText!,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.5),
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 4),
            ],
            Icon(
              isFa ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
              color: Colors.white.withValues(alpha: 0.36),
              size: 20,
            ),
          ],
        ),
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

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(label, style: TextStyle(color: Colors.white.withValues(alpha: 0.65), fontSize: 13)),
          const Spacer(),
          Text(value,
              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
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
