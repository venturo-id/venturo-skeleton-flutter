import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:venturo_skeleton/app/core/platform/app_platform.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/core/utils/debouncer.dart';
import 'package:venturo_skeleton/app/core/values/app_strings.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_icons.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_text_field.dart';

/// Native-looking search input. CupertinoSearchTextField on iOS, a rounded
/// Material field on Android. [onChanged] is debounced; [onSubmitted] fires
/// immediately on keyboard submit.
class SearchField extends StatefulWidget {
  final TextEditingController? controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onClear;
  final Duration debounce;
  final bool autofocus;

  const SearchField({
    super.key,
    this.controller,
    this.hint = AppStrings.search,
    this.onChanged,
    this.onSubmitted,
    this.onClear,
    this.debounce = const Duration(milliseconds: 400),
    this.autofocus = false,
  });

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  late final TextEditingController _controller;
  late final bool _ownsController;
  late final Debouncer _debouncer;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? TextEditingController();
    _debouncer = Debouncer(delay: widget.debounce);
    _controller.addListener(_onListenableChanged);
  }

  void _onListenableChanged() => setState(() {}); // toggle clear button

  void _handleChanged(String value) {
    _debouncer.run(() => widget.onChanged?.call(value));
  }

  void _clear() {
    _controller.clear();
    _debouncer.cancel();
    widget.onClear?.call();
    widget.onChanged?.call('');
  }

  @override
  void dispose() {
    _controller.removeListener(_onListenableChanged);
    _debouncer.dispose();
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (AppPlatform.isCupertino) {
      return CupertinoSearchTextField(
        controller: _controller,
        placeholder: widget.hint,
        autofocus: widget.autofocus,
        onChanged: _handleChanged,
        onSubmitted: widget.onSubmitted,
        onSuffixTap: _clear,
      );
    }

    return AdaptiveTextField(
      controller: _controller,
      hint: widget.hint,
      autofocus: widget.autofocus,
      textInputAction: TextInputAction.search,
      onChanged: _handleChanged,
      onSubmitted: widget.onSubmitted,
      prefix: Icon(AdaptiveIcons.search, size: AppSizes.iconSm),
      suffix: _controller.text.isEmpty
          ? null
          : GestureDetector(
              onTap: _clear,
              child: Icon(AdaptiveIcons.clear, size: AppSizes.iconSm),
            ),
    );
  }
}
