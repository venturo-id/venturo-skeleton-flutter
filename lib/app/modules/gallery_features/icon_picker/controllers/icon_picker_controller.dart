import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/base/base_controller.dart';
import 'package:venturo_skeleton/app/global_widgets/feedback/app_snackbar.dart';

class IconEntry {
  final String name;
  final IconData icon;

  const IconEntry(this.name, this.icon);
}

class IconPickerController extends BaseController {
  static const _all = [
    IconEntry('home', Icons.home_outlined),
    IconEntry('search', Icons.search),
    IconEntry('person', Icons.person_outline),
    IconEntry('settings', Icons.settings_outlined),
    IconEntry('star', Icons.star_outline),
    IconEntry('heart', Icons.favorite_outline),
    IconEntry('bookmark', Icons.bookmark_outline),
    IconEntry('share', Icons.share_outlined),
    IconEntry('delete', Icons.delete_outline),
    IconEntry('edit', Icons.edit_outlined),
    IconEntry('add', Icons.add_circle_outline),
    IconEntry('close', Icons.close),
    IconEntry('check', Icons.check_circle_outline),
    IconEntry('info', Icons.info_outline),
    IconEntry('warning', Icons.warning_amber_outlined),
    IconEntry('error', Icons.error_outline),
    IconEntry('lock', Icons.lock_outline),
    IconEntry('unlock', Icons.lock_open_outlined),
    IconEntry('visibility', Icons.visibility_outlined),
    IconEntry('camera', Icons.camera_alt_outlined),
    IconEntry('image', Icons.image_outlined),
    IconEntry('video', Icons.videocam_outlined),
    IconEntry('music', Icons.music_note_outlined),
    IconEntry('mic', Icons.mic_none_outlined),
    IconEntry('phone', Icons.phone_outlined),
    IconEntry('message', Icons.message_outlined),
    IconEntry('email', Icons.email_outlined),
    IconEntry('notification', Icons.notifications_outlined),
    IconEntry('calendar', Icons.calendar_today_outlined),
    IconEntry('clock', Icons.access_time_outlined),
    IconEntry('location', Icons.location_on_outlined),
    IconEntry('map', Icons.map_outlined),
    IconEntry('navigation', Icons.navigation_outlined),
    IconEntry('cloud', Icons.cloud_outlined),
    IconEntry('download', Icons.download_outlined),
    IconEntry('upload', Icons.upload_outlined),
    IconEntry('refresh', Icons.refresh),
    IconEntry('sync', Icons.sync_outlined),
    IconEntry('wifi', Icons.wifi_outlined),
    IconEntry('bluetooth', Icons.bluetooth_outlined),
    IconEntry('battery', Icons.battery_full_outlined),
    IconEntry('brightness', Icons.brightness_medium_outlined),
    IconEntry('palette', Icons.palette_outlined),
    IconEntry('brush', Icons.brush_outlined),
    IconEntry('layers', Icons.layers_outlined),
    IconEntry('filter', Icons.filter_list_outlined),
    IconEntry('sort', Icons.sort_outlined),
    IconEntry('grid', Icons.grid_view_outlined),
    IconEntry('list', Icons.list_outlined),
    IconEntry('chart', Icons.bar_chart_outlined),
    IconEntry('pie', Icons.pie_chart_outline),
    IconEntry('trending', Icons.trending_up_outlined),
    IconEntry('wallet', Icons.account_balance_wallet_outlined),
    IconEntry('card', Icons.credit_card_outlined),
    IconEntry('shopping', Icons.shopping_cart_outlined),
    IconEntry('bag', Icons.shopping_bag_outlined),
    IconEntry('store', Icons.store_outlined),
    IconEntry('tag', Icons.label_outline),
    IconEntry('flag', Icons.flag_outlined),
    IconEntry('globe', Icons.public_outlined),
    IconEntry('language', Icons.language_outlined),
    IconEntry('code', Icons.code_outlined),
    IconEntry('terminal', Icons.terminal_outlined),
    IconEntry('api', Icons.api_outlined),
    IconEntry('link', Icons.link_outlined),
    IconEntry('attach', Icons.attach_file_outlined),
    IconEntry('folder', Icons.folder_outlined),
    IconEntry('file', Icons.insert_drive_file_outlined),
    IconEntry('print', Icons.print_outlined),
    IconEntry('help', Icons.help_outline),
    IconEntry('support', Icons.support_agent_outlined),
    IconEntry('dashboard', Icons.dashboard_outlined),
    IconEntry('analytics', Icons.analytics_outlined),
    IconEntry('group', Icons.group_outlined),
    IconEntry('verified', Icons.verified_outlined),
    IconEntry('security', Icons.security_outlined),
    IconEntry('vpn', Icons.vpn_key_outlined),
    IconEntry('key', Icons.key_outlined),
    IconEntry('qr', Icons.qr_code_outlined),
    IconEntry('scanner', Icons.document_scanner_outlined),
  ];

  final RxString query = ''.obs;
  final Rxn<IconData> selected = Rxn<IconData>();
  final RxnString selectedName = RxnString();
  final TextEditingController searchController = TextEditingController();

  List<IconEntry> get filtered {
    final q = query.value.toLowerCase();
    if (q.isEmpty) return _all;
    return _all.where((e) => e.name.contains(q)).toList();
  }

  void selectIcon(IconEntry entry) {
    selected.value = entry.icon;
    selectedName.value = entry.name;
    AppSnackbar.success('Selected: ${entry.name}');
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
