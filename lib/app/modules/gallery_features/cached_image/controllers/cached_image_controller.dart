import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/painting.dart' show imageCache;
import 'package:flutter/services.dart';
import 'package:venturo_skeleton/app/core/base/base_controller.dart';
import 'package:venturo_skeleton/app/global_widgets/feedback/app_snackbar.dart';

class CachedImageController extends BaseController {
  static const List<String> sampleUrls = [
    'https://picsum.photos/id/1015/800/800',
    'https://picsum.photos/id/1025/800/800',
    'https://picsum.photos/id/1035/800/800',
    'https://picsum.photos/id/1045/800/800',
    'https://picsum.photos/id/1055/800/800',
    'https://picsum.photos/id/1065/800/800',
    'https://picsum.photos/id/1075/800/800',
    'https://picsum.photos/id/1080/800/800',
  ];

  /// Deliberately broken so the error placeholder renders.
  static const String brokenUrl =
      'https://picsum.photos/this-path-does-not-resolve.jpg';

  Future<void> clearCache() async {
    for (final url in sampleUrls) {
      await CachedNetworkImage.evictFromCache(url);
    }
    imageCache.clear();
    imageCache.clearLiveImages();
    AppSnackbar.success('Image cache cleared');
  }

  void copyUrl(String url) {
    Clipboard.setData(ClipboardData(text: url));
    AppSnackbar.info('URL copied');
  }
}
