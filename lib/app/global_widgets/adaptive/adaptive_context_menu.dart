import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:venturo_skeleton/app/core/platform/app_platform.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';

/// Describes a single action in an [AdaptiveContextMenu].
class AdaptiveContextMenuAction {
  final String label;
  final VoidCallback onPressed;
  final bool isDestructive;
  final IconData? icon;

  const AdaptiveContextMenuAction({
    required this.label,
    required this.onPressed,
    this.isDestructive = false,
    this.icon,
  });
}

/// Long-press context menu — CupertinoContextMenu (preview + actions) on iOS,
/// a PopupMenu shown at the tap position via GestureDetector on Android.
///
/// Example:
/// ```dart
/// AdaptiveContextMenu(
///   actions: [
///     AdaptiveContextMenuAction(label: 'Share', onPressed: share),
///     AdaptiveContextMenuAction(
///       label: 'Delete', isDestructive: true, onPressed: delete),
///   ],
///   child: ProductCard(product: product),
/// )
/// ```
class AdaptiveContextMenu extends StatelessWidget {
  final Widget child;
  final List<AdaptiveContextMenuAction> actions;

  const AdaptiveContextMenu({
    super.key,
    required this.child,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    if (AppPlatform.isCupertino) {
      return CupertinoContextMenu(
        actions: actions
            .map(
              (a) => CupertinoContextMenuAction(
                isDestructiveAction: a.isDestructive,
                trailingIcon: a.icon,
                onPressed: () {
                  Navigator.of(context, rootNavigator: true).pop();
                  a.onPressed();
                },
                child: Text(a.label),
              ),
            )
            .toList(),
        child: child,
      );
    }

    return _MaterialContextMenu(actions: actions, child: child);
  }
}

/// Android fallback: wrap [child] in a GestureDetector that opens a
/// PopupMenu at the long-press global position.
class _MaterialContextMenu extends StatelessWidget {
  final Widget child;
  final List<AdaptiveContextMenuAction> actions;

  const _MaterialContextMenu({
    required this.child,
    required this.actions,
  });

  void _showMenu(BuildContext context, Offset globalPosition) {
    final renderBox = context.findRenderObject() as RenderBox?;
    final overlay =
        Navigator.of(context).overlay!.context.findRenderObject() as RenderBox;
    final relativeOffset = renderBox != null
        ? renderBox.localToGlobal(Offset.zero, ancestor: overlay)
        : globalPosition;
    final size = renderBox?.size ?? Size.zero;

    showMenu<AdaptiveContextMenuAction>(
      context: context,
      position: RelativeRect.fromLTRB(
        relativeOffset.dx,
        relativeOffset.dy,
        overlay.size.width - relativeOffset.dx - size.width,
        overlay.size.height - relativeOffset.dy - size.height,
      ),
      items: actions
          .map(
            (a) => PopupMenuItem<AdaptiveContextMenuAction>(
              value: a,
              child: Row(
                children: [
                  if (a.icon != null) ...[
                    Icon(
                      a.icon,
                      size: 18,
                      color: a.isDestructive ? AppColors.danger : null,
                    ),
                    const SizedBox(width: 12),
                  ],
                  Text(
                    a.label,
                    style: TextStyle(
                      color: a.isDestructive ? AppColors.danger : null,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    ).then((selected) => selected?.onPressed());
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPressStart: (details) =>
          _showMenu(context, details.globalPosition),
      child: child,
    );
  }
}
