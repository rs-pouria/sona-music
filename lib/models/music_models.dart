import 'package:material_ui/material_ui.dart';

enum AppTab { home, library, player, similar, smartGuard }

enum TrackRepeatMode { off, all, one }

class WallpaperTheme {
  final String id;
  final String assetPath;
  final String labelEn;
  final String labelFa;
  final Color primaryColor;
  final Color secondaryColor;
  final double scrimOpacity;

  const WallpaperTheme({
    required this.id,
    required this.assetPath,
    required this.labelEn,
    required this.labelFa,
    required this.primaryColor,
    required this.secondaryColor,
    this.scrimOpacity = 0.28,
  });

  String label(bool isFa) => isFa ? labelFa : labelEn;

  static const List<WallpaperTheme> presets = [
    WallpaperTheme(
      id: 'aurora',
      assetPath: 'assets/wallpapers/wall_aurora.jpg',
      labelEn: 'Silver Aurora',
      labelFa: 'شفق نقره‌ای',
      primaryColor: Color(0xFF9AD8FF),
      secondaryColor: Color(0xFF4A6FA5),
      scrimOpacity: 0.28,
    ),
    WallpaperTheme(
      id: 'earth',
      assetPath: 'assets/wallpapers/wall_earth.jpg',
      labelEn: 'Orbital Dawn',
      labelFa: 'افق مدار',
      primaryColor: Color(0xFF69C9FF),
      secondaryColor: Color(0xFF1D4E89),
      scrimOpacity: 0.30,
    ),
    WallpaperTheme(
      id: 'sapphire',
      assetPath: 'assets/wallpapers/wall_sapphire.jpg',
      labelEn: 'Sapphire Dunes',
      labelFa: 'کویر لاجوردی',
      primaryColor: Color(0xFF64B5F6),
      secondaryColor: Color(0xFFD4927A),
      scrimOpacity: 0.24,
    ),
    WallpaperTheme(
      id: 'twilight',
      assetPath: 'assets/wallpapers/wall_twilight.jpg',
      labelEn: 'Velvet Dusk',
      labelFa: 'گرگ‌ومیش مخملی',
      primaryColor: Color(0xFFD89BC2),
      secondaryColor: Color(0xFF463B6B),
      scrimOpacity: 0.26,
    ),
    WallpaperTheme(
      id: 'milkyway',
      assetPath: 'assets/wallpapers/wall_milkyway.jpg',
      labelEn: 'Milky Way',
      labelFa: 'راه شیری',
      primaryColor: Color(0xFF8CC5FF),
      secondaryColor: Color(0xFF284166),
      scrimOpacity: 0.28,
    ),
    WallpaperTheme(
      id: 'gargantua',
      assetPath: 'assets/wallpapers/wall_gargantua.jpg',
      labelEn: 'Event Horizon',
      labelFa: 'افق رویداد',
      primaryColor: Color(0xFFE9A86A),
      secondaryColor: Color(0xFF5E8CA8),
      scrimOpacity: 0.34,
    ),
  ];

  static WallpaperTheme byId(String id) =>
      presets.firstWhere((w) => w.id == id, orElse: () => presets.first);
}

class LyricLine {
  final String text;
  final int? timeMs;

  const LyricLine({required this.text, this.timeMs});

  factory LyricLine.fromJson(Map<String, dynamic> json) => LyricLine(
        text: json['text']?.toString() ?? '',
        timeMs: (json['timeMs'] as num?)?.toInt(),
      );
}

class Track {
  final String id;
  final String title;
  final String titleFa;
  final String artist;
  final String artistFa;
  final String album;
  final String albumFa;
  final String genre;
  final String genreFa;
  final int durationMs;
  final String coverAsset;
  final String? coverFilePath;
  final String? contentUri;
  final String? audioAsset;
  final Color primaryColor;
  final Color secondaryColor;
  final String qualityBadge;
  final String fingerprint;
  final DateTime addedAt;
  final int playCount;
  final bool isLiked;
  final bool isNew;
  final bool isLocal;
  final int matchScore;
  final List<String> lyricsEn;
  final List<String> lyricsFa;

  const Track({
    required this.id,
    required this.title,
    required this.titleFa,
    required this.artist,
    required this.artistFa,
    required this.album,
    required this.albumFa,
    required this.genre,
    required this.genreFa,
    required this.durationMs,
    required this.coverAsset,
    this.coverFilePath,
    this.contentUri,
    this.audioAsset,
    required this.primaryColor,
    required this.secondaryColor,
    required this.qualityBadge,
    required this.fingerprint,
    required this.addedAt,
    this.playCount = 0,
    this.isLiked = false,
    this.isNew = false,
    this.isLocal = false,
    this.matchScore = 92,
    this.lyricsEn = const [],
    this.lyricsFa = const [],
  });

