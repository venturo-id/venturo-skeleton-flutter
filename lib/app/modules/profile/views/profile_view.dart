import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/extensions/context_ext.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/core/values/app_strings.dart';
import 'package:venturo_skeleton/app/shared/models/select_option.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_dialog.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_icons.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_list_tile.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_scaffold.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_switch.dart';
import 'package:venturo_skeleton/app/global_widgets/bottom_sheets/selection_bottom_sheet.dart';
import 'package:venturo_skeleton/app/global_widgets/buttons/app_button.dart';
import 'package:venturo_skeleton/app/global_widgets/images/app_network_image.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/app_card.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/gap.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/section_header.dart';
import 'package:venturo_skeleton/app/modules/profile/controllers/profile_controller.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  Future<void> _pickTheme() async {
    final result = await SelectionBottomSheet.single<ThemeMode>(
      title: 'Appearance',
      searchable: false,
      selected: controller.themeMode.value,
      options: const [
        SelectOption(
          value: ThemeMode.system,
          label: 'System default',
          icon: Icons.brightness_auto_outlined,
        ),
        SelectOption(
          value: ThemeMode.light,
          label: 'Light',
          icon: Icons.light_mode_outlined,
        ),
        SelectOption(
          value: ThemeMode.dark,
          label: 'Dark',
          icon: Icons.dark_mode_outlined,
        ),
      ],
    );
    if (result != null) controller.setTheme(result);
  }

  Future<void> _confirmLogout() async {
    final ok = await AppDialog.confirm(
      title: AppStrings.logoutTitle,
      message: AppStrings.logoutMessage,
      confirmText: AppStrings.signOut,
      destructive: true,
    );
    if (ok) controller.performLogout();
  }

  @override
  Widget build(BuildContext context) {
    return AdaptiveScaffold(
      title: 'Profile',
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.lg),
        children: [
          _buildHeader(context),
          const Gap(AppSizes.xl),
          const SectionHeader(title: 'Preferences'),
          const Gap(AppSizes.sm),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                AdaptiveListTile(
                  leading: Icon(AdaptiveIcons.settings),
                  title: const Text('Appearance'),
                  trailing: Obx(
                    () => Text(
                      controller.themeLabel,
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  showChevron: true,
                  onTap: _pickTheme,
                ),
                const Divider(height: 1),
                AdaptiveListTile(
                  leading: const Icon(Icons.notifications_none_rounded),
                  title: const Text('Notifications'),
                  trailing: Obx(
                    () => AdaptiveSwitch(
                      value: controller.notificationsEnabled.value,
                      onChanged: controller.toggleNotifications,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Gap(AppSizes.xl),
          const SectionHeader(title: 'About'),
          const Gap(AppSizes.sm),
          AppCard(
            padding: EdgeInsets.zero,
            child: AdaptiveListTile(
              leading: const Icon(Icons.info_outline_rounded),
              title: const Text('About this app'),
              showChevron: true,
              onTap: () => AppDialog.alert(
                title: AppStrings.appName,
                message:
                    'A Flutter GetX MVC skeleton with an adaptive (native '
                    'Android/iOS) UI layer and a dummy API integration.',
              ),
            ),
          ),
          const Gap(AppSizes.xxxl),
          AppButton(
            label: AppStrings.signOut,
            icon: AdaptiveIcons.logout,
            variant: AppButtonVariant.danger,
            onPressed: _confirmLogout,
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Obx(() {
      final user = controller.user.value;
      return Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.radiusFull),
            child: (user?.image != null)
                ? AppNetworkImage(
                    url: user!.image!,
                    width: 64,
                    height: 64,
                    radius: AppSizes.radiusFull,
                  )
                : Container(
                    width: 64,
                    height: 64,
                    color: AppColors.primaryLight,
                    alignment: Alignment.center,
                    child: Text(
                      user?.initials ?? '?',
                      style: context.textTheme.titleLarge?.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
          ),
          const Gap(AppSizes.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.fullName ?? 'Guest',
                  style: context.textTheme.titleLarge,
                ),
                const Gap(AppSizes.xxs),
                Text(
                  user?.email ?? '—',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    });
  }
}
