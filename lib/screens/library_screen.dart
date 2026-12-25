import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../l10n/app_strings.dart';
import '../models/music_models.dart';
import '../state/app_controller.dart';
import '../theme/glass_widgets.dart';

class LibraryScreen extends StatefulWidget {
  final AppController controller;

  const LibraryScreen({super.key, required this.controller});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openCollectionSheet(BuildContext context, String title, String subtitle, List<Track> items) {
    final c = widget.controller;
    final s = c.s;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Directionality(
        textDirection: c.isFa ? TextDirection.rtl : TextDirection.ltr,
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
            child: Container(
              height: MediaQuery.of(ctx).size.height * 0.68,
              decoration: BoxDecoration(
                color: const Color(0xFF0A0812).withValues(alpha: 0.88),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                    child: Row(
                      children: [
                        if (items.isNotEmpty)
                          TrackCover(track: items.first, size: 52, borderRadius: 14),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                subtitle,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.6),
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (items.isNotEmpty)
                          GlassCard(
                            borderRadius: 20,
                            blurSigma: 18,
                            fillOpacity: 0.22,
                            borderOpacity: 0.36,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            onTap: () {
                              Navigator.pop(ctx);
                              c.playTrackById(items.first.id, openPlayer: true);
                            },
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 18),
                                const SizedBox(width: 4),
                                Text(
                                  s.t('play_all'),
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
                  ),
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      itemCount: items.length,
                      separatorBuilder: (_, _) => Divider(
                        height: 1,
                        color: Colors.white.withValues(alpha: 0.06),
                      ),
                      itemBuilder: (_, i) {
                        final t = items[i];
                        return ListTile(
                          leading: TrackCover(track: t, size: 46, borderRadius: 12),
                          title: Text(
                            t.displayTitle(c.isFa),
                            style: const TextStyle(color: Colors.white, fontSize: 14.5),
                          ),
                          subtitle: Text(
                            t.displayArtist(c.isFa),
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.56),
                              fontSize: 12,
                            ),
                          ),
                          trailing: Text(
                            AppStrings.formatDuration(t.durationMs, c.usePersianDigits),
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.6),
                              fontSize: 12,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                          onTap: () {
                            Navigator.pop(ctx);
                            c.playTrackById(t.id, openPlayer: true);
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
      ),
    );
  }

  void _openCreatePlaylistDialog(BuildContext context) {
    final c = widget.controller;
    final s = c.s;
    final nameCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: c.isFa ? TextDirection.rtl : TextDirection.ltr,
        child: AlertDialog(
          backgroundColor: const Color(0xFF141122),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: Colors.white.withValues(alpha: 0.16)),
          ),
          title: Text(s.t('create_playlist'), style: const TextStyle(color: Colors.white)),
          content: TextField(
            controller: nameCtrl,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: s.t('playlist_name_hint'),
              hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.45)),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.18)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFF8BE2FF)),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(s.t('cancel'), style: TextStyle(color: Colors.white.withValues(alpha: 0.65))),
            ),
            TextButton(
              onPressed: () {
                c.createCustomPlaylist(nameCtrl.text);
                Navigator.pop(ctx);
              },
              child: Text(s.t('create'), style: const TextStyle(color: Color(0xFF8BE2FF))),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final s = c.s;
    final isFa = c.isFa;
    final subTabs = [
      s.t('tab_tracks'),
      s.t('tab_artists'),
      s.t('tab_albums'),
      s.t('tab_genres'),
      s.t('tab_playlists'),
    ];

    return Column(
      children: [
        // Header + Search Bar + Segmented Glass Pills
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.t('nav_library'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 27,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          s.t('all_auto_categorized'),
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.56),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GlassIconButton(
                    icon: c.isScanning ? Icons.sync_rounded : Icons.refresh_rounded,
                    size: 40,
                    active: c.isScanning,
                    onTap: () => c.runDeviceScan(),
                  ),
                  const SizedBox(width: 8),
                  GlassIconButton(
                    icon: Icons.add_rounded,
                    size: 40,
                    onTap: () => _openCreatePlaylistDialog(context),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              GlassCard(
                borderRadius: 20,
                blurSigma: 20,
                fillOpacity: 0.08,
                borderOpacity: 0.14,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: c.setSearchQuery,
                  style: const TextStyle(color: Colors.white, fontSize: 13.5),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    icon: Icon(Icons.search_rounded, color: Colors.white.withValues(alpha: 0.58)),
                    hintText: s.t('search_hint'),
                    hintStyle: TextStyle(
                      color: Colors.white.withValues(alpha: 0.44),
                      fontSize: 13,
                    ),
                    suffixIcon: c.searchQuery.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchCtrl.clear();
                              c.setSearchQuery('');
                            },
                            icon: const Icon(Icons.close_rounded, color: Colors.white54, size: 18),
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              ShaderMask(
                shaderCallback: (bounds) => LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    isFa ? Colors.transparent : Colors.white,
                    Colors.white,
                    Colors.white,
                    isFa ? Colors.white : Colors.transparent,
                  ],
                  stops: const [0.0, 0.08, 0.92, 1.0],
                ).createShader(bounds),
                blendMode: BlendMode.dstIn,
                child: SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    itemCount: subTabs.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final active = c.librarySubTab == i;
                      return IosPressScale(
                        pressedScale: 0.90,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          c.setLibrarySubTab(i);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 240),
                          curve: Curves.easeOutBack,
                          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            color: active
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.09),
                            border: Border.all(
                              color: active
                                  ? Colors.white
                                  : Colors.white.withValues(alpha: 0.16),
                            ),
                            boxShadow: active
                                ? [
                                    BoxShadow(
                                      color: Colors.white.withValues(alpha: 0.24),
                                      blurRadius: 12,
                                    ),
                                  ]
                                : null,
                          ),
                          child: Text(
                            subTabs[i],
                            style: TextStyle(
                              color: active
                                  ? const Color(0xFF0A0A12)
                                  : Colors.white.withValues(alpha: 0.84),
                              fontSize: 12.5,
                              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              if (c.librarySubTab == 0) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(
                      Icons.swipe_rounded,
                      size: 13.5,
                      color: Colors.white.withValues(alpha: 0.44),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      s.t('swipe_hint'),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.44),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Dynamic Body per Smart Category
        Expanded(
          child: _buildCategoryBody(context, c, s, isFa),
        ),
      ],
    );
  }

  Widget _buildCategoryBody(BuildContext context, AppController c, AppStrings s, bool isFa) {
    switch (c.librarySubTab) {
      case 1:
        final entries = c.tracksByArtist.entries.toList();
        return GridView.builder(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 185),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.90,
          ),
          itemCount: entries.length,
          itemBuilder: (_, i) {
            final entry = entries[i];
            final sample = entry.value.first;
            return GlassCard(
              borderRadius: 22,
              blurSigma: 18,
              tintColor: sample.primaryColor,
              fillOpacity: 0.10,
              padding: const EdgeInsets.all(14),
              onTap: () => _openCollectionSheet(
                context,
                entry.key,
                '${AppStrings.formatDigits('${entry.value.length}', c.usePersianDigits)} ${s.t('tracks_count')}',
                entry.value,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: sample.primaryColor.withValues(alpha: 0.75),
                        width: 1.8,
                      ),
                    ),
                    child: TrackCover(track: sample, size: 84, circular: true),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    entry.key,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${AppStrings.formatDigits('${entry.value.length}', c.usePersianDigits)} ${s.t('tracks_count')}',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.56),
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            );
          },
        );

      case 2:
        final entries = c.tracksByAlbum.entries.toList();
        return GridView.builder(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 185),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.84,
          ),
          itemCount: entries.length,
          itemBuilder: (_, i) {
            final entry = entries[i];
            final sample = entry.value.first;
            return GlassCard(
              borderRadius: 22,
              blurSigma: 18,
              fillOpacity: 0.08,
              padding: const EdgeInsets.all(10),
              onTap: () => _openCollectionSheet(
                context,
                entry.key,
                sample.displayArtist(isFa),
                entry.value,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: SizedBox.expand(
                        child: TrackCover(track: sample, size: 150, borderRadius: 15),
                      ),
                    ),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    entry.key,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    sample.displayArtist(isFa),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.56),
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            );
          },
        );

      case 3:
        final entries = c.tracksByGenre.entries.toList();
        return GridView.builder(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 185),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.45,
          ),
          itemCount: entries.length,
          itemBuilder: (_, i) {
            final entry = entries[i];
            final sample = entry.value.first;
            return GlassCard(
              borderRadius: 22,
              blurSigma: 20,
              tintColor: sample.primaryColor,
              fillOpacity: 0.24,
              borderOpacity: 0.28,
              padding: const EdgeInsets.all(14),
              onTap: () => _openCollectionSheet(
                context,
                entry.key,
                '${AppStrings.formatDigits('${entry.value.length}', c.usePersianDigits)} ${s.t('tracks_count')}',
                entry.value,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.auto_awesome_mosaic_rounded, color: Colors.white70, size: 18),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: Colors.black.withValues(alpha: 0.28),
                        ),
                        child: Text(
                          AppStrings.formatDigits('${entry.value.length}', c.usePersianDigits),
                          style: const TextStyle(color: Colors.white, fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    entry.key,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            );
          },
        );

      case 4:
        final playlists = c.smartPlaylists;
        return ListView.separated(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 185),
          itemCount: playlists.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (_, i) {
            final pl = playlists[i];
            final plTracks = c.tracks.where((t) => pl.trackIds.contains(t.id)).toList();
            return GlassCard(
              borderRadius: 20,
              blurSigma: 20,
              tintColor: pl.accentColor,
              fillOpacity: 0.12,
              borderOpacity: 0.22,
              padding: const EdgeInsets.all(14),
              onTap: () => _openCollectionSheet(
                context,
                pl.title(isFa),
                pl.subtitle(isFa),
                plTracks,
              ),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(
                        colors: [
                          pl.accentColor.withValues(alpha: 0.85),
                          pl.accentColor.withValues(alpha: 0.30),
                        ],
                      ),
                    ),
                    child: Icon(pl.icon, color: Colors.white, size: 25),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                pl.title(isFa),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            if (pl.isAuto) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  color: Colors.white.withValues(alpha: 0.14),
                                ),
                                child: Text(
                                  s.t('badge_auto'),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          pl.subtitle(isFa),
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
                  Text(
                    '${AppStrings.formatDigits('${plTracks.length}', c.usePersianDigits)} ${s.t('tracks_count')}',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.72),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            );
          },
        );

      default:
        final tracks = c.filteredTracks;
        if (tracks.isEmpty) {
          return Center(
            child: Text(
              s.t('no_results'),
              style: TextStyle(color: Colors.white.withValues(alpha: 0.58), fontSize: 14),
            ),
          );
        }
        return ListView.separated(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 185),
          itemCount: tracks.length,
          separatorBuilder: (_, _) => Divider(
            height: 1,
            color: Colors.white.withValues(alpha: 0.06),
          ),
          itemBuilder: (_, i) {
            final t = tracks[i];
            final isCurrent = t.id == c.currentTrack.id;
            return Dismissible(
              key: ValueKey('lib_track_${t.id}'),
              confirmDismiss: (direction) async {
                HapticFeedback.mediumImpact();
                if (direction == DismissDirection.startToEnd) {
                  c.toggleLike(t.id);
                } else {
                  c.playNextInQueue(t.id);
                }
                return false;
              },
              background: Container(
                margin: const EdgeInsets.symmetric(vertical: 4),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFFFF5E97).withValues(alpha: 0.36),
                      const Color(0xFFFF5E97).withValues(alpha: 0.08),
                    ],
                    begin: isFa ? Alignment.centerRight : Alignment.centerLeft,
                    end: isFa ? Alignment.centerLeft : Alignment.centerRight,
                  ),
                  border: Border.all(
                    color: const Color(0xFFFF5E97).withValues(alpha: 0.42),
                    width: 0.9,
                  ),
                ),
                alignment: isFa ? Alignment.centerRight : Alignment.centerLeft,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      t.isLiked ? Icons.heart_broken_rounded : Icons.favorite_rounded,
                      color: const Color(0xFFFF88B5),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      s.t('swipe_favorite'),
                      style: const TextStyle(
                        color: Color(0xFFFFB2D0),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              secondaryBackground: Container(
                margin: const EdgeInsets.symmetric(vertical: 4),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF69D2FF).withValues(alpha: 0.36),
                      const Color(0xFF69D2FF).withValues(alpha: 0.08),
                    ],
                    begin: isFa ? Alignment.centerLeft : Alignment.centerRight,
                    end: isFa ? Alignment.centerRight : Alignment.centerLeft,
                  ),
                  border: Border.all(
                    color: const Color(0xFF69D2FF).withValues(alpha: 0.42),
                    width: 0.9,
                  ),
                ),
                alignment: isFa ? Alignment.centerLeft : Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      s.t('swipe_play_next'),
                      style: const TextStyle(
                        color: Color(0xFFA7E8FF),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.playlist_play_rounded,
                      color: Color(0xFF8BE2FF),
                      size: 22,
                    ),
                  ],
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  HapticFeedback.selectionClick();
                  c.playTrackById(t.id, openPlayer: false);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                  child: Row(
                    children: [
                      TrackCover(track: t, size: 50, borderRadius: 13),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t.displayTitle(isFa),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: isCurrent ? const Color(0xFF9BE6FF) : Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${t.displayArtist(isFa)} · ${t.displayAlbum(isFa)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.56),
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
                          color: const Color(0xFF9BE6FF),
                          height: 15,
                        )
                      else
                        Text(
                          AppStrings.formatDuration(t.durationMs, c.usePersianDigits),
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.62),
                            fontSize: 12.5,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
    }
  }
}
