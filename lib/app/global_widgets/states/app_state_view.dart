import 'package:flutter/material.dart';
import 'package:venturo_skeleton/app/core/state/view_state.dart';
import 'package:venturo_skeleton/app/global_widgets/states/empty_view.dart';
import 'package:venturo_skeleton/app/global_widgets/states/error_view.dart';
import 'package:venturo_skeleton/app/global_widgets/states/loading_view.dart';

/// Switches UI based on a controller's [ViewStatus]. Wrap it in `Obx` in the
/// view so it reacts to status changes:
///
/// ```dart
/// Obx(() => AppStateView(
///   status: c.status.value,
///   errorMessage: c.errorMessage.value,
///   onRetry: c.load,
///   builder: () => YourContent(),
/// ))
/// ```
class AppStateView extends StatelessWidget {
  final ViewStatus status;
  final Widget Function() builder;
  final String? errorMessage;
  final VoidCallback? onRetry;

  /// Optional overrides for the default placeholders.
  final Widget? loadingWidget;
  final Widget? emptyWidget;
  final String? emptyTitle;
  final String? emptyMessage;

  const AppStateView({
    super.key,
    required this.status,
    required this.builder,
    this.errorMessage,
    this.onRetry,
    this.loadingWidget,
    this.emptyWidget,
    this.emptyTitle,
    this.emptyMessage,
  });

  @override
  Widget build(BuildContext context) {
    return switch (status) {
      ViewStatus.loading => loadingWidget ?? const LoadingView(),
      ViewStatus.error => ErrorView(message: errorMessage, onRetry: onRetry),
      ViewStatus.empty =>
        emptyWidget ??
            EmptyView(
              title: emptyTitle ?? 'Nothing here yet',
              message: emptyMessage,
            ),
      ViewStatus.idle || ViewStatus.success => builder(),
    };
  }
}
