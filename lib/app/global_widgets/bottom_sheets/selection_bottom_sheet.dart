import 'package:flutter/material.dart';
import 'package:venturo_skeleton/app/core/extensions/context_ext.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/core/values/app_strings.dart';
import 'package:venturo_skeleton/app/shared/models/select_option.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_icons.dart';
import 'package:venturo_skeleton/app/global_widgets/bottom_sheets/app_bottom_sheet.dart';
import 'package:venturo_skeleton/app/global_widgets/buttons/app_button.dart';
import 'package:venturo_skeleton/app/global_widgets/images/app_network_image.dart';
import 'package:venturo_skeleton/app/global_widgets/inputs/search_field.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/gap.dart';

/// Reusable single- and multi-select bottom sheets with optional search.
///
/// ```dart
/// // Single select (returns the chosen value or null):
/// final city = await SelectionBottomSheet.single<String>(
///   title: 'City',
///   options: cities.map((c) => SelectOption(value: c, label: c)).toList(),
///   selected: current,
/// );
///
/// // Multi select (returns the list or null if cancelled):
/// final tags = await SelectionBottomSheet.multiple<int>(
///   title: 'Tags',
///   options: tagOptions,
///   selected: selectedTagIds,
/// );
/// ```
class SelectionBottomSheet {
  SelectionBottomSheet._();

  static Future<T?> single<T>({
    required String title,
    required List<SelectOption<T>> options,
    T? selected,
    bool searchable = true,
    String? searchHint,
  }) {
    return AppBottomSheet.show<T>(
      title: title,
      contentPadding: EdgeInsets.zero,
      child: _SelectionBody<T>(
        options: options,
        initialSelection: selected == null ? <T>[] : <T>[selected],
        multiple: false,
        searchable: searchable,
        searchHint: searchHint,
      ),
    );
  }

  static Future<List<T>?> multiple<T>({
    required String title,
    required List<SelectOption<T>> options,
    List<T>? selected,
    bool searchable = true,
    bool showSelectAll = true,
    String confirmText = AppStrings.apply,
    String? searchHint,
  }) {
    return AppBottomSheet.show<List<T>>(
      title: title,
      contentPadding: EdgeInsets.zero,
      child: _SelectionBody<T>(
        options: options,
        initialSelection: selected ?? <T>[],
        multiple: true,
        searchable: searchable,
        showSelectAll: showSelectAll,
        confirmText: confirmText,
        searchHint: searchHint,
      ),
    );
  }
}

class _SelectionBody<T> extends StatefulWidget {
  final List<SelectOption<T>> options;
  final List<T> initialSelection;
  final bool multiple;
  final bool searchable;
  final bool showSelectAll;
  final String confirmText;
  final String? searchHint;

  const _SelectionBody({
    required this.options,
    required this.initialSelection,
    required this.multiple,
    required this.searchable,
    this.showSelectAll = true,
    this.confirmText = AppStrings.apply,
    this.searchHint,
  });

  @override
  State<_SelectionBody<T>> createState() => _SelectionBodyState<T>();
}

class _SelectionBodyState<T> extends State<_SelectionBody<T>> {
  late final Set<T> _selected = {...widget.initialSelection};
  String _query = '';

  List<SelectOption<T>> get _filtered {
    if (_query.isEmpty) return widget.options;
    final q = _query.toLowerCase();
    return widget.options
        .where(
          (o) =>
              o.label.toLowerCase().contains(q) ||
              (o.subtitle?.toLowerCase().contains(q) ?? false),
        )
        .toList();
  }

  void _onTapOption(SelectOption<T> option) {
    if (!option.enabled) return;
    if (widget.multiple) {
      setState(() {
        if (_selected.contains(option.value)) {
          _selected.remove(option.value);
        } else {
          _selected.add(option.value);
        }
      });
    } else {
      Navigator.of(context).pop(option.value);
    }
  }

  void _toggleSelectAll() {
    setState(() {
      final allValues = widget.options.map((o) => o.value).toSet();
      if (_selected.containsAll(allValues)) {
        _selected.clear();
      } else {
        _selected.addAll(allValues);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.searchable)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSizes.lg,
              0,
              AppSizes.lg,
              AppSizes.md,
            ),
            child: SearchField(
              hint: widget.searchHint ?? AppStrings.search,
              debounce: const Duration(milliseconds: 150),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
        Flexible(
          child: filtered.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSizes.xxxl),
                  child: Text('No results'),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final option = filtered[index];
                    return _OptionTile<T>(
                      option: option,
                      selected: _selected.contains(option.value),
                      multiple: widget.multiple,
                      onTap: () => _onTapOption(option),
                    );
                  },
                ),
        ),
        if (widget.multiple) _buildFooter(context),
      ],
    );
  }

  Widget _buildFooter(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.lg,
          AppSizes.md,
          AppSizes.lg,
          AppSizes.lg,
        ),
        child: Row(
          children: [
            if (widget.showSelectAll)
              AppButton(
                label: AppStrings.selectAll,
                onPressed: _toggleSelectAll,
                variant: AppButtonVariant.text,
                expand: false,
              ),
            const Spacer(),
            AppButton(
              label: '${widget.confirmText} (${_selected.length})',
              onPressed: () => Navigator.of(context).pop(_selected.toList()),
              expand: false,
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionTile<T> extends StatelessWidget {
  final SelectOption<T> option;
  final bool selected;
  final bool multiple;
  final VoidCallback onTap;

  const _OptionTile({
    required this.option,
    required this.selected,
    required this.multiple,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: option.enabled ? onTap : null,
      child: Opacity(
        opacity: option.enabled ? 1 : 0.4,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.lg,
            vertical: AppSizes.md,
          ),
          child: Row(
            children: [
              if (option.imageUrl != null) ...[
                AppNetworkImage(
                  url: option.imageUrl!,
                  width: 36,
                  height: 36,
                  radius: AppSizes.radiusSm,
                ),
                const Gap(AppSizes.md),
              ] else if (option.icon != null) ...[
                Icon(option.icon, size: AppSizes.iconMd),
                const Gap(AppSizes.md),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(option.label, style: context.textTheme.bodyLarge),
                    if (option.subtitle != null)
                      Text(
                        option.subtitle!,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              const Gap(AppSizes.md),
              _buildIndicator(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIndicator() {
    if (multiple) {
      return Icon(
        selected ? Icons.check_box_rounded : Icons.check_box_outline_blank,
        color: selected ? AppColors.primary : AppColors.textTertiary,
      );
    }
    return selected
        ? Icon(AdaptiveIcons.check, color: AppColors.primary)
        : const SizedBox(width: AppSizes.iconMd);
  }
}
