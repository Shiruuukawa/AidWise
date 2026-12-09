import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:aid_wise/data/update_service.dart';

void main() {
  test('compare numeric version components', () {
    expect(UpdateService.compareVersions('v1.10.0', '1.9.9'), 1);
    expect(UpdateService.compareVersions('v1.1.3', '1.1.3'), 0);
    expect(UpdateService.compareVersions('1.1.2', '1.1.3'), -1);
    expect(UpdateService.compareVersions('v2.0.0-beta', '1.1.3'), isNull);
  });
  test('latest stable release is checked using API response', () async {
    final client = MockClient(
      (_) async => http.Response('{"tag_name":"v1.2.0"}', 200),
    );
    expect(
      (await UpdateService.check(client: client)).status,
      UpdateStatus.available,
    );
    client.close();
  });
  test('current version, no release, invalid tags, rate limits', () async {
    for (final item in [
      (200, '{"tag_name":"v1.1.5"}', UpdateStatus.current),
      (404, '{}', UpdateStatus.none),
      (200, '{"tag_name":"not-a-version"}', UpdateStatus.invalidTag),
      (403, '{}', UpdateStatus.unavailable),
      (500, '{}', UpdateStatus.unavailable),
    ]) {
      final client = MockClient((_) async => http.Response(item.$2, item.$1));
      expect((await UpdateService.check(client: client)).status, item.$3);
      client.close();
    }
  });
}
