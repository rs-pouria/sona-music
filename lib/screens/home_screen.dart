import 'package:material_ui/material_ui.dart';
import '../l10n/app_strings.dart';
import '../models/music_models.dart';
import '../state/app_controller.dart';
import '../theme/glass_widgets.dart';

class HomeScreen extends StatelessWidget {
  final AppController controller;

  const HomeScreen({super.key, required this.controller});

  String _greeting(AppStrings s) {
    final hour = DateTime.now().hour;
    if (hour < 12) return s.t('greeting_morning');
    if (hour < 18) return s.t('greeting_afternoon');
    return s.t('greeting_evening');
  }

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final s = c.s;
    final isFa = c.isFa;
    final playlists = c.smartPlaylists.take(4).toList();
    final discoveries = c.tracks.take(6).toList();

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 185),
      children: [
        // Header with greeting, live Auto-Watch pill, and instant FA/EN language toggle
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _greeting(s),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 27,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    s.t('greeting_sub'),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.62),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Instant Language Toggle Pill
            GlassCard(
              borderRadius: 18,
              blurSigma: 18,
              fillOpacity: 0.12,
              borderOpacity: 0.22,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              onTap: c.toggleLanguage,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.language_rounded, size: 15, color: Color(0xFF91E3FF)),
                  const SizedBox(width: 5),
                  Text(
                    isFa ? 'EN' : 'فا',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Auto-Watch live indicator pill
        Row(
          children: [
            GlassCard(
              borderRadius: 18,
              blurSigma: 18,
              tintColor: c.autoWatchEnabled ? const Color(0xFF2CE3B5) : Colors.white,
              fillOpacity: 0.12,
              borderOpacity: 0.22,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              onTap: () => c.setTab(AppTab.smartGuard),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7.5,
                    height: 7.5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: c.autoWatchEnabled ? const Color(0xFF44FFCA) : Colors.white38,
                      boxShadow: c.autoWatchEnabled
                          ? [const BoxShadow(color: Color(0xFF44FFCA), blurRadius: 8)]
                          : null,
                    ),
                  ),
                  const SizedBox(width: 7),
                  Text(
                    s.t(c.autoWatchEnabled ? 'auto_watch_active' : 'auto_watch_paused'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '· ${AppStrings.formatDigits('${c.blockedDuplicates.length}', c.usePersianDigits)} ${s.t('stat_blocked')}',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.65),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 18),

        // Audio Permission Banner on Android if not yet granted
        if (c.isAndroidDevice && !c.hasAudioPermission) ...[
          GlassCard(
            borderRadius: 22,
            blurSigma: 20,
            tintColor: const Color(0xFF47E1FF),
            fillOpacity: 0.16,
            borderOpacity: 0.30,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.folder_open_rounded, color: Color(0xFF8BEFFF), size: 22),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        s.t('grant_perm_title'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  s.t('grant_perm_sub'),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.72),
                    fontSize: 11.8,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF0A0A12),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: () => c.runDeviceScan(),
                      child: Text(
                        s.t('grant_access'),
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: c.openAppSettings,
                      child: Text(
                        s.t('open_settings'),
                        style: const TextStyle(color: Color(0xFF9BE6FF), fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Hero Glass Featured Banner
        GlassCard(
          borderRadius: 28,
          blurSigma: c.glassBlurSigma,
          tintColor: c.currentTrack.primaryColor,
          fillOpacity: 0.16,
          borderOpacity: 0.26,
          onTap: () => c.setTab(AppTab.player),
          child: SizedBox(
            height: 184,
            child: Stack(
              children: [
                Positioned(
                  right: isFa ? null : -18,
                  left: isFa ? -18 : null,
                  top: -12,
                  bottom: -12,
                  child: Opacity(
                    opacity: 0.92,
                    child: TrackCover(
                      track: c.currentTrack,
                      size: 208,
                      circular: true,
                    ),
                  ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: isFa ? Alignment.centerRight : Alignment.centerLeft,
                        end: isFa ? Alignment.centerLeft : Alignment.centerRight,
                        colors: [
                          const Color(0xFF0A0714).withValues(alpha: 0.88),
                          const Color(0xFF0A0714).withValues(alpha: 0.56),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.54, 1.0],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3.5),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.white.withValues(alpha: 0.14),
                        ),
                        child: Text(
                          s.t('badge_auto'),
                          style: const TextStyle(
                            color: Color(0xFF91E3FF),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: 215,
                        child: Text(
                          s.t('smart_mix_hero'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      SizedBox(
                        width: 210,
                        child: Text(
                          s.t('smart_mix_desc'),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.68),
                            fontSize: 12,
                            height: 1.35,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.play_arrow_rounded,
                                color: Color(0xFF0A0A12), size: 18),
                            const SizedBox(width: 4),
                            Text(
                              s.t('listen_now'),
                              style: const TextStyle(
                                color: Color(0xFF0A0A12),
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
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

        const SizedBox(height: 24),

        // Smart Auto-Playlists Carousel (2x2 glass cover mosaic)
        Row(
          children: [
            Text(
              s.t('auto_playlists'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () {
                c.setLibrarySubTab(4);
                c.setTab(AppTab.library);
              },
              child: Text(
                s.t('see_all'),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 12.5,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 178,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: playlists.length,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (_, i) {
              final pl = playlists[i];
              final plTracks = c.tracks
                  .where((t) => pl.trackIds.contains(t.id))
                  .take(4)
                  .toList();
              return SizedBox(
                width: 148,
                child: GlassCard(
                  borderRadius: 22,
                  blurSigma: 20,
                  tintColor: pl.accentColor,
                  fillOpacity: 0.10,
                  borderOpacity: 0.18,
                  padding: const EdgeInsets.all(10),
                  onTap: () {
                    if (plTracks.isNotEmpty) {
                      c.playTrackById(plTracks.first.id, openPlayer: true);
                    }
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 2x2 miniature album mosaic
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: GridView.builder(
                            physics: const NeverScrollableScrollPhysics(),
                            padding: EdgeInsets.zero,
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 2,
                              mainAxisSpacing: 2,
                            ),
                            itemCount: 4,
                            itemBuilder: (_, gi) {
                              final t = plTracks.isNotEmpty
                                  ? plTracks[gi % plTracks.length]
                                  : c.tracks[gi % c.tracks.length];
                              return TrackCover(track: t, size: 54, borderRadius: 0);
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        pl.title(isFa),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${AppStrings.formatDigits('${pl.trackIds.length}', c.usePersianDigits)} ${s.t('tracks_count')}',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.56),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 24),

        // New Discoveries List
        Row(
          children: [
            Text(
              s.t('new_discoveries'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () {
                c.setLibrarySubTab(0);
                c.setTab(AppTab.library);
              },
              child: Text(
                s.t('see_all'),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 12.5,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...discoveries.map((t) {
          final isCurrent = t.id == c.currentTrack.id;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: GlassCard(
              borderRadius: 18,
              blurSigma: 18,
              tintColor: isCurrent ? t.primaryColor : Colors.white,
              fillOpacity: isCurrent ? 0.16 : 0.06,
              borderOpacity: isCurrent ? 0.30 : 0.12,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              onTap: () => c.playTrackById(t.id, openPlayer: false),
              child: Row(
                children: [
                  TrackCover(track: t, size: 48, borderRadius: 13),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                t.displayTitle(isFa),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            if (t.isNew) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  color: const Color(0xFF47E1FF).withValues(alpha: 0.2),
                                ),
                                child: Text(
                                  s.t('badge_new'),
                                  style: const TextStyle(
                                    color: Color(0xFF8BEFFF),
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${t.displayArtist(isFa)} · ${t.displayGenre(isFa)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.58),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (isCurrent)
                    AnimatedEqualizerBars(
                      playing: c.isPlaying,
                      color: const Color(0xFF91E3FF),
                      height: 16,
                    )
                  else
                    Text(
                      AppStrings.formatDuration(t.durationMs, c.usePersianDigits),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.6),
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
