import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/extensions/context_ext.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/core/utils/formatters.dart';
import 'package:venturo_skeleton/app/shared/models/select_option.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_action_sheet.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_dialog.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_scaffold.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_switch.dart';
import 'package:venturo_skeleton/app/global_widgets/bottom_sheets/confirm_sheet.dart';
import 'package:venturo_skeleton/app/global_widgets/bottom_sheets/selection_bottom_sheet.dart';
import 'package:venturo_skeleton/app/global_widgets/buttons/app_button.dart';
import 'package:venturo_skeleton/app/global_widgets/feedback/app_snackbar.dart';
import 'package:venturo_skeleton/app/global_widgets/inputs/app_text_field.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/app_card.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/app_chip.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/gap.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/section_header.dart';
import 'package:venturo_skeleton/app/global_widgets/pickers/date_picker.dart';
import 'package:venturo_skeleton/app/global_widgets/pickers/date_range_picker.dart';
import 'package:venturo_skeleton/app/global_widgets/states/empty_view.dart';
import 'package:venturo_skeleton/app/modules/components_gallery/controllers/gallery_controller.dart';

class GalleryView extends GetView<GalleryController> {
  const GalleryView({super.key});

  static const _cities = [
    'Jakarta',
    'Surabaya',
    'Bandung',
    'Medan',
    'Semarang',
    'Makassar',
    'Yogyakarta',
  ];
  static const _tags = [
    'Design',
    'Flutter',
    'GetX',
    'iOS',
    'Android',
    'Backend',
  ];

