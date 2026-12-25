import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class NativeAudioBridge {
  static const MethodChannel _method = MethodChannel('com.auraglass.music/engine');
  static const EventChannel _events = EventChannel('com.auraglass.music/events');

  bool get isAndroid => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Stream<Map<String, dynamic>> get events {
    if (!isAndroid) return const Stream.empty();
    return _events
        .receiveBroadcastStream()
        .where((event) => event is Map)
        .map((event) => Map<String, dynamic>.from(event as Map));
  }

  Future<bool> hasAudioPermission() async {
    if (!isAndroid) return true;
    try {
      return await _method.invokeMethod<bool>('hasAudioPermission') ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> requestAudioPermission() async {
    if (!isAndroid) return true;
    try {
      return await _method.invokeMethod<bool>('requestAudioPermission') ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> hasNotificationPermission() async {
    if (!isAndroid) return true;
    try {
      return await _method.invokeMethod<bool>('hasNotificationPermission') ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> requestNotificationPermission() async {
    if (!isAndroid) return true;
    try {
      return await _method.invokeMethod<bool>('requestNotificationPermission') ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, bool>> requestStartupPermissions() async {
    if (!isAndroid) return {'audio': true, 'notification': true};
    try {
      final res = await _method.invokeMethod<dynamic>('requestStartupPermissions');
      if (res is Map) {
        return {
          'audio': res['audio'] == true,
          'notification': res['notification'] == true,
        };
      }
    } catch (_) {}
    return {
      'audio': await hasAudioPermission(),
      'notification': await hasNotificationPermission(),
    };
  }

  Future<bool> openAppSettings() async {
    if (!isAndroid) return false;
    try {
      return await _method.invokeMethod<bool>('openAppSettings') ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> openNotificationSettings() async {
    if (!isAndroid) return false;
    try {
      return await _method.invokeMethod<bool>('openNotificationSettings') ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> openBatterySettings() async {
    if (!isAndroid) return false;
    try {
      return await _method.invokeMethod<bool>('openBatterySettings') ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>?> scanDeviceAudio({bool strictDupe = true}) async {
    if (!isAndroid) return null;
    try {
      final res = await _method.invokeMethod<dynamic>('scanDeviceAudio', {
        'strictDupe': strictDupe,
      });
      if (res is Map) return Map<String, dynamic>.from(res);
    } catch (_) {}
    return null;
  }

  Future<bool> playSource({
    String? contentUri,
    String? assetPath,
    bool looping = false,
    int startPosMs = 0,
  }) async {
    if (!isAndroid) return false;
    try {
      return await _method.invokeMethod<bool>('playSource', {
            'contentUri': contentUri,
            'assetPath': assetPath,
            'looping': looping,
            'startPosMs': startPosMs,
          }) ??
          false;
    } catch (_) {
      return false;
    }
  }

  Future<void> pause() async {
    if (!isAndroid) return;
    try {
      await _method.invokeMethod('pause');
    } catch (_) {}
  }

  Future<void> resume() async {
    if (!isAndroid) return;
    try {
      await _method.invokeMethod('resume');
    } catch (_) {}
  }

  Future<void> seekTo(int positionMs) async {
    if (!isAndroid) return;
    try {
      await _method.invokeMethod('seekTo', {'positionMs': positionMs});
    } catch (_) {}
  }

  Future<void> stop() async {
    if (!isAndroid) return;
    try {
      await _method.invokeMethod('stop');
    } catch (_) {}
  }

  Future<void> updateNowPlaying({
    required String title,
    required String artist,
    String? album,
    int durationMs = 0,
    int positionMs = 0,
    int? accentColor,
    required bool isPlaying,
    String? coverFilePath,
    String? coverAsset,
    bool showNotification = true,
  }) async {
    if (!isAndroid) return;
    try {
      await _method.invokeMethod('updateNowPlaying', {
        'title': title,
        'artist': artist,
        'album': album ?? 'Sona',
        'durationMs': durationMs,
        'positionMs': positionMs,
        'accentColor': accentColor,
        'isPlaying': isPlaying,
        'coverFilePath': coverFilePath,
        'coverAsset': coverAsset,
        'showNotification': showNotification,
      });
    } catch (_) {}
  }

  Future<Map<String, dynamic>?> fetchOnlineLyrics({
    required String title,
    required String artist,
    int durationMs = 0,
  }) async {
    if (!isAndroid) return null;
    try {
      final res = await _method.invokeMethod<dynamic>('fetchOnlineLyrics', {
        'title': title,
        'artist': artist,
        'durationMs': durationMs,
      });
      if (res is Map) return Map<String, dynamic>.from(res);
    } catch (_) {}
    return null;
  }

  Future<void> saveState(String json) async {
    if (!isAndroid) return;
    try {
      await _method.invokeMethod('saveState', {'json': json});
    } catch (_) {}
  }

  Future<String?> loadState() async {
    if (!isAndroid) return null;
    try {
      return await _method.invokeMethod<String>('loadState');
    } catch (_) {
      return null;
    }
  }
}
