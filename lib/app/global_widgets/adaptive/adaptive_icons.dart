import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:venturo_skeleton/app/core/platform/app_platform.dart';

/// Maps common icons to their Cupertino or Material variant so glyphs look
/// native per platform. Use `AdaptiveIcons.search` instead of `Icons.search`.
class AdaptiveIcons {
  AdaptiveIcons._();

  static IconData get back =>
      AppPlatform.isCupertino ? CupertinoIcons.back : Icons.arrow_back;
  static IconData get close =>
      AppPlatform.isCupertino ? CupertinoIcons.xmark : Icons.close;
  static IconData get search =>
      AppPlatform.isCupertino ? CupertinoIcons.search : Icons.search;
  static IconData get clear => AppPlatform.isCupertino
      ? CupertinoIcons.clear_circled_solid
      : Icons.cancel;
  static IconData get check =>
      AppPlatform.isCupertino ? CupertinoIcons.check_mark : Icons.check;
  static IconData get chevronRight => AppPlatform.isCupertino
      ? CupertinoIcons.chevron_forward
      : Icons.chevron_right;
  static IconData get add =>
      AppPlatform.isCupertino ? CupertinoIcons.add : Icons.add;
  static IconData get calendar => AppPlatform.isCupertino
      ? CupertinoIcons.calendar
      : Icons.calendar_today_outlined;
  static IconData get filter =>
      AppPlatform.isCupertino ? CupertinoIcons.slider_horizontal_3 : Icons.tune;
  static IconData get settings => AppPlatform.isCupertino
      ? CupertinoIcons.settings
      : Icons.settings_outlined;
  static IconData get person =>
      AppPlatform.isCupertino ? CupertinoIcons.person : Icons.person_outline;
  static IconData get home =>
      AppPlatform.isCupertino ? CupertinoIcons.house_fill : Icons.home_rounded;
  static IconData get bag => AppPlatform.isCupertino
      ? CupertinoIcons.bag
      : Icons.shopping_bag_outlined;
  static IconData get grid => AppPlatform.isCupertino
      ? CupertinoIcons.square_grid_2x2
      : Icons.grid_view_rounded;
  static IconData get error => AppPlatform.isCupertino
      ? CupertinoIcons.exclamationmark_triangle
      : Icons.error_outline;
  static IconData get empty =>
      AppPlatform.isCupertino ? CupertinoIcons.tray : Icons.inbox_outlined;
  static IconData get star =>
      AppPlatform.isCupertino ? CupertinoIcons.star_fill : Icons.star_rounded;
  static IconData get logout => AppPlatform.isCupertino
      ? CupertinoIcons.square_arrow_right
      : Icons.logout_rounded;
}
