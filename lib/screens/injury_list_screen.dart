import 'package:material_ui/material_ui.dart';

import '../data/app_language.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import '../data/models.dart';
import 'chat_screen.dart';
import 'guide_widgets.dart';

class InjuryListScreen extends StatelessWidget {
  final BodyPart bodyPart;
  const InjuryListScreen({super.key, required this.bodyPart});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageScroll(
        header: [
          BackHeader(title: appLabel(context, 'Body parts')),
          SizedBox(height: context.u(14)),
          StepLabel(appLabel(context, 'Step 2 of 3 · Injury')),
          SizedBox(height: context.u(14)),
        ],
        children: [
          Text(
            appLabel(context, bodyPart.name),
            style: AppText.heading(context, 28),
          ),
          SizedBox(height: context.u(8)),
          Text(
            appLabel(context, 'What happened? Choose the closest match.'),
            style: AppText.body(context, 14.5),
          ),
          SizedBox(height: context.u(18)),
          for (final i in bodyPart.injuries) InjuryRow(injury: i),
          InfoBox(
            title: appLabel(context, 'Unsure which injury to choose?'),
            text: appLabel(
              context,
              'AI can suggest a guide from your description. It cannot diagnose an injury.',
            ),
          ),
          SizedBox(height: context.u(14)),
          InkWell(
            onTap: () => openChat(context, bodyPart: bodyPart.name),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: context.u(4)),
              child: Row(
                children: [
                  Icon(
                    Icons.auto_awesome_outlined,
                    color: AppColors.red,
                    size: context.u(24),
                  ),
                  SizedBox(width: context.u(10)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          appLabel(context, 'Get an AI guide suggestion'),
                          style: AppText.body(
                            context,
                            14,
                            w: FontWeight.w700,
                            color: context.palette.red,
                          ),
                        ),
                        SizedBox(height: context.u(3)),
                        Text(
                          appLabel(context, 'Click here to ask Mr. P. Wise.'),
                          style: AppText.body(
                            context,
                            12,
                            color: context.palette.textMute,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: context.u(14)),
          InfoBox(
            alert: true,
            title: appLabel(context, "Don't delay urgent care"),
            text: appLabel(
              context,
              'Severe pain, heavy bleeding or a visibly deformed limb? Seek urgent medical help.',
            ),
          ),
        ],
      ),
    );
  }
}
