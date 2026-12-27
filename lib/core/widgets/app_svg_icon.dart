import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Soft professional SVG icon from [assets/icons].
class AppSvgIcon extends StatelessWidget {
  const AppSvgIcon(
    this.assetName, {
    super.key,
    this.size = 22,
    this.color,
  });

  final String assetName;
  final double size;
  final Color? color;

  static String path(String name) => 'assets/icons/$name.svg';

  @override
  Widget build(BuildContext context) {
    final resolved = color ?? IconTheme.of(context).color;
    return SvgPicture.asset(
      path(assetName),
      width: size,
      height: size,
      colorFilter: resolved == null
          ? null
          : ColorFilter.mode(resolved, BlendMode.srcIn),
    );
  }
}

abstract final class AppIcons {
  static const home = 'home';
  static const homeFilled = 'home_filled';
  static const esim = 'esim';
  static const esimFilled = 'esim_filled';
  static const phone = 'phone';
  static const phoneFilled = 'phone_filled';
  static const profile = 'profile';
  static const profileFilled = 'profile_filled';
  static const search = 'search';
  static const notification = 'notification';
  static const location = 'location';
  static const globe = 'globe';
  static const mapPin = 'map_pin';
  static const regions = 'regions';
  static const wifi = 'wifi';
  static const download = 'download';
  static const plan = 'plan';
  static const install = 'install';
  static const connect = 'connect';
  static const chevronRight = 'chevron_right';
  static const star = 'star';
  static const starFilled = 'star_filled';
}