  String displayTitle(bool isFa) => isFa ? titleFa : title;
  String displayArtist(bool isFa) => isFa ? artistFa : artist;
  String displayAlbum(bool isFa) => isFa ? albumFa : album;
  String displayGenre(bool isFa) => isFa ? genreFa : genre;

  List<String> displayLyrics(bool isFa) {
    final list = isFa ? lyricsFa : lyricsEn;
    if (list.isNotEmpty) return list;
    return isFa
        ? [
            'در سکوتِ نور و شیشه، موجِ صدا جان می‌گیرد',
            'هر نت مثل نسیمی آرام بر افق شب می‌نشیند',
            'چشم‌هایت را ببند و با ریتمِ آرام همراه شو',
            'سُنا — صدایی شفاف، بی‌تکرار و همیشه زنده',
          ]
        : [
            'Through velvet glass and quiet light, sound wakes',
            'Every chord floats softly across the midnight rim',
            'Close your eyes and drift inside the pulse',
            'Sona — crystal clear, effortless, alive',
          ];
  }

  Track copyWith({
    String? title,
    String? titleFa,
    String? artist,
    String? artistFa,
    String? album,
    String? albumFa,
    String? genre,
    String? genreFa,
    int? durationMs,
    String? coverFilePath,
    Color? primaryColor,
    Color? secondaryColor,
    bool? isLiked,
    int? playCount,
    bool? isNew,
  }) {
    return Track(
      id: id,
      title: title ?? this.title,
      titleFa: titleFa ?? this.titleFa,
      artist: artist ?? this.artist,
      artistFa: artistFa ?? this.artistFa,
      album: album ?? this.album,
      albumFa: albumFa ?? this.albumFa,
      genre: genre ?? this.genre,
      genreFa: genreFa ?? this.genreFa,
      durationMs: durationMs ?? this.durationMs,
      coverAsset: coverAsset,
      coverFilePath: coverFilePath ?? this.coverFilePath,
      contentUri: contentUri,
      audioAsset: audioAsset,
      primaryColor: primaryColor ?? this.primaryColor,
      secondaryColor: secondaryColor ?? this.secondaryColor,
      qualityBadge: qualityBadge,
      fingerprint: fingerprint,
      addedAt: addedAt,
      playCount: playCount ?? this.playCount,
      isLiked: isLiked ?? this.isLiked,
      isNew: isNew ?? this.isNew,
      isLocal: isLocal,
      matchScore: matchScore,
      lyricsEn: lyricsEn,
      lyricsFa: lyricsFa,
    );
  }
}

class BlockedDuplicate {
  final String id;
  final String title;
  final String artist;
  final String reasonKey;
  final String matchedTitle;
  final String fingerprint;
  final DateTime detectedAt;

  const BlockedDuplicate({
    required this.id,
    required this.title,
    required this.artist,
    required this.reasonKey,
    required this.matchedTitle,
    required this.fingerprint,
    required this.detectedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'artist': artist,
        'reasonKey': reasonKey,
        'matchedTitle': matchedTitle,
        'fingerprint': fingerprint,
        'detectedAt': detectedAt.toIso8601String(),
      };

  factory BlockedDuplicate.fromJson(Map<String, dynamic> json) {
    return BlockedDuplicate(
      id: json['id']?.toString() ?? 'dup',
      title: json['title']?.toString() ?? 'Unknown',
      artist: json['artist']?.toString() ?? 'Unknown',
      reasonKey: json['reasonKey']?.toString() ?? 'meta_match',
      matchedTitle: json['matchedTitle']?.toString() ?? 'Unknown',
      fingerprint: json['fingerprint']?.toString() ?? '0000',
      detectedAt: DateTime.tryParse(json['detectedAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}

class SmartPlaylist {
  final String id;
  final String titleFa;
  final String titleEn;
  final String subtitleFa;
  final String subtitleEn;
  final IconData icon;
  final Color accentColor;
  final List<String> trackIds;
  final bool isAuto;

  const SmartPlaylist({
    required this.id,
    required this.titleFa,
    required this.titleEn,
    required this.subtitleFa,
    required this.subtitleEn,
    required this.icon,
    required this.accentColor,
    required this.trackIds,
    this.isAuto = true,
  });

  String title(bool isFa) => isFa ? titleFa : titleEn;
  String subtitle(bool isFa) => isFa ? subtitleFa : subtitleEn;
}

class EqPreset {
  final String id;
  final String nameFa;
  final String nameEn;
  final List<double> gains;

  const EqPreset({
    required this.id,
    required this.nameFa,
    required this.nameEn,
    required this.gains,
  });

  String name(bool isFa) => isFa ? nameFa : nameEn;
}
