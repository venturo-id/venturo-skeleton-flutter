import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:venturo_skeleton/app/core/base/base_controller.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';
import 'package:venturo_skeleton/app/global_widgets/feedback/app_snackbar.dart';

class ImageCropController extends BaseController {
  final Rxn<String> sourcePath = Rxn<String>();
  final Rxn<String> croppedPath = Rxn<String>();

  final _picker = ImagePicker();

  Future<void> cropFromCamera() => pickAndCrop(source: ImageSource.camera);

  Future<void> cropFromGallery() => pickAndCrop(source: ImageSource.gallery);

  Future<void> pickAndCrop({required ImageSource source}) async {
    try {
      final xfile = await _picker.pickImage(source: source);
      if (xfile == null) return;

      sourcePath.value = xfile.path;
      croppedPath.value = null;

      final cropped = await ImageCropper().cropImage(
        sourcePath: xfile.path,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop',
            toolbarColor: AppColors.primary,
            toolbarWidgetColor: Colors.white,
            initAspectRatio: CropAspectRatioPreset.original,
            lockAspectRatio: false,
          ),
          IOSUiSettings(title: 'Crop'),
        ],
      );

      if (cropped != null) {
        croppedPath.value = cropped.path;
        AppSnackbar.success('Image cropped successfully');
      } else {
        sourcePath.value = null;
      }
    } catch (_) {
      AppSnackbar.error('Failed to pick or crop image');
      sourcePath.value = null;
      croppedPath.value = null;
    }
  }

  void clear() {
    sourcePath.value = null;
    croppedPath.value = null;
  }
}
