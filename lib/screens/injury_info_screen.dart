import 'package:material_ui/material_ui.dart';

import '../data/app_language.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import '../data/models.dart';
import '../data/app_state.dart';
import '../data/guide_repository.dart';
import 'first_aid_steps_screen.dart';
import 'guide_widgets.dart';

class InjuryInfoScreen extends StatelessWidget {
  final Injury injury;
  const InjuryInfoScreen({super.key, required this.injury});

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    final repository = GuideRepository.instance;
    final display = repository.displayGuide(injury, state.filipino);
    return Scaffold(
      body: PageScroll(
        header: [
          BackHeader(
            title: injury.bodyPartName,
            trailing: BookmarkButton(injuryId: injury.id),
          ),
          SizedBox(height: context.u(8)),
          StepLabel('Step 3 of 3 · Understand & act'),
          SizedBox(height: context.u(16)),
        ],
        children: [
          Text(
            repository.displayName(injury, state.filipino),
            style: AppText.heading(context, 28, height: 1.2),
          ),
          SizedBox(height: context.u(10)),
          if (state.filipino && !repository.hasFilipino(injury.id))
            Text(
              'English guide (wala pang salin sa Filipino).',
              style: AppText.body(context, 12),
            ),
          Text(
            display.description,
            style: AppText.body(context, 14.5, height: 1.5),
          ),
          SizedBox(height: context.u(18)),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: context.u(14),
              vertical: context.u(12),
            ),
            decoration: BoxDecoration(
              color: context.palette.surface,
              borderRadius: BorderRadius.circular(context.u(12)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: context.u(20),
                  color: context.palette.textSoft,
                ),
                SizedBox(width: context.u(10)),
                Expanded(
                  child: Text(
                    state.tr(
                      'General information · not a diagnosis',
                      'Pangkalahatang gabay lang. Hindi ito diagnosis.',
                    ),
                    style: AppText.body(context, 12.5),
                  ),
                ),
              ],
            ),
          ),
          if (display.symptoms.isNotEmpty) ...[
            SectionTitle(
              state.tr('Common symptoms', 'Mga karaniwang senyales'),
            ),
            for (final s in display.symptoms) Bullet(s),
          ],
          if (display.causes.isNotEmpty) ...[
            SectionTitle(state.tr('Possible causes', 'Mga posibleng dahilan')),
            for (final s in display.causes) Bullet(s),
          ],
          if (injury.showInfectionNote) ...[
            SizedBox(height: context.u(20)),
            InfoBox(
              alert: true,
              title: state.tr(
                'Watch for signs of infection',
                'Bantayan ang senyales ng impeksiyon',
              ),
              text: state.tr(
                'Increasing redness, warmth, swelling, pus, pain that gets worse, or a fever. See a healthcare provider if these appear.',
                'Lalong namumula, umiinit, namamaga, may nana, lumalalang sakit o lagnat. Magpatingin kung may ganitong senyales.',
              ),
            ),
          ],
          SizedBox(height: context.u(26)),
          PrimaryButton(
            label: appLabel(context, 'View first-aid steps'),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => FirstAidStepsScreen(injury: injury),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
