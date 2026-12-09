import 'package:material_ui/material_ui.dart';

import '../data/app_language.dart';

import 'package:flutter_svg/flutter_svg.dart';

import '../core/theme.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';
import '../data/project_links.dart';
import '../data/update_service.dart';
import 'about_screen.dart';
import 'chat_screen.dart';

import '../data/app_version.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Widget _group(BuildContext context, String label) => Padding(
    padding: EdgeInsets.only(top: context.u(22), bottom: context.u(10)),
    child: Text(
      appLabel(context, label),
      style: AppText.body(
        context,
        11.5,
        w: FontWeight.w600,
        color: context.palette.textSoft,
      ).copyWith(letterSpacing: 0.4),
    ),
  );

  Widget _row(
    BuildContext context,
    IconData icon,
    String title,
    String sub,
    VoidCallback onTap,
  ) => Padding(
    padding: EdgeInsets.only(bottom: context.u(10)),
    child: TapCard(
      radius: 18,
      padding: EdgeInsets.symmetric(
        horizontal: context.u(16),
        vertical: context.u(16),
      ),
      onTap: onTap,
      child: Row(
        children: [
          if (title == 'Source Code')
            SvgPicture.asset(
              'assets/icons/github.svg',
              width: context.u(24),
              height: context.u(24),
              colorFilter: ColorFilter.mode(
                context.palette.textSoft,
                BlendMode.srcIn,
              ),
            )
          else
            Icon(icon, color: context.palette.textSoft, size: context.u(24)),
          SizedBox(width: context.u(16)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  appLabel(context, title),
                  style: AppText.body(
                    context,
                    15.5,
                    w: FontWeight.w700,
                    color: context.palette.text,
                  ),
                ),
                SizedBox(height: context.u(2)),
                Text(
                  appLabel(context, sub),
                  style: AppText.body(context, 12.5),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: context.palette.textSoft,
            size: context.u(24),
          ),
        ],
      ),
    ),
  );

  void _language(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                appLabel(sheet, 'Language'),
                style: AppText.heading(sheet, 18),
              ),
              for (final option in [
                ('en', 'English (Default)'),
                ('fil', 'Filipino (Tagalog)'),
              ])
                ListTile(
                  title: Text(option.$2),
                  trailing: AppState.instance.language == option.$1
                      ? const Icon(Icons.check)
                      : null,
                  onTap: () {
                    AppState.instance.setLanguage(option.$1);
                    Navigator.pop(sheet);
                  },
                ),
              Text(
                appLabel(
                  sheet,
                  'Filipino translates app guidance. The chatbot has its own ENG/FIL setting. Some medical guides remain in English.',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _external(BuildContext context, String name, String url) async {
    final state = AppState.instance;
    if (await confirmAction(
          context,
          state.tr('Open $name?', 'Buksan ang $name?'),
          state.tr(
            'You are about to leave AidWise.',
            'Lalabas ka muna sa AidWise.',
          ),
          state.tr('Open', 'Buksan'),
        ) &&
        context.mounted) {
      await openUri(Uri.parse(url));
    }
  }

  Future<void> _checkUpdates(BuildContext context) async {
    final state = AppState.instance;
    final check = UpdateService.check();
    final openReleases = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => FutureBuilder<UpdateResult>(
        future: check,
        builder: (context, snapshot) {
          final result = snapshot.data;
          if (result == null) {
            return AlertDialog(
              title: Text(
                state.tr('Checking for updates', 'Naghahanap ng update'),
              ),
              content: const Row(
                children: [
                  CircularProgressIndicator(),
                  SizedBox(width: 16),
                  Expanded(child: Text('GitHub…')),
                ],
              ),
            );
          }
          final message = switch (result.status) {
            UpdateStatus.available => state.tr(
              'A newer release (${result.version}) is available. You have v$kAppVersion.',
              'May bagong release (${result.version}). Ang gamit mo ay v$kAppVersion.',
            ),
            UpdateStatus.current => state.tr(
              'No newer stable release found. You have v$kAppVersion. Latest GitHub release: ${result.version}.',
              'Walang mas bagong stable release. Gamit mo ang v$kAppVersion. Pinakabagong release: ${result.version}.',
            ),
            UpdateStatus.none => state.tr(
              'No public stable release found. The repository may be unavailable. Check GitHub Releases.',
              'Walang nakitang public stable release. Posibleng hindi available ang repository. Tingnan ang GitHub Releases.',
            ),
            UpdateStatus.invalidTag => state.tr(
              'The release tag is not a supported version number. Check GitHub Releases manually.',
              'Hindi suportado ang format ng release tag. Tingnan ang GitHub Releases.',
            ),
            UpdateStatus.unavailable => state.tr(
              'Could not check for updates. Check your connection or try again later.',
              'Hindi nasuri ang update. Tingnan ang internet connection o subukan ulit.',
            ),
          };
          return AlertDialog(
            title: Text(
              state.tr('Check for updates', 'Tingnan kung may update'),
            ),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(state.tr('View releases', 'Tingnan ang releases')),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(state.tr('Close', 'Isara')),
              ),
            ],
          );
        },
      ),
    );
    if (openReleases == true && context.mounted) {
      await _external(context, 'GitHub Releases', aidWiseReleases);
    }
  }

  String _themeLabel(ThemeMode mode) => switch (mode) {
    ThemeMode.system => 'Automatic (device)',
    ThemeMode.light => 'Light theme',
    ThemeMode.dark => 'Dark theme',
  };

  void _appearance(BuildContext context) {
    final state = AppState.instance;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.palette.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: EdgeInsets.all(sheetContext.u(24)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                appLabel(sheetContext, 'Appearance'),
                style: AppText.heading(sheetContext, 18),
              ),
              SizedBox(height: sheetContext.u(12)),
              for (final mode in [
                ThemeMode.system,
                ThemeMode.light,
                ThemeMode.dark,
              ])
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    _themeLabel(mode),
                    style: AppText.body(
                      sheetContext,
                      15,
                      w: FontWeight.w600,
                      color: sheetContext.palette.text,
                    ),
                  ),
                  trailing: state.themeMode == mode
                      ? Icon(Icons.check_rounded, color: AppColors.red)
                      : null,
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    state.setThemeMode(mode);
                  },
                ),
              SizedBox(height: sheetContext.u(4)),
              Text(
                appLabel(
                  sheetContext,
                  'Automatic follows your device appearance.',
                ),
                style: AppText.body(sheetContext, 12.5),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _clearData(BuildContext context) async {
    final state = AppState.instance;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: context.palette.white,
        title: Text(
          state.tr('Clear all data?', 'Burahin ang naka-save na data?'),
          style: AppText.heading(context, 18),
        ),
        content: Text(
          state.tr(
            'This deletes saved guides, first aid kit selections and AI chats on this device.',
            'Mabubura ang mga naka-save na guide, napiling gamit sa first aid kit at AI chat sa phone na ito.',
          ),
          style: AppText.body(context, 14, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(state.tr('Cancel', 'Kanselahin')),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              state.tr('Delete', 'Burahin'),
              style: TextStyle(
                color: context.palette.red,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await AppState.instance.clearSaved();
    await AppState.instance.clearKit();
    await ChatStore.instance.clear();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Saved guides, kit selections and chats cleared.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageScroll(
        padding: EdgeInsets.fromLTRB(
          context.u(24),
          context.u(28),
          context.u(24),
          context.u(28),
        ),
        children: [
          Text(
            appLabel(context, 'Settings'),
            style: AppText.heading(context, 30),
          ),
          SizedBox(height: context.u(16)),
          Text(
            appLabel(context, 'Make AidWise work for you.'),
            style: AppText.body(context, 14.5),
          ),
          _group(context, 'PREFERENCES'),
          ListenableBuilder(
            listenable: AppState.instance,
            builder: (context, _) => _row(
              context,
              Icons.language_rounded,
              'Language',
              AppState.instance.filipino
                  ? 'Filipino (Tagalog)'
                  : 'English (Default)',
              () => _language(context),
            ),
          ),
          ListenableBuilder(
            listenable: AppState.instance,
            builder: (context, _) => _row(
              context,
              Icons.info_outline_rounded,
              'Appearance',
              _themeLabel(AppState.instance.themeMode),
              () => _appearance(context),
            ),
          ),
          _row(
            context,
            Icons.delete_outline_rounded,
            'Clear Data',
            'Delete saved guides, kit selections & AI chats',
            () => _clearData(context),
          ),
          _group(context, 'INFORMATION & PRIVACY'),
          _row(
            context,
            Icons.verified_user_outlined,
            'Privacy information',
            'Understand how your information is used',
            () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const PrivacyScreen())),
          ),
          _row(
            context,
            Icons.info_outline_rounded,
            'About AidWise',
            'Purpose, sources and limitations',
            () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const AboutScreen())),
          ),
          _group(context, 'DEVELOPMENT'),
          _row(
            context,
            Icons.system_update_alt_rounded,
            'Check for updates',
            'Check the latest GitHub release',
            () => _checkUpdates(context),
          ),
          _row(
            context,
            Icons.language_rounded,
            'Official Website',
            'Visit the AidWise website',
            () => _external(context, 'Official Website', aidWiseWebsite),
          ),
          _row(
            context,
            Icons.code_rounded,
            'Source Code',
            'View the project on GitHub',
            () => _external(context, 'Source Code on GitHub', aidWiseGitHub),
          ),
          SizedBox(height: context.u(16)),
          Center(
            child: Text(
              '© 2026 AidWise. All rights reserved.\nv$kAppVersion',
              textAlign: TextAlign.center,
              style: AppText.body(context, 12.5, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}
