import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';
import '../data/app_version.dart';
import '../data/project_links.dart';
import '../data/update_service.dart';

enum _Phase {
  checking,
  current,
  available,
  manual,
  downloading,
  cancelling,
  permission,
  installing,
  error,
}

class UpdateDialog extends StatefulWidget {
  const UpdateDialog({super.key});

  @override
  State<UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends State<UpdateDialog>
    with WidgetsBindingObserver {
  _Phase _phase = _Phase.checking;
  UpdateResult? _release;
  ReleaseAsset? _asset;
  String _architecture = 'unknown';
  String _message = '';
  int _received = 0;
  int _total = 0;
  bool _permissionRequest = false;
  bool _installationCheck = false;
  bool _closing = false;

  String _tr(String en, String fil) => AppState.instance.tr(en, fil);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        _phase == _Phase.permission &&
        _permissionRequest) {
      _permissionRequest = false;
      _continueInstall(automatic: true);
    }
  }

  Future<void> _check() async {
    setState(() {
      _phase = _Phase.checking;
      _message = '';
      _asset = null;
      _release = null;
      _received = 0;
      _total = 0;
    });
    final result = await UpdateService.check();
    if (!mounted) return;
    _release = result;
    switch (result.status) {
      case UpdateStatus.current:
        setState(() => _phase = _Phase.current);
        return;
      case UpdateStatus.none:
        _showManual(
          _tr(
            'No public stable release was found. Check GitHub Releases.',
            'Walang nakitang public stable release. Tingnan ang GitHub Releases.',
          ),
        );
        return;
      case UpdateStatus.invalidTag:
        _showManual(
          _tr(
            'The release tag is not a supported version number.',
            'Hindi suportado ang format ng release tag.',
          ),
        );
        return;
      case UpdateStatus.unavailable:
        _showError(
          _tr(
            'Could not check for updates. Check your connection and try again.',
            'Hindi nasuri ang update. Tingnan ang internet connection at subukan ulit.',
          ),
        );
        return;
      case UpdateStatus.available:
        break;
    }

    if (!AndroidUpdater.supported) {
      _showManual(
        _tr(
          'Automatic APK installation is available on Android only.',
          'Sa Android lamang available ang automatic APK installation.',
        ),
      );
      return;
    }
    try {
      final architecture = await AndroidUpdater.architecture();
      if (!mounted) return;
      _architecture = architecture;
      final asset = UpdateService.selectAsset(result, architecture);
      if (asset == null) {
        _showManual(
          _tr(
            'No matching APK was found for your installed version. No architecture was changed.',
            'Walang APK na tumutugma sa naka-install mong bersyon. Hindi binago ang architecture.',
          ),
        );
        return;
      }
      if (asset.sha256 == null && UpdateService.checksumAsset(result) == null) {
        _showManual(
          _tr(
            'This release has no SHA-256 checksum. Automatic installation is unavailable.',
            'Walang SHA-256 checksum ang release. Hindi available ang automatic installation.',
          ),
        );
        return;
      }
      setState(() {
        _asset = asset;
        _total = asset.size;
        _phase = _Phase.available;
      });
    } catch (_) {
      if (!mounted) return;
      _showManual(
        _tr(
          'Could not detect the installed APK architecture.',
          'Hindi natukoy ang architecture ng naka-install na APK.',
        ),
      );
    }
  }

  void _showManual(String message) {
    if (!mounted) return;
    setState(() {
      _message = message;
      _phase = _Phase.manual;
    });
  }

  void _showError(String message) {
    if (!mounted) return;
    setState(() {
      _message = message;
      _phase = _Phase.error;
    });
  }

  String _failure(Object error) {
    final code = error is PlatformException ? error.code : '';
    return switch (code) {
      'storage' => _tr(
        'Not enough free storage for the update.',
        'Kulang ang libreng storage para sa update.',
      ),
      'checksum' => _tr(
        'The APK checksum could not be verified. Installation was blocked.',
        'Hindi napatunayan ang checksum ng APK. Hinarang ang installation.',
      ),
      'signature' => _tr(
        'The APK signing certificate does not match your installed app.',
        'Hindi tugma ang signing certificate ng APK sa naka-install na app.',
      ),
      'version_code' => _tr(
        'The APK build number is not newer than your installed app.',
        'Hindi mas bago ang build number ng APK kaysa sa naka-install na app.',
      ),
      'architecture' => _tr(
        'The APK architecture does not match your installed app.',
        'Hindi tugma ang architecture ng APK sa naka-install na app.',
      ),
      'invalid_apk' || 'invalid' => _tr(
        'The update package is invalid. Installation was blocked.',
        'Hindi valid ang update package. Hinarang ang installation.',
      ),
      'not_ready' => _tr(
        'The verified APK is no longer available. Download it again.',
        'Wala na ang na-verify na APK. I-download itong muli.',
      ),
      'permission' => _tr(
        'Android has not allowed AidWise to install updates.',
        'Hindi pa pinapayagan ng Android ang AidWise na mag-install ng update.',
      ),
      'installer_failed' => _tr(
        'Could not open the Android installer. Try again.',
        'Hindi nabuksan ang Android installer. Subukan ulit.',
      ),
      _ => _tr(
        'The update could not be downloaded or verified. Try again.',
        'Hindi na-download o na-verify ang update. Subukan ulit.',
      ),
    };
  }

  Future<void> _download() async {
    if (_phase != _Phase.available || _closing) return;
    final asset = _asset;
    final release = _release;
    if (asset == null || release == null) return;
    setState(() {
      _phase = _Phase.downloading;
      _received = 0;
      _total = asset.size;
    });
    try {
      await AndroidUpdater.download(
        release,
        asset,
        onProgress: (received, total) {
          if (!mounted || _phase != _Phase.downloading) return;
          setState(() {
            _received = received;
            _total = total;
          });
        },
      );
      if (!mounted) return;
      if (_phase == _Phase.cancelling) {
        await AndroidUpdater.discard();
        if (mounted) setState(() => _phase = _Phase.available);
        return;
      }
      await _continueInstall();
    } catch (error) {
      if (!mounted) return;
      if (_phase == _Phase.cancelling ||
          (error is PlatformException && error.code == 'cancelled')) {
        setState(() => _phase = _Phase.available);
      } else {
        _showError(_failure(error));
      }
    }
  }

  Future<void> _cancel() async {
    setState(() => _phase = _Phase.cancelling);
    try {
      await AndroidUpdater.cancel();
    } catch (error) {
      _showError(_failure(error));
    }
  }

  Future<void> _continueInstall({bool automatic = false}) async {
    if (_installationCheck || _closing || !mounted) return;
    _installationCheck = true;
    try {
      final allowed = await AndroidUpdater.canInstall();
      if (!mounted || _closing) return;
      if (!allowed) {
        setState(() => _phase = _Phase.permission);
        if (!automatic) _permissionRequest = false;
        return;
      }
      setState(() => _phase = _Phase.installing);
      await AndroidUpdater.install();
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      _showError(_failure(error));
    } finally {
      _installationCheck = false;
    }
  }

  Future<void> _permissionSettings() async {
    if (_closing || _installationCheck) return;
    _permissionRequest = true;
    try {
      await AndroidUpdater.openInstallSettings();
    } catch (error) {
      _permissionRequest = false;
      _showError(_failure(error));
    }
  }

  Future<void> _close() async {
    if (_closing || _installationCheck) return;
    _closing = true;
    _permissionRequest = false;
    if (_phase == _Phase.permission || _phase == _Phase.error) {
      if (AndroidUpdater.supported) {
        try {
          await AndroidUpdater.discard();
        } catch (_) {}
      }
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _manual() async {
    await openUri(Uri.parse(aidWiseReleases));
  }

  String _mb(int bytes) => (bytes / (1024 * 1024)).toStringAsFixed(1);

  String get _latest => _release?.displayVersion ?? '';

  String get _archLabel => switch (_architecture) {
    'arm32' => 'ARM32',
    'arm64' => 'ARM64',
    'x64' => 'x86_64',
    'universal' => 'Universal',
    _ => _tr('Unknown', 'Hindi matukoy'),
  };

  Widget _line(BuildContext context, String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(child: Text(label, style: AppText.body(context, 13))),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: AppText.body(
              context,
              13,
              w: FontWeight.w600,
              color: context.palette.text,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _centered(BuildContext context, String text) => Text(
    text,
    textAlign: TextAlign.center,
    style: AppText.body(context, 14, height: 1.45),
  );

  @override
  Widget build(BuildContext context) {
    final busy =
        _phase == _Phase.downloading ||
        _phase == _Phase.cancelling ||
        _phase == _Phase.installing;
    final verifying = _total > 0 && _received >= _total;
    final progress = _total > 0
        ? (_received / _total).clamp(0.0, 1.0).toDouble()
        : 0.0;
    final title = switch (_phase) {
      _Phase.checking => _tr('Checking for updates', 'Naghahanap ng update'),
      _Phase.current => _tr("You're up to date!", 'Updated na ang AidWise!'),
      _Phase.available => _tr('New release found', 'May bagong release'),
      _Phase.manual => _tr('Check for updates', 'Tingnan kung may update'),
      _Phase.downloading =>
        verifying
            ? _tr('Verifying update', 'Vine-verify ang update')
            : _tr('Downloading update', 'Dina-download ang update'),
      _Phase.cancelling => _tr(
        'Cancelling download',
        'Kinakansela ang download',
      ),
      _Phase.permission => _tr(
        'Allow installation',
        'Payagan ang installation',
      ),
      _Phase.installing => _tr('Ready to install', 'Handa nang i-install'),
      _Phase.error => _tr('Update unavailable', 'Hindi available ang update'),
    };
    final icon = switch (_phase) {
      _Phase.current => Icons.check_circle_outline_rounded,
      _Phase.available => Icons.download_rounded,
      _Phase.permission => Icons.security_rounded,
      _Phase.manual || _Phase.error => Icons.info_outline_rounded,
      _ => null,
    };
    final children = <Widget>[
      if (icon != null) ...[
        Icon(icon, size: context.u(42), color: context.palette.red),
        SizedBox(height: context.u(10)),
      ],
      if (_phase == _Phase.checking) ...[
        const CircularProgressIndicator(),
        const SizedBox(height: 18),
        _centered(
          context,
          _tr(
            'Checking the latest AidWise release...',
            'Sinusuri ang pinakabagong release ng AidWise...',
          ),
        ),
      ],
      if (_phase == _Phase.current) ...[
        _centered(
          context,
          _tr(
            'No newer stable version of AidWise is available.',
            'Wala pang mas bagong stable na bersyon ng AidWise.',
          ),
        ),
        const SizedBox(height: 10),
        Text('Version $kAppVersion', style: AppText.heading(context, 15)),
      ],
      if (_phase == _Phase.available) ...[
        Text(
          'AidWise v$_latest',
          style: AppText.heading(context, 19, color: context.palette.red),
        ),
        const SizedBox(height: 10),
        _centered(
          context,
          _tr(
            'Would you like to download and install AidWise v$_latest?',
            'Gusto mo bang i-download at i-install ang AidWise v$_latest?',
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: context.palette.surface,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              _line(
                context,
                _tr('Current version', 'Kasalukuyang bersyon'),
                kAppVersion,
              ),
              _line(context, _tr('Latest version', 'Bagong bersyon'), _latest),
              _line(context, 'Architecture', _archLabel),
              _line(
                context,
                _tr('Download size', 'Laki ng download'),
                '${_mb(_total)} MB',
              ),
            ],
          ),
        ),
      ],
      if (_phase == _Phase.downloading || _phase == _Phase.cancelling) ...[
        Text('AidWise v$_latest', style: AppText.heading(context, 16)),
        const SizedBox(height: 18),
        LinearProgressIndicator(
          value: verifying || _phase == _Phase.cancelling ? null : progress,
          borderRadius: BorderRadius.circular(6),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${_mb(_received)} / ${_mb(_total)} MB'),
            Text('${(progress * 100).round()}%'),
          ],
        ),
        const SizedBox(height: 12),
        _centered(
          context,
          _tr(
            'Please keep AidWise open while downloading and verifying.',
            'Panatilihing bukas ang AidWise habang nagda-download at nagve-verify.',
          ),
        ),
      ],
      if (_phase == _Phase.permission)
        _centered(
          context,
          _tr(
            'Allow AidWise to install apps from this source in Android Settings. Return here to continue installation.',
            'Payagan ang AidWise na mag-install ng apps mula sa source na ito sa Android Settings. Bumalik dito para magpatuloy.',
          ),
        ),
      if (_phase == _Phase.installing) ...[
        const CircularProgressIndicator(),
        const SizedBox(height: 12),
        _centered(
          context,
          _tr(
            'Opening the Android installer. Confirm the update there.',
            'Binubuksan ang Android installer. Kumpirmahin doon ang update.',
          ),
        ),
      ],
      if (_phase == _Phase.manual || _phase == _Phase.error)
        _centered(context, _message),
    ];
    return PopScope(
      canPop: false,
      child: AlertDialog(
        backgroundColor: context.palette.white,
        title: Text(
          title,
          textAlign: TextAlign.center,
          style: AppText.heading(context, 20),
        ),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: children),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          if (!busy && _phase != _Phase.checking)
            TextButton(
              onPressed: _close,
              child: Text(
                _phase == _Phase.available || _phase == _Phase.permission
                    ? _tr('Not now', 'Mamaya na')
                    : _tr('Close', 'Isara'),
              ),
            ),
          if (_phase == _Phase.available)
            FilledButton(
              onPressed: _download,
              child: Text(_tr('Download & Install', 'I-download at i-install')),
            ),
          if (_phase == _Phase.downloading)
            TextButton(
              onPressed: _cancel,
              child: Text(_tr('Cancel', 'Kanselahin')),
            ),
          if (_phase == _Phase.permission) ...[
            TextButton(
              onPressed: _permissionSettings,
              child: Text(_tr('Open Settings', 'Buksan ang Settings')),
            ),
            FilledButton(
              onPressed: () => _continueInstall(),
              child: Text(
                _tr('Continue installation', 'Magpatuloy sa installation'),
              ),
            ),
          ],
          if (_phase == _Phase.manual || _phase == _Phase.error) ...[
            TextButton(
              onPressed: _manual,
              child: Text(_tr('View releases', 'Tingnan ang releases')),
            ),
            FilledButton(
              onPressed: _check,
              child: Text(_tr('Retry', 'Subukan ulit')),
            ),
          ],
        ],
      ),
    );
  }
}
