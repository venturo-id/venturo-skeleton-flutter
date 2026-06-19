import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:venturo_skeleton/app/core/extensions/context_ext.dart';
import 'package:venturo_skeleton/app/core/platform/app_platform.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';

/// Page shell that renders a Material Scaffold + AppBar on Android and a
/// CupertinoPageScaffold + CupertinoNavigationBar on iOS. Use this for EVERY
/// screen instead of Scaffold directly (see PATTERNS.md).
///
/// Note: iOS HIG doesn't use FloatingActionButtons — [floatingActionButton]
/// is ignored on the Cupertino path. Put primary actions in [actions] instead.
class AdaptiveScaffold extends StatelessWidget {
  final String? title;
  final Widget? titleWidget;
  final Widget body;
  final List<Widget>? actions;
  final Widget? leading;
  final bool automaticallyImplyLeading;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final Color? backgroundColor;
  final bool resizeToAvoidBottomInset;
  final bool useSafeArea;

  const AdaptiveScaffold({
    super.key,
    this.title,
    this.titleWidget,
    required this.body,
    this.actions,
    this.leading,
    this.automaticallyImplyLeading = true,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.backgroundColor,
    this.resizeToAvoidBottomInset = true,
    this.useSafeArea = true,
  });

  bool get _hasNavBar =>
      title != null ||
      titleWidget != null ||
      (actions != null && actions!.isNotEmpty) ||
      leading != null;

  @override
  Widget build(BuildContext context) {
    if (AppPlatform.isCupertino) {
      return _buildCupertino(context);
    }
    return _buildMaterial(context);
  }

  Widget _buildMaterial(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      appBar: _hasNavBar
          ? AppBar(
              title: titleWidget ?? (title != null ? Text(title!) : null),
              leading: leading,
              actions: actions,
              automaticallyImplyLeading: automaticallyImplyLeading,
            )
          : null,
      body: useSafeArea ? SafeArea(child: body) : body,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
    );
  }

  Widget _buildCupertino(BuildContext context) {
    final bg =
        backgroundColor ??
        (context.isDarkMode ? AppColors.backgroundDark : AppColors.background);

    final navBar = _hasNavBar
        ? CupertinoNavigationBar(
            middle: titleWidget ?? (title != null ? Text(title!) : null),
            leading: leading,
            automaticallyImplyLeading: automaticallyImplyLeading,
            trailing: (actions != null && actions!.isNotEmpty)
                ? Row(mainAxisSize: MainAxisSize.min, children: actions!)
                : null,
            backgroundColor:
                (context.isDarkMode ? AppColors.surfaceDark : AppColors.surface)
                    .withValues(alpha: 0.92),
            border: Border(
              bottom: BorderSide(
                color: context.isDarkMode
                    ? AppColors.dividerDark
                    : AppColors.divider,
                width: 0.5,
              ),
            ),
          )
        : null;

    Widget content = body;
    if (bottomNavigationBar != null) {
      content = Column(
        children: [
          Expanded(child: body),
          bottomNavigationBar!,
        ],
      );
    }

    // CupertinoPageScaffold does not inject a Material ancestor (unlike Scaffold),
    // so Material widgets (InkWell, TextField, Slider, etc.) inside the body
    // would throw "No Material widget found". Wrapping in transparent Material
    // fixes this without affecting appearance.
    content = Material(color: Colors.transparent, child: content);

    return CupertinoPageScaffold(
      backgroundColor: bg,
      navigationBar: navBar,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      child: useSafeArea
          ? SafeArea(child: content)
          : content,
    );
  }
}
