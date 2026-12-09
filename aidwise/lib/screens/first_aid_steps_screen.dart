import 'package:material_ui/material_ui.dart';

import '../data/app_language.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import '../data/models.dart';
import '../data/guide_repository.dart';
import '../data/app_state.dart';
import '../data/kit_items.dart';
import 'chat_screen.dart';
import 'guide_widgets.dart';

class FirstAidStepsScreen extends StatelessWidget {
  final Injury injury;
  const FirstAidStepsScreen({super.key, required this.injury});

  Widget _step(BuildContext context, int n, GuideStep s) => Padding(
    padding: EdgeInsets.only(bottom: context.u(16)),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: context.u(32),
          height: context.u(32),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: context.palette.redSoft,
            borderRadius: BorderRadius.circular(context.u(10)),
          ),
          child: Text(
            '$n',
            style: AppText.body(
              context,
              13.5,
              w: FontWeight.w700,
              color: context.palette.red,
            ),
          ),
        ),
        SizedBox(width: context.u(14)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (s.title.isNotEmpty) ...[
                Text(
                  s.title,
                  style: AppText.body(
                    context,
                    15,
                    w: FontWeight.w700,
                    color: context.palette.text,
                  ),
                ),
                SizedBox(height: context.u(3)),
                Text(s.body, style: AppText.body(context, 14, height: 1.45)),
              ] else
                Padding(
                  padding: EdgeInsets.only(top: context.u(5)),
                  child: Text(
                    s.body,
                    style: AppText.body(
                      context,
                      14.5,
                      color: context.palette.text,
                      height: 1.45,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    final repository = GuideRepository.instance;
    final display = repository.displayGuide(injury, state.filipino);
    return Scaffold(
      body: PageScroll(
        header: [
          BackHeader(
            title: repository.displayName(injury, state.filipino),
            trailing: BookmarkButton(injuryId: injury.id),
          ),
          SizedBox(height: context.u(18)),
          Text(
            appLabel(context, 'First-aid steps'),
            style: AppText.heading(context, 28),
          ),
          SizedBox(height: context.u(10)),
        ],
        children: [
          if (state.filipino && !repository.hasFilipino(injury.id))
            Text(
              'English guide (wala pang salin sa Filipino).',
              style: AppText.body(context, 12),
            ),
          Text(display.summary, style: AppText.body(context, 14, height: 1.45)),
          SizedBox(height: context.u(16)),
          InfoBox(
            alert: true,
            title: state.tr('Get medical advice promptly', 'Magpatingin agad'),
            text: display.helpText.isEmpty ? null : display.helpText,
            bullets: display.help,
          ),
          SizedBox(height: context.u(20)),
          ValueListenableBuilder<Set<String>>(
            valueListenable: AppState.instance.kitChanges,
            builder: (context, selected, _) {
              final matches = mentionedKitItems(injury, selected);
              if (matches.isEmpty) return const SizedBox.shrink();
              return Padding(
                padding: EdgeInsets.only(bottom: context.u(20)),
                child: InfoBox(
                  title: state.tr(
                    'From your first aid kit',
                    'Mga gamit sa iyong first aid kit',
                  ),
                  text: state.tr(
                    'These saved supplies match terms in the steps below. This is not a complete supply list. Follow the guide and seek help when needed.',
                    'Ito ang mga gamit mo na nabanggit sa mga hakbang sa ibaba. Hindi ito buong listahan ng kailangan. Sundin ang gabay at humingi ng tulong kung kailangan.',
                  ),
                  bullets: matches.map((item) => item.label).toList(),
                ),
              );
            },
          ),
          for (var i = 0; i < display.steps.length; i++)
            _step(context, i + 1, display.steps[i]),
          if (display.avoid.isNotEmpty) ...[
            SizedBox(height: context.u(4)),
            InfoBox(
              title: state.tr('What to avoid', 'Mga dapat iwasan'),
              bullets: display.avoid,
            ),
          ],
          SizedBox(height: context.u(14)),
          TapCard(
            radius: 16,
            padding: EdgeInsets.all(context.u(16)),
            onTap: () => openChat(context, guideId: injury.id),
            child: Row(
              children: [
                const Balloon(size: 22),
                SizedBox(width: context.u(14)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        appLabel(context, 'Need a simpler explanation?'),
                        style: AppText.body(
                          context,
                          14,
                          w: FontWeight.w700,
                          color: context.palette.text,
                        ),
                      ),
                      SizedBox(height: context.u(3)),
                      Text(
                        state.tr(
                          'AI may be wrong. Never delay care.',
                          'Puwedeng magkamali ang AI. Huwag ipagpaliban ang pagpapagamot.',
                        ),
                        style: AppText.body(context, 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: context.u(16)),
          Text(
            appLabel(context, injury.sources.length > 1 ? 'Sources' : 'Source'),
            style: AppText.body(
              context,
              12,
              w: FontWeight.w600,
              color: context.palette.textSoft,
            ),
          ),
          SizedBox(height: context.u(4)),
          for (final s in injury.sources)
            Padding(
              padding: EdgeInsets.only(top: context.u(4)),
              child: InkWell(
                onTap: s.url.isEmpty ? null : () => openUri(Uri.parse(s.url)),
                child: Text(
                  s.label,
                  style:
                      AppText.body(
                        context,
                        12,
                        color: s.url.isEmpty
                            ? context.palette.textMute
                            : context.palette.red,
                        height: 1.4,
                      ).copyWith(
                        decoration: s.url.isEmpty
                            ? TextDecoration.none
                            : TextDecoration.underline,
                      ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
