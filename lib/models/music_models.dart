import 'package:material_ui/material_ui.dart';

class LyricLine {
  final int? timeMs;
  final String text;

  const LyricLine({this.timeMs, required this.text});

  Map<String, dynamic> toJson() => {
        'timeMs': timeMs,
        'text': text,
      };

  factory LyricLine.fromJson(Map<String, dynamic> map) => LyricLine(
        timeMs: (map['timeMs'] as num?)?.toInt(),
        text: map['text']?.toString() ?? '',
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
  final List<String> lyricsEn;
  final List<String> lyricsFa;
  final int matchScore;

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
    this.lyricsEn = const [],
    this.lyricsFa = const [],
    this.matchScore = 92,
  });

  String displayTitle(bool isFa) => isFa && titleFa.isNotEmpty ? titleFa : title;
  String displayArtist(bool isFa) => isFa && artistFa.isNotEmpty ? artistFa : artist;
  String displayAlbum(bool isFa) => isFa && albumFa.isNotEmpty ? albumFa : album;
  String displayGenre(bool isFa) => isFa && genreFa.isNotEmpty ? genreFa : genre;
  List<String> displayLyrics(bool isFa) =>
      isFa && lyricsFa.isNotEmpty ? lyricsFa : lyricsEn;

  Track copyWith({
    String? title,
    String? titleFa,
    String? artist,
    String? artistFa,
    String? album,
    String? albumFa,
    String? genre,
    String? genreFa,
    String? coverFilePath,
    Color? primaryColor,
    Color? secondaryColor,
    int? playCount,
    bool? isLiked,
    bool? isNew,
    int? durationMs,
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
      lyricsEn: lyricsEn,
      lyricsFa: lyricsFa,
      matchScore: matchScore,
    );
  }
}

class BlockedDuplicate {
  final String id;
  final String title;
  final String artist;
  final String reasonKey; // 'hash_match' | 'meta_match'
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
        'detectedAtMs': detectedAt.millisecondsSinceEpoch,
      };

  factory BlockedDuplicate.fromJson(Map<String, dynamic> map) {
    return BlockedDuplicate(
      id: map['id']?.toString() ?? 'dup',
      title: map['title']?.toString() ?? '',
      artist: map['artist']?.toString() ?? '',
      reasonKey: map['reasonKey']?.toString() ?? 'meta_match',
      matchedTitle: map['matchedTitle']?.toString() ?? '',
      fingerprint: map['fingerprint']?.toString() ?? '000000000000',
      detectedAt: DateTime.fromMillisecondsSinceEpoch(
        (map['detectedAtMs'] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch,
      ),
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
  final List<double> gains; // 5 bands: 60Hz, 230Hz, 910Hz, 3.6kHz, 14kHz (-1..1)

  const EqPreset({
    required this.id,
    required this.nameFa,
    required this.nameEn,
    required this.gains,
  });

  String name(bool isFa) => isFa ? nameFa : nameEn;
}

enum TrackRepeatMode { off, all, one }

enum AppTab { home, library, player, similar, smartGuard }
