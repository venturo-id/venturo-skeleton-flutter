import 'package:chewie/chewie.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/base/base_controller.dart';
import 'package:venturo_skeleton/app/global_widgets/feedback/app_snackbar.dart';
import 'package:video_player/video_player.dart';

class MediaPlayerController extends BaseController {
  final Rxn<VideoPlayerController> videoController = Rxn<VideoPlayerController>();
  final Rxn<ChewieController> chewieController = Rxn<ChewieController>();
  final RxString currentSource = ''.obs;

  static const _mp4Url =
      'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4';
  static const _hlsUrl = 'https://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8';

  Future<void> loadMp4() => _load(_mp4Url, 'MP4');

  Future<void> loadHls() => _load(_hlsUrl, 'HLS');

  Future<void> _load(String url, String label) async {
    setLoading();
    _disposeControllers();
    try {
      final vpc = VideoPlayerController.networkUrl(Uri.parse(url));
      await vpc.initialize();
      final chewie = ChewieController(
        videoPlayerController: vpc,
        autoPlay: false,
        looping: false,
        aspectRatio: vpc.value.aspectRatio,
      );
      videoController.value = vpc;
      chewieController.value = chewie;
      currentSource.value = label;
      setSuccess();
    } catch (e) {
      setError('Failed to load $label stream');
      AppSnackbar.error('Failed to load $label stream');
    }
  }

  void _disposeControllers() {
    chewieController.value?.dispose();
    chewieController.value = null;
    videoController.value?.dispose();
    videoController.value = null;
  }

  @override
  void onClose() {
    _disposeControllers();
    super.onClose();
  }
}
