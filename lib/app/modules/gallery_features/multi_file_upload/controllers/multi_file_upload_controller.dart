import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/base/base_controller.dart';
import 'package:venturo_skeleton/app/global_widgets/feedback/app_snackbar.dart';

class PickedFileInfo {
  final String name;
  final String path;
  final int sizeBytes;
  final bool isImage;

  const PickedFileInfo({
    required this.name,
    required this.path,
    required this.sizeBytes,
    required this.isImage,
  });
}

class MultiFileUploadController extends BaseController {
  final RxList<PickedFileInfo> files = <PickedFileInfo>[].obs;
  final RxBool uploading = false.obs;

  static const _imageExtensions = {'jpg', 'jpeg', 'png', 'gif', 'webp', 'bmp'};

  Future<void> pickFiles() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.any,
      );
      if (result == null) return;
      final picked = result.files
          .where((f) => f.path != null)
          .map((f) {
            final ext = (f.extension ?? '').toLowerCase();
            return PickedFileInfo(
              name: f.name,
              path: f.path!,
              sizeBytes: f.size,
              isImage: _imageExtensions.contains(ext),
            );
          })
          .toList();
      files.assignAll(picked);
    } catch (_) {
      AppSnackbar.error('Failed to pick files');
    }
  }

  void removeFile(int index) {
    if (index >= 0 && index < files.length) {
      files.removeAt(index);
    }
  }

  Future<void> simulateUpload() async {
    if (files.isEmpty) return;
    uploading.value = true;
    await Future.delayed(const Duration(seconds: 2));
    uploading.value = false;
    AppSnackbar.success('${files.length} file(s) uploaded successfully');
    files.clear();
  }

  String fmtBytes(int b) {
    if (b < 1024) return '$b B';
    if (b < 1024 * 1024) return '${(b / 1024).toStringAsFixed(1)} KB';
    return '${(b / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
