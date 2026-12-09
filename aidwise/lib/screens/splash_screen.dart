import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../core/widgets.dart';
import '../data/app_state.dart';
import '../data/guide_repository.dart';
import 'shell.dart';
import 'welcome_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  double _progress = 0;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _go());
  }

  Future<void> _go() async {
    if (!mounted) return;
    setState(() {
      _progress = 0;
      _failed = false;
    });
    final elapsed = Stopwatch()..start();
    try {
      await AppState.instance.init();
      if (!mounted) return;
      setState(() => _progress = 0.5);
      await GuideRepository.instance.load();
      if (!mounted) return;
      setState(() => _progress = 1);
      final next = AppState.instance.onboarded
          ? const AppShell()
          : const WelcomeScreen();
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
      if (!MediaQuery.disableAnimationsOf(context)) {
        final remaining = 1200 - elapsed.elapsedMilliseconds;
        await Future<void>.delayed(
          Duration(milliseconds: remaining > 600 ? remaining : 600),
        );
      }
      if (mounted) {
        Navigator.of(context)
            .pushReplacement(MaterialPageRoute(builder: (_) => next));
      }
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AidWiseLogo(size: 76),
              SizedBox(height: context.u(22)),
              Text('AidWise', style: AppText.heading(context, 34)),
              SizedBox(height: context.u(22)),
              Text(
                'Know what to do.\nBe ready to help.',
                textAlign: TextAlign.center,
                style: AppText.body(context, 16, height: 1.5),
              ),
              SizedBox(height: context.u(22)),
              SizedBox(
                width: context.u(128),
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: _progress),
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 550),
                  curve: Curves.easeOut,
                  builder: (context, value, _) => LinearProgressIndicator(
                    value: value,
                    minHeight: context.u(4),
                    color: context.palette.red,
                    backgroundColor: context.palette.surface,
                  ),
                ),
              ),
              if (_failed)
                TextButton(
                  onPressed: _go,
                  child: const Text('Unable to load. Retry'),
                ),
              SizedBox(height: context.u(18)),
              Text(
                'FIRST AID FOR STUDENTS',
                style: AppText.body(
                  context,
                  11,
                  w: FontWeight.w600,
                  color: context.palette.textSoft,
                ).copyWith(letterSpacing: 0.4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
