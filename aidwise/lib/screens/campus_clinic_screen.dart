import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../data/app_language.dart';

import 'package:url_launcher/url_launcher.dart';

import '../core/theme.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';

class CampusClinicScreen extends StatefulWidget {
  final bool showBack;
  const CampusClinicScreen({super.key, this.showBack = true});
  @override
  State<CampusClinicScreen> createState() => _CampusClinicScreenState();
}

class _CampusClinicScreenState extends State<CampusClinicScreen> {
  bool _confirmingSchoolCall = false;
  bool _facilitiesExpanded = false;

  Future<bool> _launchMapUri(Uri uri, LaunchMode mode) async {
    try {
      return await launchUrl(uri, mode: mode);
    } catch (_) {
      return false;
    }
  }

  Future<void> _openFacilityMap(String name, String address) async {
    final state = AppState.instance;
    if (!await confirmAction(
          context,
          state.tr('Open in Maps?', 'Buksan ang mapa?'),
          state.tr(
            'Open $name in your map application?',
            'Buksan ang mapa para sa $name?',
          ),
          state.tr('Open Map', 'Buksan ang mapa'),
        ) ||
        !mounted) {
      return;
    }
    final query = '$name, ${address.replaceAll('\n', ' ')}, Philippines';
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      final uri = Uri.parse('geo:0,0?q=${Uri.encodeComponent(query)}');
      if (await _launchMapUri(uri, LaunchMode.externalApplication)) return;
    } else if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
      final uri = Uri.https('maps.apple.com', '/', {'q': query});
      if (await _launchMapUri(uri, LaunchMode.externalNonBrowserApplication)) {
        return;
      }
    }
    final fallback = Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': query,
    });
    if (await _launchMapUri(fallback, LaunchMode.externalApplication)) return;
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to open the map. Please try again.')),
      );
    }
  }

  Future<void> _openMap() async {
    final state = AppState.instance;
    if (await confirmAction(
          context,
          state.tr('Open CCT Campus Map?', 'Buksan ang CCT Campus Map?'),
          state.tr(
            'View the location of the school clinic on the campus map.',
            'Tingnan ang lokasyon ng school clinic sa mapa.',
          ),
          state.tr('Open Map', 'Buksan ang mapa'),
        ) &&
        mounted) {
      openCampusMap(context);
    }
  }

  void _call(String number) {
    final digits = number.replaceAll(RegExp(r'[^0-9+]'), '');
    openUri(Uri(scheme: 'tel', path: digits));
  }

  Future<void> _confirmCall(String name, String phone) async {
    if (_confirmingSchoolCall) return;
    _confirmingSchoolCall = true;
    final state = AppState.instance;
    try {
      final confirmed = await confirmAction(
        context,
        state.tr('Call $name?', 'Tawagan ang $name?'),
        state.tr(
          'Do you want to call $name at $phone?',
          'Gusto mo bang tawagan ang $name sa $phone?',
        ),
        state.tr('Call', 'Tumawag'),
      );
      if (mounted && confirmed) _call(phone);
    } finally {
      _confirmingSchoolCall = false;
    }
  }

  Widget _row(
    BuildContext context,
    IconData icon,
    String text, {
    String? label,
  }) => Padding(
    padding: EdgeInsets.only(bottom: context.u(10)),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: context.palette.textSoft, size: context.u(22)),
        SizedBox(width: context.u(12)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (label != null)
                Text(
                  appLabel(context, label),
                  style: AppText.body(context, 12),
                ),
              Text(
                text,
                style: AppText.body(
                  context,
                  14.5,
                  color: context.palette.text,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _facility(
    BuildContext context,
    String name,
    String address,
    String hours,
    String phone,
    String cta,
  ) => Padding(
    padding: EdgeInsets.only(bottom: context.u(12)),
    child: Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.u(16)),
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: BorderRadius.circular(context.u(20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  style: AppText.heading(context, 16.5, w: FontWeight.w600),
                ),
              ),
              SizedBox(width: context.u(8)),
              TextButton(
                onPressed: () => _openFacilityMap(name, address),
                style: TextButton.styleFrom(
                  foregroundColor: context.palette.red,
                  padding: EdgeInsets.symmetric(horizontal: context.u(4)),
                ),
                child: Text(
                  appLabel(context, 'View in Map >'),
                  style: AppText.body(
                    context,
                    12.5,
                    w: FontWeight.w700,
                    color: context.palette.red,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: context.u(12)),
          _row(context, Icons.location_on_outlined, address),
          _row(context, Icons.schedule_rounded, hours),
          _row(context, Icons.phone_outlined, phone),
          SizedBox(height: context.u(4)),
          PrimaryButton(
            label: appLabel(context, cta),
            icon: Icons.phone_outlined,
            onTap: () => _confirmCall(name, phone),
          ),
        ],
      ),
    ),
  );

  Widget _numbered(BuildContext context, int n, String text) => Padding(
    padding: EdgeInsets.only(bottom: context.u(12)),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: context.u(28),
          child: Text(
            '$n',
            style: AppText.body(
              context,
              14.5,
              w: FontWeight.w700,
              color: context.palette.red,
            ),
          ),
        ),
        Expanded(
          child: Text(text, style: AppText.body(context, 14.5, height: 1.4)),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    return Scaffold(
      body: PageScroll(
        header: [
          Row(
            children: [
              if (widget.showBack) ...[
                InkResponse(
                  onTap: () => Navigator.of(context).maybePop(),
                  radius: 24,
                  child: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: context.u(20),
                    color: context.palette.text,
                  ),
                ),
                SizedBox(width: context.u(14)),
              ],
              Text(
                AppState.instance.tr('Emergency', 'Emergency'),
                style: AppText.heading(context, 30),
              ),
            ],
          ),
          SizedBox(height: context.u(8)),
          Text(
            AppState.instance.tr(
              'Get help immediately',
              'Humingi agad ng tulong.',
            ),
            style: AppText.body(context, 13),
          ),
          SizedBox(height: context.u(16)),
        ],
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(context.u(16)),
            decoration: BoxDecoration(
              color: context.palette.white,
              borderRadius: BorderRadius.circular(context.u(20)),
              border: Border.all(color: context.palette.alertBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        appLabel(context, 'School Clinic'),
                        style: AppText.heading(context, 17, w: FontWeight.w600),
                      ),
                    ),
                    SizedBox(width: context.u(8)),
                    TextButton(
                      onPressed: _openMap,
                      style: TextButton.styleFrom(
                        foregroundColor: context.palette.red,
                        padding: EdgeInsets.symmetric(horizontal: context.u(4)),
                      ),
                      child: Text(
                        state.tr('View CCT Map >', 'Tingnan ang CCT Map >'),
                        style: AppText.body(
                          context,
                          12.5,
                          w: FontWeight.w700,
                          color: context.palette.red,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: context.u(14)),
                _row(
                  context,
                  Icons.location_on_outlined,
                  'New Building, Room 105\n(Ground / 1st Floor)',
                ),
                _row(context, Icons.schedule_rounded, '8:00 AM – 5:00 PM'),
                _row(
                  context,
                  Icons.accessibility_new_rounded,
                  'Jecile Eslamado\nCarlo Jason C. Baas',
                  label: appLabel(context, 'Clinic personnel'),
                ),
                _row(context, Icons.phone_outlined, '09911336438'),
                SizedBox(height: context.u(4)),
                PrimaryButton(
                  label: appLabel(context, 'Call School Clinic'),
                  icon: Icons.phone_outlined,
                  onTap: () => _confirmCall('School Clinic', '09911336438'),
                ),
              ],
            ),
          ),
          SizedBox(height: context.u(22)),
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () =>
                setState(() => _facilitiesExpanded = !_facilitiesExpanded),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    appLabel(context, 'Nearby Medical Facilities'),
                    style: AppText.heading(context, 18),
                  ),
                ),
                AnimatedRotation(
                  turns: _facilitiesExpanded ? .5 : 0,
                  duration: const Duration(milliseconds: 180),
                  child: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: context.palette.textSoft,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: context.u(4)),
          Text(
            appLabel(context, 'Off-campus care when you need more help.'),
            style: AppText.body(context, 12.5),
          ),
          SizedBox(height: context.u(12)),
          if (_facilitiesExpanded) ...[
            _facility(
              context,
              'Tagaytay City Health Office',
              'Akle Street, Tagaytay City',
              '8:00 AM – 5:00 PM',
              '(046) 487-2344',
              'Call Health Office',
            ),
            _facility(
              context,
              'Ospital ng Tagaytay',
              '1315 Emilio Aguinaldo Highway,\n4120 Tagaytay City',
              'Open 24 Hours',
              '(046) 888-9510',
              'Call Hospital',
            ),
          ],
          SizedBox(height: context.u(22)),
          Text(
            appLabel(context, 'While you get help'),
            style: AppText.heading(context, 18, w: FontWeight.w500),
          ),
          SizedBox(height: context.u(12)),
          _numbered(
            context,
            1,
            state.tr(
              'Make sure you are safe before helping.',
              'Siguraduhin munang ligtas ka bago tumulong.',
            ),
          ),
          _numbered(
            context,
            2,
            state.tr(
              'Tell the dispatcher your location and what happened.',
              'Sabihin sa sumagot sa emergency call kung nasaan ka at ano ang nangyari.',
            ),
          ),
          _numbered(
            context,
            3,
            state.tr(
              "Follow the dispatcher's instructions.",
              'Sundin ang mga tagubilin ng sumagot sa tawag.',
            ),
          ),
          SizedBox(height: context.u(6)),
          InfoBox(
            title: state.tr(
              'Notify campus staff!',
              'Sabihan ang campus staff!',
            ),
            text: state.tr(
              'Ask a nearby student, teacher, or campus staff member to alert the school clinic while emergency services are contacted, if needed.',
              'Magpatulong sa malapit na estudyante, guro o campus staff para sabihan ang school clinic habang tumatawag sa emergency services kung kailangan.',
            ),
          ),
        ],
      ),
    );
  }
}

