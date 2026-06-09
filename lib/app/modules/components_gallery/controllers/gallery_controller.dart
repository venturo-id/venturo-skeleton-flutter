import 'package:flutter/material.dart' show DateTimeRange;
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/platform/app_platform.dart';
import 'package:venturo_skeleton/app/shared/services/storage_service.dart';

class GalleryController extends GetxController {
  final StorageService _storage = Get.find();

  /// null = follow device, true = force iOS look, false = force Android look.
  final RxnBool platformOverride = RxnBool();

  // Live demo results.
  final RxnString selectedCity = RxnString();
  final RxList<String> selectedTags = <String>[].obs;
  final Rxn<DateTime> selectedDate = Rxn<DateTime>();
  final Rxn<DateTimeRange> selectedRange = Rxn<DateTimeRange>();
  final RxBool switchValue = false.obs;
  final RxBool demoLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    platformOverride.value = _storage.platformOverride;
  }

  /// Forces the adaptive layer to a platform at runtime and rebuilds the whole
  /// app so every widget re-evaluates AppPlatform.isCupertino.
  void setPlatformOverride(bool? value) {
    platformOverride.value = value;
    AppPlatform.override = value;
    _storage.savePlatformOverride(value);
    Get.forceAppUpdate();
  }

  void setCity(String? value) => selectedCity.value = value;
  void setTags(List<String> value) => selectedTags.assignAll(value);
  void setDate(DateTime? value) => selectedDate.value = value;
  void setRange(DateTimeRange? value) => selectedRange.value = value;
  void setSwitch(bool value) => switchValue.value = value;

  Future<void> runDemoLoading() async {
    demoLoading.value = true;
    await Future<void>.delayed(const Duration(seconds: 2));
    demoLoading.value = false;
  }
}
