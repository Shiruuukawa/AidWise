import 'dart:convert';

import 'package:aid_wise/data/app_version.dart';
import 'package:aid_wise/data/update_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Map<String, dynamic> asset(String name, {String tag = 'v1.2.0'}) => {
  'name': name,
  'state': 'uploaded',
  'size': 123456,
  'browser_download_url':
      'https://github.com/Shiruuukawa/AidWise/releases/download/$tag/$name',
  'digest': 'sha256:${List.filled(64, 'a').join()}',
};

void main() {
  test('compare numeric version components', () {
    expect(UpdateService.compareVersions('v1.10.0', '1.9.9'), 1);
    expect(UpdateService.compareVersions('v$kAppVersion', kAppVersion), 0);
    expect(UpdateService.compareVersions('1.1.5', kAppVersion), -1);
    expect(UpdateService.compareVersions('v2.0.0-beta', kAppVersion), isNull);
  });

  test('latest stable release is checked using the new repository', () async {
    final client = MockClient((request) async {
      expect(
        request.url.toString(),
        'https://api.github.com/repos/Shiruuukawa/AidWise/releases/latest',
      );
      return http.Response('{"tag_name":"v1.2.0"}', 200);
    });
    expect(
      (await UpdateService.check(client: client)).status,
      UpdateStatus.available,
    );
    client.close();
  });

  test(
    'current version, older release, no release, invalid tags, failures',
    () async {
      for (final item in [
        (200, '{"tag_name":"v$kAppVersion"}', UpdateStatus.current),
        (200, '{"tag_name":"v1.1.5"}', UpdateStatus.current),
        (404, '{}', UpdateStatus.none),
        (200, '{"tag_name":"not-a-version"}', UpdateStatus.invalidTag),
        (403, '{}', UpdateStatus.unavailable),
        (500, '{}', UpdateStatus.unavailable),
        (
          200,
          '{"tag_name":"v9.0.0","prerelease":true}',
          UpdateStatus.unavailable,
        ),
        (200, '{"tag_name":"v9.0.0","draft":true}', UpdateStatus.unavailable),
        (200, 'not json', UpdateStatus.unavailable),
      ]) {
        final client = MockClient((_) async => http.Response(item.$2, item.$1));
        expect((await UpdateService.check(client: client)).status, item.$3);
        client.close();
      }
    },
  );

  test(
    'select only the installed architecture and correct release version',
    () async {
      final data = {
        'tag_name': 'v1.2.0',
        'assets': [
          for (final arch in ['arm32', 'arm64', 'x64', 'universal'])
            asset('AidWise-v1.2.0-$arch.apk'),
          asset('AidWise-v1.1.6-arm64.apk'),
          asset('SHA256SUMS'),
        ],
      };
      final client = MockClient(
        (_) async => http.Response(jsonEncode(data), 200),
      );
      final result = await UpdateService.check(client: client);
      for (final arch in ['arm32', 'arm64', 'x64', 'universal']) {
        final selected = UpdateService.selectAsset(result, arch);
        expect(selected?.name, 'AidWise-v1.2.0-$arch.apk');
        expect(selected?.sha256, List.filled(64, 'a').join());
      }
      expect(UpdateService.selectAsset(result, 'unknown'), isNull);
      expect(UpdateService.checksumAsset(result)?.name, 'SHA256SUMS');
      client.close();
    },
  );

  test('missing and duplicate matching assets never select another ABI', () {
    final arm = ReleaseAsset.fromJson(
      asset('AidWise-v1.2.0-arm64.apk'),
      'v1.2.0',
    )!;
    final uni = ReleaseAsset.fromJson(
      asset('AidWise-v1.2.0-universal.apk'),
      'v1.2.0',
    )!;
    expect(
      UpdateService.selectAsset(
        UpdateResult(UpdateStatus.available, 'v1.2.0', [arm]),
        'universal',
      ),
      isNull,
    );
    expect(
      UpdateService.selectAsset(
        UpdateResult(UpdateStatus.available, 'v1.2.0', [uni]),
        'arm64',
      ),
      isNull,
    );
    expect(
      UpdateService.selectAsset(
        UpdateResult(UpdateStatus.available, 'v1.2.0', [arm, arm]),
        'arm64',
      ),
      isNull,
    );
  });

  test('reject non-official URLs and invalid release assets', () {
    final valid = asset('AidWise-v1.2.0-arm64.apk');
    for (final change in [
      {'browser_download_url': 'https://example.org/AidWise.apk'},
      {
        'browser_download_url': 'http://github.com/Shiruuukawa/AidWise/releases/download/v1.2.0/AidWise-v1.2.0-arm64.apk',
      },
      {'state': 'new'},
      {'size': 0},
      {'name': 'different.apk'},
    ]) {
      expect(ReleaseAsset.fromJson({...valid, ...change}, 'v1.2.0'), isNull);
    }
    expect(ReleaseAsset.fromJson(valid, 'v1.3.0'), isNull);
    final noDigest = ReleaseAsset.fromJson({
      ...valid,
      'digest': null,
    }, 'v1.2.0');
    expect(noDigest, isNotNull);
    expect(noDigest?.sha256, isNull);
  });
}
