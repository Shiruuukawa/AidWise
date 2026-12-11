import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import 'app_version.dart';
import 'project_links.dart';

enum UpdateStatus { available, current, none, unavailable, invalidTag }

class ReleaseAsset {
  final String name;
  final Uri url;
  final int size;
  final String? sha256;

  const ReleaseAsset(this.name, this.url, this.size, this.sha256);

  static ReleaseAsset? fromJson(dynamic data, String tag) {
    if (data is! Map || data['state'] != 'uploaded') return null;
    final name = data['name'];
    final rawUrl = data['browser_download_url'];
    final size = data['size'];
    if (name is! String || rawUrl is! String || size is! int || size <= 0) {
      return null;
    }
    final url = Uri.tryParse(rawUrl);
    if (url == null ||
        url.scheme != 'https' ||
        url.host != 'github.com' ||
        url.userInfo.isNotEmpty ||
        url.hasPort ||
        url.hasQuery ||
        url.hasFragment) {
      return null;
    }
    final segments = url.pathSegments;
    if (segments.length != 6 ||
        segments[0] != 'Shiruuukawa' ||
        segments[1] != 'AidWise' ||
        segments[2] != 'releases' ||
        segments[3] != 'download' ||
        segments[4] != tag ||
        segments[5] != name) {
      return null;
    }
    final digest = data['digest'];
    final match = digest is String
        ? RegExp(r'^sha256:([a-fA-F0-9]{64})$').firstMatch(digest)
        : null;
    return ReleaseAsset(name, url, size, match?.group(1)?.toLowerCase());
  }
}

class UpdateResult {
  final UpdateStatus status;
  final String? version;
  final List<ReleaseAsset> assets;
  const UpdateResult(this.status, [this.version, this.assets = const []]);

  String get displayVersion =>
      (version ?? '').replaceFirst(RegExp(r'^[vV]'), '').split('+').first;
}

class UpdateService {
  static List<int>? parseVersion(String tag) {
    final match = RegExp(r'^[vV]?(\d+)\.(\d+)\.(\d+)(?:\+\d+)?$')
        .firstMatch(tag.trim());
    if (match == null) return null;
    final parts = [for (var i = 1; i <= 3; i++) int.tryParse(match.group(i)!)];
    if (parts.any((part) => part == null)) return null;
    return parts.cast<int>();
  }

  static int? compareVersions(String remote, String local) {
    final a = parseVersion(remote);
    final b = parseVersion(local);
    if (a == null || b == null) return null;
    for (var i = 0; i < 3; i++) {
      if (a[i] != b[i]) return a[i].compareTo(b[i]);
    }
    return 0;
  }

  static ReleaseAsset? selectAsset(UpdateResult release, String architecture) {
    if (!const {'arm32', 'arm64', 'x64', 'universal'}.contains(architecture)) {
      return null;
    }
    final version = release.displayVersion;
    final expected = 'aidwise-v$version-$architecture.apk'.toLowerCase();
    final matches = release.assets
        .where((asset) => asset.name.toLowerCase() == expected)
        .toList();
    return matches.length == 1 ? matches.single : null;
  }

  static ReleaseAsset? checksumAsset(UpdateResult release) {
    final matches = release.assets
        .where((a) => a.name == 'SHA256SUMS')
        .toList();
    return matches.length == 1 ? matches.single : null;
  }

  static Future<UpdateResult> check({http.Client? client}) async {
    final connection = client ?? http.Client();
    try {
      final response = await connection
          .get(
            Uri.parse(aidWiseReleaseApi),
            headers: {'Accept': 'application/vnd.github+json'},
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 404) {
        return const UpdateResult(UpdateStatus.none);
      }
      if (response.statusCode != 200) {
        return const UpdateResult(UpdateStatus.unavailable);
      }
      final data = jsonDecode(response.body);
      if (data is! Map || data['tag_name'] is! String) {
        return const UpdateResult(UpdateStatus.invalidTag);
      }
      if (data['draft'] == true || data['prerelease'] == true) {
        return const UpdateResult(UpdateStatus.unavailable);
      }
      final tag = data['tag_name'] as String;
      final comparison = compareVersions(tag, kAppVersion);
      if (comparison == null) return UpdateResult(UpdateStatus.invalidTag, tag);
      final rawAssets = data['assets'];
      final assets = <ReleaseAsset>[];
      if (rawAssets is List) {
        for (final raw in rawAssets) {
          final asset = ReleaseAsset.fromJson(raw, tag);
          if (asset != null) assets.add(asset);
        }
      }
      return UpdateResult(
        comparison > 0 ? UpdateStatus.available : UpdateStatus.current,
        tag,
        List.unmodifiable(assets),
      );
    } catch (_) {
      return const UpdateResult(UpdateStatus.unavailable);
    } finally {
      if (client == null) connection.close();
    }
  }
}

class AndroidUpdater {
  static const _channel = MethodChannel('aidwise/updates');
  static bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static Future<String> architecture() async =>
      await _channel.invokeMethod<String>('architecture') ?? 'unknown';

  static Future<void> download(
    UpdateResult release,
    ReleaseAsset asset, {
    required void Function(int received, int total) onProgress,
  }) async {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'progress' && call.arguments is Map) {
        final args = call.arguments as Map;
        final received = args['received'];
        final total = args['total'];
        if (received is int && total is int) onProgress(received, total);
      }
    });
    try {
      await _channel.invokeMethod<void>('download', {
        'url': asset.url.toString(),
        'name': asset.name,
        'size': asset.size,
        'version': release.displayVersion,
        'sha256': asset.sha256,
        'checksumsUrl': UpdateService.checksumAsset(release)?.url.toString(),
      });
    } finally {
      _channel.setMethodCallHandler(null);
    }
  }

  static Future<void> cancel() => _channel.invokeMethod<void>('cancel');
  static Future<void> discard() => _channel.invokeMethod<void>('discard');

  static Future<bool> canInstall() async =>
      await _channel.invokeMethod<bool>('canInstall') ?? false;

  static Future<void> openInstallSettings() =>
      _channel.invokeMethod<void>('openInstallSettings');

  static Future<void> install() => _channel.invokeMethod<void>('install');
}
