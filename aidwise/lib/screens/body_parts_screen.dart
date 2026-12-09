import 'package:material_ui/material_ui.dart';

import '../data/app_language.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import '../data/guide_repository.dart';
import '../data/models.dart';
import 'injury_list_screen.dart';

class BodyPartsScreen extends StatelessWidget {
  const BodyPartsScreen({super.key});

  Widget _tile(BuildContext context, BodyPart p) => Expanded(
    child: TapCard(
      radius: 14,
      padding: EdgeInsets.symmetric(
        horizontal: context.u(14),
        vertical: context.u(17),
      ),
      onTap: () => Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => InjuryListScreen(bodyPart: p))),
      child: Row(
        children: [
          Expanded(
            child: Text(
              appLabel(context, p.name),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.body(
                context,
                13,
                w: FontWeight.w600,
                color: context.palette.text,
              ),
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: context.palette.textSoft,
            size: context.u(22),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final parts = GuideRepository.instance.bodyParts;
    final rows = <Widget>[];
    for (var i = 0; i < parts.length; i += 2) {
      rows.add(
        Padding(
          padding: EdgeInsets.only(bottom: context.u(10)),
          child: Row(
            children: [
              _tile(context, parts[i]),
              if (i + 1 < parts.length) ...[
                SizedBox(width: context.u(10)),
                _tile(context, parts[i + 1]),
              ],
            ],
          ),
        ),
      );
    }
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
            ],
          ),
          SizedBox(height: context.u(14)),
          BackHeader(title: appLabel(context, 'First aid guide')),
          SizedBox(height: context.u(14)),
          StepLabel(appLabel(context, 'Step 1 of 3 · Body part')),
          SizedBox(height: context.u(14)),
        ],
        children: [
          Text(
            appLabel(context, 'Where does it hurt?'),
            style: AppText.heading(context, 28),
          ),
          SizedBox(height: context.u(8)),
          Text(
            appLabel(context, 'Choose the affected area to find a guide.'),
            style: AppText.body(context, 14.5),
          ),
          SizedBox(height: context.u(18)),
          ...rows,
          SizedBox(height: context.u(10)),
          Center(
            child: Text(
              appLabel(context, 'Not sure? Choose the closest affected area.'),
              style: AppText.body(context, 12.5),
            ),
          ),
        ],
      ),
    );
  }
}
