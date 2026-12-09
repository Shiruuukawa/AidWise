import 'dart:convert';

import 'package:http/http.dart' as http;

import 'app_version.dart';
import 'project_links.dart';

enum UpdateStatus { available, current, none, unavailable, invalidTag }

class UpdateResult {
  final UpdateStatus status;
  final String? version;
  const UpdateResult(this.status, [this.version]);
}

class UpdateService {
  static List<int>? parseVersion(String tag) {
    final match = RegExp(r'^[vV]?(\d+)\.(\d+)\.(\d+)(?:\+\d+)?$')
        .firstMatch(tag.trim());
    if (match == null) return null;
    return [for (var i = 1; i <= 3; i++) int.parse(match.group(i)!)];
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
      final tag = data['tag_name'] as String;
      final comparison = compareVersions(tag, kAppVersion);
      if (comparison == null) return UpdateResult(UpdateStatus.invalidTag, tag);
      return UpdateResult(
        comparison > 0 ? UpdateStatus.available : UpdateStatus.current,
        tag,
      );
    } catch (_) {
      return const UpdateResult(UpdateStatus.unavailable);
    } finally {
      if (client == null) connection.close();
    }
  }
}
