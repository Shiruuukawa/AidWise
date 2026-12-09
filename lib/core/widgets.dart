import '../screens/shell.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'app_icons.dart';

import 'package:url_launcher/url_launcher.dart';

import 'theme.dart';
import '../data/app_state.dart';

Future<void> openUri(Uri uri) async {
  try {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {}
}

Future<bool> confirmAction(
  BuildContext context,
  String title,
  String body,
  String action,
) async {
  final state = AppState.instance;
  return await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          backgroundColor: dialog.palette.white,
          title: Text(title, style: AppText.heading(dialog, 18)),
          content: Text(body, style: AppText.body(dialog, 14, height: 1.4)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: Text(state.tr('Cancel', 'Kanselahin')),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: Text(
                action,
                style: TextStyle(
                  color: dialog.palette.red,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ) ==
      true;
}

class ContentColumn extends StatelessWidget {
  final Widget child;
  const ContentColumn({super.key, required this.child});
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 600),
      child: child,
    ),
  );
}

class PageScroll extends StatelessWidget {
  final List<Widget> children;
  final List<Widget> header;
  final EdgeInsets? padding;
  final ScrollController? controller;
  const PageScroll({
    super.key,
    required this.children,
    this.header = const [],
    this.padding,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final inset =
        padding ??
        EdgeInsets.fromLTRB(
          context.u(24),
          context.u(12),
          context.u(24),
          context.u(28),
        );
    return SafeArea(
      child: ContentColumn(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (header.isNotEmpty)
              ColoredBox(
                color: Theme.of(context).scaffoldBackgroundColor,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    inset.left,
                    inset.top,
                    inset.right,
                    0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: header,
                  ),
                ),
              ),
            Expanded(
              child: SingleChildScrollView(
                controller: controller,
                padding: EdgeInsets.fromLTRB(
                  inset.left,
                  header.isEmpty ? inset.top : 0,
                  inset.right,
                  inset.bottom,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: children,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BackHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;
  const BackHeader({super.key, required this.title, this.trailing});
  @override
  Widget build(BuildContext context) {
    final localPop = Navigator.of(context).canPop();
    final shortcut = ShellScope.maybeOf(context);
    final canPop = localPop || (shortcut?.isChatShortcut ?? false);
    return Row(
      children: [
        if (canPop) ...[
          InkResponse(
            onTap: () {
              if (localPop) {
                Navigator.of(context).maybePop();
              } else {
                shortcut?.returnToChat();
              }
            },
            radius: 24,
            child: Padding(
              padding: EdgeInsets.all(context.u(4)),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                size: context.u(20),
                color: context.palette.text,
              ),
            ),
          ),
          SizedBox(width: context.u(12)),
        ],
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.body(
              context,
              16,
              w: FontWeight.w600,
              color: context.palette.text,
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}

class StepLabel extends StatelessWidget {
  final String text;
  const StepLabel(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: AppText.body(
      context,
      11,
      w: FontWeight.w600,
      color: context.palette.red,
    ).copyWith(letterSpacing: 0.3),
  );
}

class TapCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final Color? color;
  final double radius;
  final EdgeInsets? padding;
  final Border? border;
  const TapCard({
    super.key,
    required this.child,
    this.onTap,
    this.color,
    this.radius = 14,
    this.padding,
    this.border,
  });
  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(context.u(radius));
    return Material(
      color: color ?? context.palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: r,
        side: border?.top ?? BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: padding ?? EdgeInsets.all(context.u(14)),
          child: child,
        ),
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap;
  final bool trailingArrow;
  const PrimaryButton({
    super.key,
    required this.label,
    this.onTap,
    this.icon,
    this.trailingArrow = true,
  });
  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.red,
      borderRadius: BorderRadius.circular(context.u(14)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: context.u(54),
          padding: EdgeInsets.symmetric(horizontal: context.u(16)),
          child: Row(
            mainAxisAlignment: icon != null
                ? MainAxisAlignment.center
                : MainAxisAlignment.spaceBetween,
            children: [
              if (icon != null) ...[
                Icon(icon, color: Colors.white, size: context.u(18)),
                SizedBox(width: context.u(8)),
              ],
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body(
                    context,
                    15,
                    w: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
              if (icon == null && trailingArrow)
                Icon(
                  Icons.arrow_forward_rounded,
                  color: Colors.white,
                  size: context.u(22),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class InfoBox extends StatelessWidget {
  final String title;
  final String? text;
  final List<String> bullets;
  final bool alert;
  final Widget? leading;
  const InfoBox({
    super.key,
    required this.title,
    this.text,
    this.bullets = const [],
    this.alert = false,
    this.leading,
  });
  @override
  Widget build(BuildContext context) {
    final titleColor = alert ? context.palette.red : context.palette.text;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.u(16)),
      decoration: BoxDecoration(
        color: alert ? context.palette.redSoft : context.palette.surface,
        borderRadius: BorderRadius.circular(context.u(16)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (leading != null) ...[leading!, SizedBox(width: context.u(12))],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppText.body(
                    context,
                    13.5,
                    w: FontWeight.w700,
                    color: titleColor,
                  ),
                ),
                if (text != null && text!.isNotEmpty) ...[
                  SizedBox(height: context.u(6)),
                  Text(text!, style: AppText.body(context, 13.5, height: 1.45)),
                ],
                for (final b in bullets) Bullet(b, size: 13.5),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class Bullet extends StatelessWidget {
  final String text;
  final double size;
  const Bullet(this.text, {super.key, this.size = 14});
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: context.u(5)),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(
            top: context.u(size * 0.62),
            right: context.u(8),
          ),
          child: Container(
            width: context.u(4),
            height: context.u(4),
            decoration: BoxDecoration(
              color: context.palette.textSoft,
              shape: BoxShape.circle,
            ),
          ),
        ),
        Expanded(
          child: Text(text, style: AppText.body(context, size, height: 1.45)),
        ),
      ],
    ),
  );
}

class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: context.u(20), bottom: context.u(6)),
    child: Text(text, style: AppText.heading(context, 17, w: FontWeight.w500)),
  );
}

class IconBadge extends StatelessWidget {
  final IconData icon;
  final double size;
  final String? asset;
  const IconBadge(this.icon, {super.key, this.size = 56, this.asset});
  @override
  Widget build(BuildContext context) => Container(
    width: context.u(size),
    height: context.u(size),
    decoration: BoxDecoration(
      color: context.palette.redSoft,
      borderRadius: BorderRadius.circular(context.u(14)),
    ),
    child: Center(
      child: AidWiseIcon(
        icon,
        color: AppColors.red,
        size: context.u(size * 0.5),
        asset: asset,
      ),
    ),
  );
}

class AidWiseLogo extends StatelessWidget {
  final double size;
  const AidWiseLogo({super.key, this.size = 26});
  @override
  Widget build(BuildContext context) => SizedBox(
    width: context.u(size),
    height: context.u(size * 1.15),
    child: Transform.scale(
      scale: 1.4,
      child: SvgPicture.asset(
        'assets/icons/aidwise_shield.svg',
        fit: BoxFit.contain,
      ),
    ),
  );
}

class _BalloonPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final red = Paint()..color = AppColors.red;
    canvas.drawOval(Rect.fromLTWH(w * .08, 0, w * .84, h * .72), red);
    final knot = Path()
      ..moveTo(w * .5, h * .70)
      ..lineTo(w * .40, h * .80)
      ..lineTo(w * .60, h * .80)
      ..close();
    canvas.drawPath(knot, red);
    final string = Path()
      ..moveTo(w * .5, h * .80)
      ..cubicTo(w * .30, h * .86, w * .70, h * .92, w * .45, h);
    canvas.drawPath(
      string,
      Paint()
        ..color = AppColors.red
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * .06
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawOval(
      Rect.fromLTWH(w * .22, h * .12, w * .16, h * .22),
      Paint()..color = const Color(0x44FFFFFF),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class Balloon extends StatelessWidget {
  final double size;
  const Balloon({super.key, this.size = 30});
  @override
  Widget build(BuildContext context) => SizedBox(
    width: context.u(size),
    height: context.u(size * 1.3),
    child: CustomPaint(painter: _BalloonPainter()),
  );
}

class FirstAidKitArt extends StatelessWidget {
  final double size;
  const FirstAidKitArt({super.key, this.size = 120});
  @override
  Widget build(BuildContext context) => SizedBox(
    width: context.u(size),
    height: context.u(size * .92),
    child: Image.asset(
      'assets/images/first_aid_kit_artwork.png',
      fit: BoxFit.contain,
    ),
  );
}
