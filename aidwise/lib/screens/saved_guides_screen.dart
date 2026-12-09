import 'package:material_ui/material_ui.dart';

import '../data/app_language.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';
import '../data/guide_repository.dart';
import '../data/models.dart';
import 'guide_widgets.dart';

class SavedGuidesScreen extends StatefulWidget {
  const SavedGuidesScreen({super.key});
  @override
  State<SavedGuidesScreen> createState() => _SavedGuidesScreenState();
}

class _SavedGuidesScreenState extends State<SavedGuidesScreen> {
  static const _sorts = ['Recently saved', 'A to Z', 'Body part'];
  String _sort = _sorts.first;
  String _q = '';

  List<Injury> _visible() {
    final list = <Injury>[];
    for (final id in AppState.instance.savedNewestFirst) {
      final i = GuideRepository.instance.injury(id);
      if (i != null) list.add(i);
    }
    final q = _q.trim().toLowerCase();
    final filtered = q.isEmpty
        ? list
        : list
              .where(
                (i) =>
                    i.name.toLowerCase().contains(q) ||
                    i.summary.toLowerCase().contains(q),
              )
              .toList();
    if (_sort == 'A to Z') filtered.sort((a, b) => a.name.compareTo(b.name));
    if (_sort == 'Body part') {
      filtered.sort((a, b) => a.bodyPartName.compareTo(b.bodyPartName));
    }
    return filtered;
  }

  Widget _card(BuildContext context, Injury i) => Padding(
    padding: EdgeInsets.only(bottom: context.u(12)),
    child: TapCard(
      radius: 20,
      padding: EdgeInsets.all(context.u(14)),
      onTap: () => openInjury(context, i),
      child: Row(
        children: [
          IconBadge(injuryIcon(i), size: 62, asset: injuryAsset(i)),
          SizedBox(width: context.u(14)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  i.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.heading(context, 16, w: FontWeight.w600),
                ),
                SizedBox(height: context.u(4)),
                Text(
                  i.summary,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body(context, 13, height: 1.35),
                ),
              ],
            ),
          ),
          BookmarkButton(injuryId: i.id),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListenableBuilder(
        listenable: AppState.instance,
        builder: (context, _) {
          final items = _visible();
          final hasAny = AppState.instance.savedNewestFirst.isNotEmpty;
          return PageScroll(
            header: [
              BackHeader(title: ''),
              SizedBox(height: context.u(14)),
              Text(
                appLabel(context, 'Saved guides'),
                style: AppText.heading(context, 28),
              ),
              SizedBox(height: context.u(6)),
            ],
            children: [
              Text(
                appLabel(
                  context,
                  'Quick access to your bookmarked first-aid guides.',
                ),
                style: AppText.body(context, 14),
              ),
              SizedBox(height: context.u(16)),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: context.u(44),
                      padding: EdgeInsets.symmetric(horizontal: context.u(14)),
                      decoration: BoxDecoration(
                        color: context.palette.surface,
                        borderRadius: BorderRadius.circular(context.u(22)),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.search_rounded,
                            color: context.palette.textSoft,
                            size: context.u(22),
                          ),
                          SizedBox(width: context.u(8)),
                          Expanded(
                            child: TextField(
                              onChanged: (v) => setState(() => _q = v),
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
                                  'Search saved guides',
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
                  ),
                  SizedBox(width: context.u(10)),
                  PopupMenuButton<String>(
                    initialValue: _sort,
                    onSelected: (v) => setState(() => _sort = v),
                    itemBuilder: (_) => [
                      for (final s in _sorts)
                        PopupMenuItem(value: s, child: Text(s)),
                    ],
                    child: Container(
                      height: context.u(44),
                      padding: EdgeInsets.symmetric(horizontal: context.u(14)),
                      decoration: BoxDecoration(
                        color: context.palette.surface,
                        borderRadius: BorderRadius.circular(context.u(22)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _sort,
                            style: AppText.body(
                              context,
                              13,
                              w: FontWeight.w500,
                              color: context.palette.text,
                            ),
                          ),
                          SizedBox(width: context.u(4)),
                          Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: context.palette.text,
                            size: context.u(20),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: context.u(18)),
              if (items.isEmpty)
                Padding(
                  padding: EdgeInsets.only(top: context.u(24)),
                  child: Center(
                    child: Text(
                      hasAny ? 'No saved guides match your search.' : 'No saved guides yet.\nTap the bookmark on any guide to save it here.',
                      textAlign: TextAlign.center,
                      style: AppText.body(context, 14, height: 1.5),
                    ),
                  ),
                )
              else
                for (final i in items) _card(context, i),
            ],
          );
        },
      ),
    );
  }
}
