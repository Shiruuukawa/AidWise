import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../core/app_icons.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';
import 'shell.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  Widget _feature(BuildContext context, IconData icon, String text) => Padding(
    padding: EdgeInsets.only(bottom: context.u(14)),
    child: Row(
      children: [
        AidWiseIcon(icon, color: AppColors.red, size: context.u(22)),
        SizedBox(width: context.u(12)),
        Expanded(
          child: Text(
            text,
            style: AppText.body(
              context,
              14.5,
              w: FontWeight.w700,
              color: context.palette.text,
            ),
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageScroll(
        padding: EdgeInsets.fromLTRB(
          context.u(24),
          context.u(40),
          context.u(24),
          context.u(24),
        ),
        children: [
          Container(
            width: double.infinity,
            height: context.u(210),
            decoration: BoxDecoration(
              color: context.palette.pink,
              borderRadius: BorderRadius.circular(context.u(28)),
            ),
            child: Center(child: AidWiseLogo(size: 100)),
          ),
          SizedBox(height: context.u(28)),
          Text(
            'A little knowledge.\nA lot more confidence.',
            style: AppText.heading(context, 26, height: 1.3),
          ),
          SizedBox(height: context.u(18)),
          Text(
            'Your first-aid companion for everyday student life. Find clear steps when you need them.',
            style: AppText.body(context, 15, height: 1.5),
          ),
          SizedBox(height: context.u(22)),
          _feature(
            context,
            Icons.menu_book_outlined,
            'Easy-to-follow first aid',
          ),
          _feature(
            context,
            Icons.accessibility_new_rounded,
            'Find guidance by body part',
          ),
          _feature(
            context,
            Icons.auto_awesome_outlined,
            'AI chatbot for first-aid guidance',
          ),
          SizedBox(height: context.u(8)),
          PrimaryButton(
            label: 'Get started',
            onTap: () async {
              await AppState.instance.setOnboarded();
              if (!context.mounted) return;
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const AppShell()),
              );
            },
          ),
          SizedBox(height: context.u(20)),
          Center(
            child: Text(
              'For learning and guidance, not diagnosis.\nIn an emergency, call local emergency services.',
              textAlign: TextAlign.center,
              style: AppText.body(context, 12, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}