void openCampusMap(BuildContext context) {
  Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<void>(builder: (_) => CampusMapViewer(tag: Object())),
  );
}

class CampusMapViewer extends StatelessWidget {
  final Object tag;
  const CampusMapViewer({super.key, required this.tag});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: Padding(
                padding: EdgeInsets.only(
                  top: context.u(86),
                  bottom: context.u(36),
                ),
                child: InteractiveViewer(
                  minScale: 1,
                  maxScale: 5,
                  child: Center(
                    child: HeroMode(
                      enabled: !MediaQuery.disableAnimationsOf(context),
                      child: Hero(
                        tag: tag,
                        child: Image.asset(
                          'assets/images/campus_map.png',
                          fit: BoxFit.contain,
                          width: double.infinity,
                          height: double.infinity,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: context.u(14),
              left: context.u(18),
              right: context.u(70),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppState.instance.tr(
                      'CCT Campus Map',
                      'Mapa ng CCT Campus',
                    ),
                    style: AppText.heading(context, 20),
                  ),
                  SizedBox(height: context.u(4)),
                  Text(
                    AppState.instance.tr(
                      'The clinic is located in the New Building.',
                      'Nasa New Building ang clinic.',
                    ),
                    style: AppText.body(
                      context,
                      12,
                      color: context.palette.textMute,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: context.u(12),
              right: context.u(12),
              child: Material(
                color: context.palette.redSoft,
                shape: CircleBorder(
                  side: BorderSide(color: context.palette.alertBorder),
                ),
                child: IconButton(
                  tooltip: appLabel(context, 'Close map'),
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.close_rounded, color: context.palette.red),
                ),
              ),
            ),
            Positioned(
              left: context.u(12),
              right: context.u(12),
              bottom: context.u(10),
              child: Text(
                appLabel(context, 'Pinch to zoom • Drag to move'),
                textAlign: TextAlign.center,
                style: AppText.body(context, 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