  @override
  Widget build(BuildContext context) {
    return AdaptiveScaffold(
      title: 'Components',
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.lg),
        children: [
          _platformSection(context),
          _buttonsSection(),
          _inputsSection(),
          _selectionSection(),
          _pickersSection(),
          _dialogsSection(),
          _feedbackSection(),
          _miscSection(),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- Platform
  Widget _platformSection(BuildContext context) {
    return _GallerySection(
      title: 'Native look (adaptive)',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Force the platform style at runtime to preview iOS on Android '
            '(and vice-versa). Watch the nav bars, switches and pickers change.',
            style: context.textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const Gap(AppSizes.md),
          Obx(() {
            final value = controller.platformOverride.value;
            return Wrap(
              spacing: AppSizes.sm,
              children: [
                AppChip(
                  label: 'System',
                  selected: value == null,
                  onTap: () => controller.setPlatformOverride(null),
                ),
                AppChip(
                  label: 'iOS',
                  selected: value == true,
                  onTap: () => controller.setPlatformOverride(true),
                ),
                AppChip(
                  label: 'Android',
                  selected: value == false,
                  onTap: () => controller.setPlatformOverride(false),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  // ----------------------------------------------------------------- Buttons
  Widget _buttonsSection() {
    return _GallerySection(
      title: 'Buttons',
      child: Column(
        children: [
          const AppButton(label: 'Primary', onPressed: _noop),
          const Gap(AppSizes.sm),
          const AppButton(
            label: 'Secondary',
            onPressed: _noop,
            variant: AppButtonVariant.secondary,
          ),
          const Gap(AppSizes.sm),
          const AppButton(
            label: 'Outline',
            onPressed: _noop,
            variant: AppButtonVariant.outline,
          ),
          const Gap(AppSizes.sm),
          Row(
            children: [
              const Expanded(
                child: AppButton(
                  label: 'Danger',
                  onPressed: _noop,
                  variant: AppButtonVariant.danger,
                ),
              ),
              const Gap(AppSizes.sm),
              Expanded(
                child: Obx(
                  () => AppButton(
                    label: 'Load 2s',
                    loading: controller.demoLoading.value,
                    onPressed: controller.runDemoLoading,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------ Inputs
  Widget _inputsSection() {
    return _GallerySection(
      title: 'Inputs',
      child: Column(
        children: const [
          AppTextField(label: 'Full name', hint: 'Jane Doe'),
          Gap(AppSizes.md),
          AppTextField(label: 'Password', hint: '••••••••', obscureText: true),
        ],
      ),
    );
  }

  // --------------------------------------------------------------- Selection
  Widget _selectionSection() {
    return _GallerySection(
      title: 'Selection bottom sheet (search)',
      child: Column(
        children: [
          AppButton(
            label: 'Single select — City',
            variant: AppButtonVariant.outline,
            onPressed: _pickCity,
          ),
          const Gap(AppSizes.xs),
          Obx(
            () => _ResultText(
              'Selected: ${controller.selectedCity.value ?? '—'}',
            ),
          ),
          const Gap(AppSizes.md),
          AppButton(
            label: 'Multi select — Tags',
            variant: AppButtonVariant.outline,
            onPressed: _pickTags,
          ),
          const Gap(AppSizes.xs),
          Obx(
            () => _ResultText(
              'Selected: ${controller.selectedTags.isEmpty ? '—' : controller.selectedTags.join(', ')}',
            ),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------------- Pickers
  Widget _pickersSection() {
    return _GallerySection(
      title: 'Date pickers',
      child: Column(
        children: [
          AppButton(
            label: 'Pick a date',
            variant: AppButtonVariant.outline,
            onPressed: _pickDate,
          ),
          const Gap(AppSizes.xs),
          Obx(
            () => _ResultText(
              controller.selectedDate.value == null
                  ? 'Date: —'
                  : 'Date: ${Formatters.date(controller.selectedDate.value!)}',
            ),
          ),
          const Gap(AppSizes.md),
          AppButton(
            label: 'Pick a date range',
            variant: AppButtonVariant.outline,
            onPressed: _pickRange,
          ),
          const Gap(AppSizes.xs),
          Obx(
            () => _ResultText(
              controller.selectedRange.value == null
                  ? 'Range: —'
                  : 'Range: ${Formatters.dateRange(controller.selectedRange.value!)}',
            ),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------- Dialogs/sheets
  Widget _dialogsSection() {
    return _GallerySection(
      title: 'Dialogs & action sheets',
      child: Column(
        children: [
          AppButton(
            label: 'Confirm dialog',
            variant: AppButtonVariant.outline,
            onPressed: () async {
              final ok = await AppDialog.confirm(
                title: 'Delete item?',
                message: 'This action cannot be undone.',
                confirmText: 'Delete',
                destructive: true,
              );
              AppSnackbar.info(ok ? 'Confirmed' : 'Cancelled');
            },
          ),
          const Gap(AppSizes.sm),
          AppButton(
            label: 'Action sheet',
            variant: AppButtonVariant.outline,
            onPressed: () => AppActionSheet.show(
              title: 'Choose an action',
              items: [
                AppActionSheetItem(
                  label: 'Share',
                  icon: Icons.share_outlined,
                  onTap: () => AppSnackbar.info('Share tapped'),
                ),
                AppActionSheetItem(
                  label: 'Delete',
                  icon: Icons.delete_outline,
                  destructive: true,
                  onTap: () => AppSnackbar.info('Delete tapped'),
                ),
              ],
            ),
          ),
          const Gap(AppSizes.sm),
          AppButton(
            label: 'Confirm sheet',
            variant: AppButtonVariant.outline,
            onPressed: () async {
              final ok = await ConfirmSheet.show(
                title: 'Confirm via sheet',
                message: 'A confirmation rendered as a bottom sheet.',
              );
              AppSnackbar.info(ok ? 'Confirmed' : 'Cancelled');
            },
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- Feedback
  Widget _feedbackSection() {
    return _GallerySection(
      title: 'Snackbars',
      child: Wrap(
        spacing: AppSizes.sm,
        runSpacing: AppSizes.sm,
        children: [
          AppButton(
            label: 'Success',
            expand: false,
            size: AppButtonSize.small,
            onPressed: () => AppSnackbar.success('Saved successfully'),
          ),
          AppButton(
            label: 'Error',
            expand: false,
            size: AppButtonSize.small,
            variant: AppButtonVariant.danger,
            onPressed: () => AppSnackbar.error('Something went wrong'),
          ),
          AppButton(
            label: 'Info',
            expand: false,
            size: AppButtonSize.small,
            variant: AppButtonVariant.secondary,
            onPressed: () => AppSnackbar.info('Heads up, an info message'),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------- Misc
  Widget _miscSection() {
    return _GallerySection(
      title: 'Switch, chips & states',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('Adaptive switch'),
              const Spacer(),
              Obx(
                () => AdaptiveSwitch(
                  value: controller.switchValue.value,
                  onChanged: controller.setSwitch,
                ),
              ),
            ],
          ),
          const Gap(AppSizes.md),
          Wrap(
            spacing: AppSizes.sm,
            children: const [
              AppChip(label: 'Default'),
              AppChip(label: 'Selected', selected: true),
            ],
          ),
          const Gap(AppSizes.md),
          SizedBox(
            height: 180,
            child: AppCard(
              padding: EdgeInsets.zero,
              child: EmptyView(
                title: 'Empty state',
                message: 'This is the reusable EmptyView placeholder.',
                actionLabel: 'Action',
                onAction: () => AppSnackbar.info('Empty action tapped'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------- Handlers
  Future<void> _pickCity() async {
    final result = await SelectionBottomSheet.single<String>(
      title: 'Select city',
      searchHint: 'Search cities',
      options: _cities.map((c) => SelectOption(value: c, label: c)).toList(),
      selected: controller.selectedCity.value,
    );
    if (result != null) controller.setCity(result);
  }

  Future<void> _pickTags() async {
    final result = await SelectionBottomSheet.multiple<String>(
      title: 'Select tags',
      options: _tags.map((t) => SelectOption(value: t, label: t)).toList(),
      selected: controller.selectedTags,
    );
    if (result != null) controller.setTags(result);
  }

  Future<void> _pickDate() async {
    final date = await AppDatePicker.show(
      initial: controller.selectedDate.value,
    );
    if (date != null) controller.setDate(date);
  }

  Future<void> _pickRange() async {
    final range = await AppDateRangePicker.show(
      initial: controller.selectedRange.value,
    );
    if (range != null) controller.setRange(range);
  }

  static void _noop() {}
}

class _GallerySection extends StatelessWidget {
  final String title;
  final Widget child;

  const _GallerySection({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title: title),
          const Gap(AppSizes.sm),
          AppCard(child: child),
        ],
      ),
    );
  }
}

class _ResultText extends StatelessWidget {
  final String text;
  const _ResultText(this.text);

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: context.textTheme.bodySmall?.copyWith(
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}
