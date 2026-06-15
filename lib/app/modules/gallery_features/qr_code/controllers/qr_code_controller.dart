import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:venturo_skeleton/app/core/base/base_controller.dart';
import 'package:venturo_skeleton/app/global_widgets/feedback/app_snackbar.dart';
import 'package:venturo_skeleton/app/shared/services/haptic_service.dart';

class QrCodeController extends BaseController {
  final HapticService _haptics = Get.find();

  final TextEditingController inputController = TextEditingController(
    text: 'https://venturo.io',
  );

  final RxString qrData = 'https://venturo.io'.obs;
  final Rxn<String> scannedValue = Rxn<String>();
  final RxBool isScanning = false.obs;

  void generate() {
    final value = inputController.text.trim();
    if (value.isEmpty) {
      AppSnackbar.warning('Enter some text or a URL first');
      return;
    }
    qrData.value = value;
    _haptics.selection();
  }

  void onDetect(BarcodeCapture capture) {
    final raw = capture.barcodes
        .map((b) => b.rawValue)
        .firstWhere((v) => v != null && v.isNotEmpty, orElse: () => null);
    if (raw == null) return;
    if (scannedValue.value == raw) return;
    scannedValue.value = raw;
    _haptics.success();
  }

  Future<void> copyScanned() async {
    final value = scannedValue.value;
    if (value == null) return;
    await Clipboard.setData(ClipboardData(text: value));
    AppSnackbar.info('Copied to clipboard');
  }

  void clearScanned() {
    scannedValue.value = null;
  }

  @override
  void onClose() {
    inputController.dispose();
    super.onClose();
  }
}
