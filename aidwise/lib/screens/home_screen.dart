import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/app_language.dart';
import '../core/theme.dart';
import '../core/app_icons.dart';
import '../core/widgets.dart';
import '../data/guide_repository.dart';
import 'campus_clinic_screen.dart';
import 'chat_screen.dart';
import 'first_aid_kit_screen.dart';
import 'guide_widgets.dart';
import 'saved_guides_screen.dart';
import 'search_screen.dart';
import 'shell.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Widget _exploreTile(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onTap,
  ) => Expanded(
    child: TapCard(
      radius: 12,
      padding: EdgeInsets.symmetric(
        horizontal: context.u(12),
        vertical: context.u(14),
      ),
      onTap: onTap,
      child: Row(
        children: [
          AidWiseIcon(icon, color: AppColors.red, size: context.u(22)),
          SizedBox(width: context.u(8)),
          Expanded(
            child: Text(
              appLabel(context, label),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.body(
                context,
                12.5,
                w: FontWeight.w700,
                color: context.palette.text,
              ),
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: context.palette.textSoft,
            size: context.u(18),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final shell = ShellScope.of(context);
    final gap = SizedBox(width: context.u(10));
    return Scaffold(
      body: PageScroll(
        header: [
          Row(
            children: [
              AidWiseLogo(size: 24),
              SizedBox(width: context.u(10)),
              Expanded(
                child: Text(
                  'AidWise',
                  style: AppText.heading(context, 22, w: FontWeight.w500),
                ),
              ),
              InkResponse(
                onTap: () => openCampusMap(context),
                radius: 24,
                child: Icon(
                  Icons.map_outlined,
                  color: AppColors.red,
                  size: context.u(26),
                ),
              ),
            ],
          ),
          SizedBox(height: context.u(16)),
        ],
        children: [
          Text(
            appLabel(context, 'How are you feeling today?'),
            style: AppText.heading(context, 21),
          ),
          SizedBox(height: context.u(2)),
          Text(
            appLabel(context, 'Your campus first aid companion.'),
            style: AppText.body(context, 12.5),
          ),
          SizedBox(height: context.u(12)),
          Material(
            color: context.palette.surface,
            borderRadius: BorderRadius.circular(context.u(14)),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const SearchScreen())),
              child: Container(
                height: context.u(44),
                padding: EdgeInsets.symmetric(horizontal: context.u(14)),
                child: Row(
                  children: [
                    Icon(
                      Icons.search_rounded,
                      color: context.palette.textSoft,
                      size: context.u(22),
                    ),
                    SizedBox(width: context.u(10)),
                    Text(
                      appLabel(context, 'Search injuries or symptoms'),
                      style: AppText.body(
                        context,
                        13.5,
                        color: context.palette.textMute,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(height: context.u(16)),
          Container(
            width: double.infinity,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(context.u(20)),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: context.palette.assistantGradient,
              ),
            ),
            child: Column(
              children: [
                LayoutBuilder(
                  builder: (context, constraints) => Stack(
                    children: [
                      Positioned(
                        top: 0,
                        right: 0,
                        bottom: 0,
                        width: constraints.maxWidth * .57,
                        child: RepaintBoundary(
                          child: ShaderMask(
                            blendMode: BlendMode.dstIn,
                            shaderCallback: (bounds) => LinearGradient(
                              colors: const [
                                Colors.transparent,
                                Colors.transparent,
                                Colors.white,
                                Colors.white,
                              ],
                              stops: const [0, 0, .22, 1],
                            ).createShader(bounds),
                            child: Image.asset(
                              'assets/images/first_aid_kit_artwork.png',
                              fit: BoxFit.cover,
                              alignment: Alignment.centerRight,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: constraints.maxWidth,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: constraints.maxWidth * .62,
                              minHeight: context.u(144),
                            ),
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(
                                context.u(14),
                                context.u(14),
                                context.u(4),
                                context.u(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Row(
                                    children: [
                                      AidWiseIcon(
                                        Icons.add_box_outlined,
                                        color: AppColors.red,
                                        size: context.u(24),
                                      ),
                                      SizedBox(width: context.u(8)),
                                      Flexible(
                                        child: Text(
                                          appLabel(
                                            context,
                                            'AIDWISE ASSISTANT',
                                          ),
                                          style: AppText.body(
                                            context,
                                            10.5,
                                            w: FontWeight.w700,
                                            color: AppColors.red,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: context.u(10)),
                                  Text(
                                    appLabel(context, 'Not sure what to do?'),
                                    style: AppText.heading(
                                      context,
                                      18,
                                      w: FontWeight.w700,
                                      height: 1.2,
                                      color: AppColors.text,
                                    ),
                                  ),
                                  SizedBox(height: context.u(8)),
                                  SizedBox(
                                    width: constraints.maxWidth * .44,
                                    child: Text(
                                      appLabel(
                                        context,
                                        'Describe your injury and find relevant first aid information.',
                                      ),
                                      style: AppText.body(
                                        context,
                                        12,
                                        height: 1.35,
                                        color: AppColors.textSoft,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    context.u(14),
                    0,
                    context.u(14),
                    context.u(14),
                  ),
                  child: SizedBox(
                    height: context.u(40),
                    child: Material(
                      color: AppColors.redDark,
                      borderRadius: BorderRadius.circular(context.u(12)),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => openChat(context),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: context.u(14),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Text(
                                  appLabel(context, 'Ask AidWise'),
                                  style: AppText.body(
                                    context,
                                    14,
                                    w: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.arrow_forward_rounded,
                                color: Colors.white,
                                size: context.u(20),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: context.u(22)),
          Text(
            appLabel(context, 'Explore by body part'),
            style: AppText.heading(context, 18),
          ),
          SizedBox(height: context.u(12)),
          Row(
            children: [
              _exploreTile(
                context,
                Icons.menu_book_outlined,
                appLabel(context, 'First aid guide'),
                () => shell.openTab(AppShellState.guide),
              ),
              gap,
              _exploreTile(
                context,
                Icons.local_hospital_outlined,
                appLabel(context, 'Campus clinic'),
                () {
                  shell.openTab(AppShellState.emergency);
                },
              ),
            ],
          ),
          SizedBox(height: context.u(10)),
          Row(
            children: [
              _exploreTile(
                context,
                Icons.medical_services_outlined,
                appLabel(context, 'First aid kit'),
                () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const FirstAidKitScreen(),
                    ),
                  );
                },
              ),
              gap,
              _exploreTile(
                context,
                Icons.bookmark_border_rounded,
                appLabel(context, 'Saved guides'),
                () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SavedGuidesScreen()),
                ),
              ),
            ],
          ),
          SizedBox(height: context.u(22)),
          Text(
            appLabel(context, 'Common injuries'),
            style: AppText.heading(context, 18),
          ),
          SizedBox(height: context.u(12)),
          const _CommonInjuriesCarousel(),
          SizedBox(height: context.u(22)),
          InfoBox(
            title: appLabel(context, 'Safety first'),
            text: appLabel(
              context,
              "Serious injury? Contact emergency services. Don't wait for an AI response.",
            ),
          ),
        ],
      ),
    );
  }
}

class _CommonInjuriesCarousel extends StatefulWidget {
  const _CommonInjuriesCarousel();

  @override
  State<_CommonInjuriesCarousel> createState() =>
      _CommonInjuriesCarouselState();
}

class _CommonInjuriesCarouselState extends State<_CommonInjuriesCarousel>
    with WidgetsBindingObserver {
  final _controller = PageController();
  Timer? _timer;
  bool _visible = false;
  bool _foreground = true;
  bool _reduceMotion = false;
  bool _scrolling = false;
  bool _touching = false;
  int _page = 0;
  static const _pageStarts = [0, 3, 6];

  @override
  void initState() {
    super.initState();
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    _foreground = lifecycle == null || lifecycle == AppLifecycleState.resumed;
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tickerEnabled = TickerMode.valuesOf(context).enabled;
    final routeCurrent = ModalRoute.of(context)?.isCurrent ?? true;
    _visible = tickerEnabled && routeCurrent;
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    _schedule();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    if (!_foreground) _touching = false;
    _schedule();
  }

  void _schedule() {
    _timer?.cancel();
    _timer = null;
    if (!_visible || !_foreground || _reduceMotion || _scrolling || _touching) {
      return;
    }
    _timer = Timer(const Duration(seconds: 5), _advance);
  }

  Future<void> _advance() async {
    if (!mounted ||
        !_visible ||
        !_foreground ||
        _reduceMotion ||
        _scrolling ||
        _touching) {
      return;
    }
    if (!_controller.hasClients || !_controller.position.hasContentDimensions) {
      _schedule();
      return;
    }
    final next = (_page + 1) % _pageStarts.length;
    try {
      await _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 360),
        curve: Curves.easeInOutCubic,
      );
    } finally {
      if (mounted) _schedule();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Widget _common(
    BuildContext context,
    String id,
    IconData icon,
    String label,
    double labelHeight, {
    String? asset,
  }) => TapCard(
    radius: 12,
    padding: EdgeInsets.symmetric(
      vertical: context.u(12),
      horizontal: context.u(6),
    ),
    onTap: () {
      final inj = GuideRepository.instance.injury(id);
      if (inj != null) openInjury(context, inj);
    },
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AidWiseIcon(
          icon,
          color: AppColors.red,
          size: context.u(30),
          asset: asset,
        ),
        SizedBox(height: context.u(8)),
        SizedBox(
          height: labelHeight,
          child: Align(
            alignment: Alignment.topCenter,
            child: Text(
              appLabel(context, label),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppText.body(
                context,
                12.5,
                w: FontWeight.w700,
                color: context.palette.text,
                height: 1.2,
              ),
            ),
          ),
        ),
        SizedBox(height: context.u(3)),
        Container(
          width: context.u(22),
          height: context.u(2),
          decoration: BoxDecoration(
            color: context.palette.red.withValues(alpha: .65),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ],
    ),
  );

  static const _commonInjuries = [
    (
      'hands-and-fingers--hand-cuts',
      Icons.healing,
      'Minor cuts',
      'minor_cuts.svg',
    ),
    (
      'wrists--wrist-sprain',
      Icons.accessibility_new_rounded,
      'Sprains',
      'sprains.svg',
    ),
    (
      'nose--nosebleed',
      Icons.water_drop_outlined,
      'Nosebleeds',
      'nosebleeds.svg',
    ),
    ('legs--knee-scrape', Icons.healing, 'Scrapes', 'scrapes.svg'),
    ('legs--shin-bruise', Icons.healing, 'Bruises', 'bruises.svg'),
    (
      'hands-and-fingers--thermal-burns',
      Icons.local_fire_department_outlined,
      'Minor burns',
      'minor_burns.svg',
    ),
    (
      'feet-and-toes--shoe-friction-blister',
      Icons.healing,
      'Blisters',
      'blisters.svg',
    ),
    (
      'ankles--ankle-swelling',
      Icons.water_drop_outlined,
      'Swelling',
      'swelling.svg',
    ),
    (
      'eyes--eye-irritation',
      Icons.remove_red_eye_outlined,
      'Eye irritation',
      'eye_irritation.svg',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final spacing = context.u(10);
    final labelHeight =
        MediaQuery.textScalerOf(context).scale(context.u(12.5)) * 2.6;
    final height = context.u(73) + labelHeight;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: height,
          child: Listener(
            onPointerDown: (_) {
              _touching = true;
              _schedule();
            },
            onPointerUp: (_) {
              _touching = false;
              _schedule();
            },
            onPointerCancel: (_) {
              _touching = false;
              _schedule();
            },
            child: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification.depth != 0) return false;
                if (notification is ScrollStartNotification) {
                  _scrolling = true;
                  _schedule();
                } else if (notification is ScrollEndNotification) {
                  _scrolling = false;
                  _schedule();
                }
                return false;
              },
              child: PageView(
                controller: _controller,
                onPageChanged: (page) {
                  if (mounted) setState(() => _page = page);
                },
                children: [
                  for (final start in _pageStarts)
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: spacing / 2),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var i = 0; i < 3; i++) ...[
                            if (i > 0) SizedBox(width: spacing),
                            Expanded(
                              child: _common(
                                context,
                                _commonInjuries[start + i].$1,
                                _commonInjuries[start + i].$2,
                                _commonInjuries[start + i].$3,
                                labelHeight,
                                asset: _commonInjuries[start + i].$4,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(height: context.u(10)),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < _pageStarts.length; i++)
              Semantics(
                button: true,
                selected: i == _page,
                label: 'Injury page ${i + 1}',
                child: InkResponse(
                  onTap: () {
                    if (_controller.hasClients) {
                      if (_reduceMotion) {
                        _controller.jumpToPage(i);
                      } else {
                        unawaited(
                          _controller.animateToPage(
                            i,
                            duration: const Duration(milliseconds: 260),
                            curve: Curves.easeOut,
                          ),
                        );
                      }
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(5),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i == _page
                            ? context.palette.red
                            : context.palette.textMute,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
