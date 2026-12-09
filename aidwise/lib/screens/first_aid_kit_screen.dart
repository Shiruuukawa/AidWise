import 'package:material_ui/material_ui.dart';

import '../data/app_language.dart';
import '../core/theme.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';
import '../data/kit_items.dart';

class FirstAidKitScreen extends StatelessWidget {
  const FirstAidKitScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageScroll(
        header: [
          BackHeader(title: appLabel(context, 'First aid kit')),
          SizedBox(height: context.u(16)),
          Text(
            appLabel(context, 'First aid kit'),
            style: AppText.heading(context, 28),
          ),
          SizedBox(height: context.u(8)),
        ],
        children: [
          Text(
            appLabel(
              context,
              'Basic items worth keeping ready. Tick what you already have.',
            ),
            style: AppText.body(context, 14.5, height: 1.45),
          ),
          SizedBox(height: context.u(18)),
          Text(
            appLabel(
              context,
              'Your selections are remembered on this device and used to highlight supplies mentioned in first-aid guides. They are also ready for future AI suggestions.',
            ),
            style: AppText.body(context, 13, height: 1.45),
          ),
          SizedBox(height: context.u(16)),
          ValueListenableBuilder<Set<String>>(
            valueListenable: AppState.instance.kitChanges,
            builder: (context, selected, _) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${kitItems.where((item) => selected.contains(item.id)).length} of ${kitItems.length} items ready',
                  style: AppText.body(
                    context,
                    12.5,
                    w: FontWeight.w600,
                    color: context.palette.red,
                  ),
                ),
                SizedBox(height: context.u(10)),
                for (final item in kitItems)
                  Padding(
                    padding: EdgeInsets.only(bottom: context.u(8)),
                    child: Semantics(
                      checked: selected.contains(item.id),
                      child: TapCard(
                        radius: 14,
                        padding: EdgeInsets.symmetric(
                          horizontal: context.u(14),
                          vertical: context.u(12),
                        ),
                        onTap: () => AppState.instance.toggleKitItem(item.id),
                        child: Row(
                          children: [
                            Icon(
                              selected.contains(item.id)
                                  ? Icons.check_circle_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              color: selected.contains(item.id)
                                  ? AppColors.red
                                  : context.palette.textMute,
                              size: context.u(24),
                            ),
                            SizedBox(width: context.u(12)),
                            Expanded(
                              child: Text(
                                item.label,
                                style: AppText.body(
                                  context,
                                  14.5,
                                  w: FontWeight.w500,
                                  color: context.palette.text,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(height: context.u(8)),
          InfoBox(
            title: appLabel(context, 'Keep it ready'),
            text: appLabel(
              context,
              'Check expiry dates regularly and restock items after you use them.',
            ),
          ),
        ],
      ),
    );
  }
}
