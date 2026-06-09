import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_scaffold.dart';
import 'package:venturo_skeleton/app/global_widgets/buttons/app_button.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/app_card.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/gap.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/section_header.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/select_search/controllers/select_search_controller.dart';

class SelectSearchView extends GetView<SelectSearchController> {
  const SelectSearchView({super.key});

  static const _languages = [
    'Dart',
    'Flutter',
    'Kotlin',
    'Swift',
    'JavaScript',
    'TypeScript',
    'Python',
    'Go',
    'Rust',
    'Java',
    'C#',
    'C++',
    'Ruby',
    'PHP',
    'Scala',
    'Haskell',
    'Elixir',
    'R',
    'MATLAB',
    'Lua',
  ];

  @override
  Widget build(BuildContext context) {
    return AdaptiveScaffold(
      title: 'Select search',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionHeader(title: 'Bottom-sheet pickers'),
            const Gap(AppSizes.md),
            AppButton(
              label: 'Pick a country',
              onPressed: controller.pickCountry,
              variant: AppButtonVariant.outline,
            ),
            const Gap(AppSizes.sm),
            Obx(() {
              final country = controller.selectedCountry.value;
              if (country == null) return const SizedBox.shrink();
              return AppCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.lg,
                  vertical: AppSizes.md,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.public,
                      size: AppSizes.iconSm,
                      color: AppColors.primary,
                    ),
                    const Gap(AppSizes.sm),
                    Text(country),
                  ],
                ),
              );
            }),
            const Gap(AppSizes.lg),
            AppButton(
              label: 'Pick tech tags (multi)',
              onPressed: controller.pickTags,
              variant: AppButtonVariant.outline,
            ),
            const Gap(AppSizes.sm),
            Obx(() {
              final tags = controller.selectedTags;
              if (tags.isEmpty) return const SizedBox.shrink();
              return Wrap(
                spacing: AppSizes.sm,
                runSpacing: AppSizes.sm,
                children: tags
                    .map(
                      (t) => Chip(
                        label: Text(t),
                        backgroundColor: AppColors.primaryLight,
                        labelStyle: const TextStyle(color: AppColors.primary),
                        side: BorderSide.none,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.xs,
                        ),
                      ),
                    )
                    .toList(),
              );
            }),
            const Gap(AppSizes.xxxl),
            const SectionHeader(title: 'Inline autocomplete'),
            const Gap(AppSizes.xs),
            const Text(
              'Start typing a programming language name to see live suggestions.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const Gap(AppSizes.md),
            const _AutocompleteDemo(languages: _languages),
          ],
        ),
      ),
    );
  }
}

class _AutocompleteDemo extends StatefulWidget {
  final List<String> languages;

  const _AutocompleteDemo({required this.languages});

  @override
  State<_AutocompleteDemo> createState() => _AutocompleteDemoState();
}

class _AutocompleteDemoState extends State<_AutocompleteDemo> {
  String? _chosen;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Autocomplete<String>(
          optionsBuilder: (textEditingValue) {
            if (textEditingValue.text.isEmpty) return const [];
            final q = textEditingValue.text.toLowerCase();
            return widget.languages.where(
              (lang) => lang.toLowerCase().contains(q),
            );
          },
          onSelected: (value) => setState(() => _chosen = value),
          fieldViewBuilder: (context, fieldController, focusNode, onSubmitted) {
            return TextField(
              controller: fieldController,
              focusNode: focusNode,
              autofocus: false,
              decoration: InputDecoration(
                hintText: 'Type a language…',
                prefixIcon: const Icon(Icons.code, size: AppSizes.iconSm),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.md,
                  vertical: AppSizes.md,
                ),
              ),
              onEditingComplete: onSubmitted,
            );
          },
          optionsViewBuilder: (context, onSelected, options) {
            return Align(
              alignment: Alignment.topLeft,
              child: Material(
                elevation: 4,
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 200),
                  child: ListView.separated(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    itemCount: options.length,
                    separatorBuilder: (_, __) =>
                        const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final option = options.elementAt(index);
                      return InkWell(
                        onTap: () => onSelected(option),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.lg,
                            vertical: AppSizes.md,
                          ),
                          child: Text(option),
                        ),
                      );
                    },
                  ),
                ),
              ),
            );
          },
        ),
        if (_chosen != null) ...[
          const Gap(AppSizes.md),
          AppCard(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.lg,
              vertical: AppSizes.md,
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  size: AppSizes.iconSm,
                  color: AppColors.success,
                ),
                const Gap(AppSizes.sm),
                Text('Selected: $_chosen'),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
