import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

class AidWiseIcon extends StatelessWidget {
  final IconData icon;
  final double size;
  final Color color;
  final String? asset;

  const AidWiseIcon(
    this.icon, {
    super.key,
    required this.size,
    required this.color,
    this.asset,
  });

  static final _assets = <IconData, String>{
    Icons.home_outlined: 'home.svg',
    Icons.menu_book_outlined: 'book.svg',
    Icons.warning_amber_rounded: 'alert.svg',
    Icons.settings_outlined: 'settings.svg',
    Icons.local_hospital_outlined: 'campus_clinic.svg',
    Icons.medical_services_outlined: 'first_aid_kit.svg',
    Icons.add_box_outlined: 'cross.svg',
  };

  static const _originalColors = <String>{
    'campus_clinic.svg',
    'first_aid_kit.svg',
    'sprains.svg',
    'nosebleeds.svg',
  };

  @override
  Widget build(BuildContext context) {
    final name = asset ?? _assets[icon];
    if (name == null) {
      return Icon(icon, size: size, color: color);
    }
    return SizedBox.square(
      dimension: size,
      child: SvgPicture.asset(
        'assets/icons/$name',
        fit: BoxFit.contain,
        colorFilter: _originalColors.contains(name)
            ? null
            : ColorFilter.mode(color, BlendMode.srcIn),
      ),
    );
  }
}
