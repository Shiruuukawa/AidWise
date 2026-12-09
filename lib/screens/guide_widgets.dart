import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../core/app_icons.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';
import '../data/models.dart';
import '../data/guide_repository.dart';
import '../data/app_language.dart';
import 'injury_info_screen.dart';

IconData injuryIcon(Injury i) {
  if (i.isUrgent) return Icons.warning_amber_rounded;
  final n = i.name.toLowerCase();
  if (n.contains('burn')) return Icons.local_fire_department_outlined;
  if (n.contains('nosebleed') || n.contains('bleeding')) {
    return Icons.water_drop_outlined;
  }
  if (n.contains('cut') ||
      n.contains('scrape') ||
      n.contains('scratch') ||
      n.contains('abrasion') ||
      n.contains('bruise') ||
      n.contains('blister')) {
    return Icons.healing;
  }
  if (n.contains('sprain') ||
      n.contains('strain') ||
      n.contains('pulled') ||
      n.contains('stiff')) {
    return Icons.accessibility_new_rounded;
  }
  return Icons.add_box_outlined;
}

String? injuryAsset(Injury injury) {
  if (injury.isUrgent) return 'alert.svg';
  final name = injury.name.toLowerCase();
  if (name.contains('nosebleed')) return 'nosebleeds.svg';
  if (name.contains('sprain')) return 'sprains.svg';
  if (name.contains('blister')) return 'blisters.svg';
  if (name.contains('bruise') || name.contains('contusion')) {
    return 'bruises.svg';
  }
  if (name.contains('cut') || name.contains('laceration')) {
    return 'minor_cuts.svg';
  }
  if (name.contains('scrape') ||
      name.contains('scratch') ||
      name.contains('abrasion')) {
    return 'scrapes.svg';
  }
  if (name.contains('burn')) return 'minor_burns.svg';
  return null;
}

void openInjury(BuildContext context, Injury injury) {
  Navigator.of(
    context,
  ).push(MaterialPageRoute(builder: (_) => InjuryInfoScreen(injury: injury)));
}

class InjuryRow extends StatelessWidget {
  final Injury injury;
  final bool showBodyPart;
  const InjuryRow({super.key, required this.injury, this.showBodyPart = false});
  @override
  Widget build(BuildContext context) {
    final repo = GuideRepository.instance;
    final fil = AppState.instance.filipino;
    final display = repo.displayGuide(injury, fil);
    final sub = showBodyPart
        ? '${appLabel(context, injury.bodyPartName)} · ${display.summary}'
        : display.summary;
    return Padding(
      padding: EdgeInsets.only(bottom: context.u(12)),
      child: TapCard(
        radius: 16,
        padding: EdgeInsets.symmetric(
          horizontal: context.u(16),
          vertical: context.u(16),
        ),
        onTap: () => openInjury(context, injury),
        child: Row(
          children: [
            AidWiseIcon(
              injuryIcon(injury),
              color: AppColors.red,
              size: context.u(26),
              asset: injuryAsset(injury),
            ),
            SizedBox(width: context.u(14)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    repo.displayName(injury, fil),
                    style: AppText.body(
                      context,
                      16,
                      w: FontWeight.w600,
                      color: context.palette.text,
                    ),
                  ),
                  SizedBox(height: context.u(3)),
                  Text(
                    sub,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(context, 13, height: 1.35),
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
  }
}

class BookmarkButton extends StatelessWidget {
  final String injuryId;
  const BookmarkButton({super.key, required this.injuryId});
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final saved = AppState.instance.isSaved(injuryId);
        return IconButton(
          tooltip: saved ? 'Remove from saved guides' : 'Save guide',
          onPressed: () => AppState.instance.toggleSaved(injuryId),
          icon: Icon(
            saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
            color: saved ? AppColors.red : context.palette.text,
            size: context.u(26),
          ),
        );
      },
    );
  }
}
