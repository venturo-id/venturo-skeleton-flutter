import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:venturo_skeleton/app/core/extensions/context_ext.dart';
import 'package:venturo_skeleton/app/core/platform/app_platform.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';

/// A sliver app bar with a large (collapsible) title.
/// iOS renders [CupertinoSliverNavigationBar]; Android renders
/// [SliverAppBar.large]. Both collapse the large title on scroll.
///
/// Must be placed inside a [CustomScrollView] alongside at least one
/// scrollable sliver:
///
/// ```dart
/// CustomScrollView(
///   slivers: [
///     AdaptiveLargeTitleAppBar(title: 'Products', trailing: [filterButton]),
///     SliverList.builder(...),
///   ],
/// )
/// ```
class AdaptiveLargeTitleAppBar extends StatelessWidget {
  final String title;
  final List<Widget>? trailing;
  final Widget? leading;
  final bool pinned;

  const AdaptiveLargeTitleAppBar({
    super.key,
    required this.title,
    this.trailing,
    this.leading,
    this.pinned = true,
  });

  @override
  Widget build(BuildContext context) {
    if (AppPlatform.isCupertino) {
      return CupertinoSliverNavigationBar(
        largeTitle: Text(title),
        leading: leading,
        trailing: trailing != null
            ? Row(mainAxisSize: MainAxisSize.min, children: trailing!)
            : null,
        backgroundColor:
            (context.isDarkMode ? AppColors.surfaceDark : AppColors.surface)
                .withValues(alpha: 0.92),
        border: Border(
          bottom: BorderSide(
            color:
                context.isDarkMode ? AppColors.dividerDark : AppColors.divider,
            width: 0.5,
          ),
        ),
      );
    }

    return SliverAppBar.large(
      title: Text(title),
      leading: leading,
      actions: trailing,
      pinned: pinned,
      automaticallyImplyLeading: leading == null,
    );
  }
}
