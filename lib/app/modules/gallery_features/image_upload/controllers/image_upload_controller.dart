import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:venturo_skeleton/app/core/base/base_controller.dart';
import 'package:venturo_skeleton/app/global_widgets/feedback/app_snackbar.dart';

class ImageUploadController extends BaseController {
  final Rxn<String> imagePath = Rxn<String>();
  final RxBool dropHover = false.obs;

  final _picker = ImagePicker();

  Future<void> pickFromCamera() async {
    try {
      final file = await _picker.pickImage(source: ImageSource.camera);
      if (file != null) {
        imagePath.value = file.path;
        AppSnackbar.success('Image captured from camera');
      }
    } catch (_) {
      AppSnackbar.error('Failed to pick image');
    }
  }

  Future<void> pickFromGallery() async {
    try {
      final file = await _picker.pickImage(source: ImageSource.gallery);
      if (file != null) {
        imagePath.value = file.path;
        AppSnackbar.success('Image selected from gallery');
      }
    } catch (_) {
      AppSnackbar.error('Failed to pick image');
    }
  }

  void setDroppedFile(String path) {
    imagePath.value = path;
    AppSnackbar.success('Image dropped successfully');
  }

  void clear() {
    imagePath.value = null;
    dropHover.value = false;
  }
}
