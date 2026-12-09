import 'package:material_ui/material_ui.dart';

import '../data/app_language.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import '../data/guide_repository.dart';
import '../data/models.dart';
import 'guide_widgets.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _ctrl = TextEditingController();
  final _focus = FocusNode();
  String _q = '';
  List<Injury> _results = const [];
  Animation<double>? _entryAnimation;
  bool _focusScheduled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_focusScheduled) return;
    _focusScheduled = true;
    final animation = ModalRoute.of(context)?.animation;
    if (animation == null ||
        animation.isCompleted ||
        MediaQuery.disableAnimationsOf(context)) {
      _requestFocus();
    } else {
      _entryAnimation = animation;
      animation.addStatusListener(_onEntryStatus);
    }
  }

  void _onEntryStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    _entryAnimation?.removeStatusListener(_onEntryStatus);
    _entryAnimation = null;
    _requestFocus();
  }

  void _requestFocus() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted &&
          ModalRoute.of(context)?.isCurrent == true &&
          !_focus.hasFocus) {
        _focus.requestFocus();
      }
    });
  }

  void _search(String value) {
    final results = GuideRepository.instance.search(value);
    setState(() {
      _q = value;
      _results = results;
    });
  }

  @override
  void dispose() {
    _entryAnimation?.removeStatusListener(_onEntryStatus);
    _focus.dispose();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ContentColumn(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              context.u(24),
              context.u(12),
              context.u(24),
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BackHeader(title: appLabel(context, 'Search')),
                SizedBox(height: context.u(14)),
                Container(
                  height: context.u(46),
                  padding: EdgeInsets.symmetric(horizontal: context.u(14)),
                  decoration: BoxDecoration(
                    color: context.palette.surface,
                    borderRadius: BorderRadius.circular(context.u(14)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.search_rounded,
                        color: context.palette.textSoft,
                        size: context.u(22),
                      ),
                      SizedBox(width: context.u(10)),
                      Expanded(
                        child: TextField(
                          controller: _ctrl,
                          focusNode: _focus,
                          onChanged: _search,
                          style: AppText.body(
                            context,
                            14,
                            color: context.palette.text,
                          ),
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                            hintText: appLabel(
                              context,
                              'Search injuries or symptoms',
                            ),
                            hintStyle: AppText.body(
                              context,
                              14,
                              color: context.palette.textMute,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: context.u(16)),
                Expanded(
                  child: _q.trim().isEmpty
                      ? Text(
                          appLabel(
                            context,
                            "Try “nosebleed”, “sprain”, “burn” or a body part.",
                          ),
                          style: AppText.body(context, 13.5),
                        )
                      : _results.isEmpty
                      ? Text(
                          'No guides found for “${_q.trim()}”.',
                          style: AppText.body(context, 13.5),
                        )
                      : ListView.builder(
                          itemCount: _results.length,
                          itemBuilder: (_, i) => InjuryRow(
                            injury: _results[i],
                            showBodyPart: true,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
