import 'package:get/get.dart';
import 'package:venturo_skeleton/app/modules/auth/login/bindings/login_binding.dart';
import 'package:venturo_skeleton/app/modules/auth/login/views/login_view.dart';
import 'package:venturo_skeleton/app/modules/components_gallery/bindings/gallery_binding.dart';
import 'package:venturo_skeleton/app/modules/components_gallery/views/gallery_view.dart';
import 'package:venturo_skeleton/app/modules/feature_gallery/bindings/feature_gallery_binding.dart';
import 'package:venturo_skeleton/app/modules/feature_gallery/views/feature_gallery_view.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/cached_image/bindings/cached_image_binding.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/cached_image/views/cached_image_view.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/chart/bindings/chart_binding.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/chart/views/chart_view.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/color_palette/bindings/color_palette_binding.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/color_palette/views/color_palette_view.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/dynamic_font/bindings/dynamic_font_binding.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/dynamic_font/views/dynamic_font_view.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/field_validation/bindings/field_validation_binding.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/field_validation/views/field_validation_view.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/floating_action_button/bindings/floating_action_button_binding.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/floating_action_button/views/floating_action_button_view.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/i18n/bindings/i18n_binding.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/i18n/views/i18n_view.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/icon_picker/bindings/icon_picker_binding.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/icon_picker/views/icon_picker_view.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/image_crop/bindings/image_crop_binding.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/image_crop/views/image_crop_view.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/image_upload/bindings/image_upload_binding.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/image_upload/views/image_upload_view.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/loadmore/bindings/loadmore_binding.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/loadmore/views/loadmore_view.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/media_player/bindings/media_player_binding.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/media_player/views/media_player_view.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/multi_file_upload/bindings/multi_file_upload_binding.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/multi_file_upload/views/multi_file_upload_view.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/qr_code/bindings/qr_code_binding.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/qr_code/views/qr_code_view.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/security/bindings/security_binding.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/security/views/security_view.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/select_search/bindings/select_search_binding.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/select_search/views/select_search_view.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/social_auth/bindings/social_auth_binding.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/social_auth/views/social_auth_view.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/swipe_actions/bindings/swipe_actions_binding.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/swipe_actions/views/swipe_actions_view.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/webview/bindings/webview_binding.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/webview/views/webview_view.dart';
import 'package:venturo_skeleton/app/modules/home/bindings/home_binding.dart';
import 'package:venturo_skeleton/app/modules/home/views/home_view.dart';
import 'package:venturo_skeleton/app/modules/product_detail/bindings/product_detail_binding.dart';
import 'package:venturo_skeleton/app/modules/product_detail/views/product_detail_view.dart';
import 'package:venturo_skeleton/app/modules/splash/bindings/splash_binding.dart';
import 'package:venturo_skeleton/app/modules/splash/views/splash_view.dart';
import 'package:venturo_skeleton/app/routes/app_routes.dart';

/// The route table. Every screen is a [GetPage] with its binding attached, so
/// dependencies are created lazily when the route is opened and disposed when
/// it's popped. Add new features here (see docs/ADD_FEATURE.md).
class AppPages {
  AppPages._();

  static const String initial = Routes.splash;

  static final List<GetPage<dynamic>> routes = [
    GetPage(
      name: Routes.splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: Routes.login,
      page: () => const LoginView(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: Routes.home,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: Routes.productDetail,
      page: () => const ProductDetailView(),
      binding: ProductDetailBinding(),
    ),

    // ---- Feature gallery ----
    GetPage(
      name: Routes.componentsGallery,
      page: () => const GalleryView(),
      binding: GalleryBinding(),
    ),
    GetPage(
      name: Routes.featureGallery,
      page: () => const FeatureGalleryView(),
      binding: FeatureGalleryBinding(),
    ),
    GetPage(
      name: Routes.colorPalette,
      page: () => const ColorPaletteView(),
      binding: ColorPaletteBinding(),
    ),
    GetPage(
      name: Routes.dynamicFont,
      page: () => const DynamicFontView(),
      binding: DynamicFontBinding(),
    ),
    GetPage(
      name: Routes.i18n,
      page: () => const I18nView(),
      binding: I18nBinding(),
    ),
    GetPage(
      name: Routes.socialAuth,
      page: () => const SocialAuthView(),
      binding: SocialAuthBinding(),
    ),
    GetPage(
      name: Routes.fieldValidation,
      page: () => const FieldValidationView(),
      binding: FieldValidationBinding(),
    ),
    GetPage(
      name: Routes.imageUpload,
      page: () => const ImageUploadView(),
      binding: ImageUploadBinding(),
    ),
    GetPage(
      name: Routes.multiFileUpload,
      page: () => const MultiFileUploadView(),
      binding: MultiFileUploadBinding(),
    ),
    GetPage(
      name: Routes.mediaPlayer,
      page: () => const MediaPlayerView(),
      binding: MediaPlayerBinding(),
    ),
    GetPage(
      name: Routes.selectSearch,
      page: () => const SelectSearchView(),
      binding: SelectSearchBinding(),
    ),
    GetPage(
      name: Routes.loadmore,
      page: () => const LoadmoreView(),
      binding: LoadmoreBinding(),
    ),
    GetPage(
      name: Routes.webview,
      page: () => const WebviewView(),
      binding: WebviewBinding(),
    ),
    GetPage(
      name: Routes.security,
      page: () => const SecurityView(),
      binding: SecurityBinding(),
    ),
    GetPage(
      name: Routes.imageCrop,
      page: () => const ImageCropView(),
      binding: ImageCropBinding(),
    ),
    GetPage(
      name: Routes.floatingActionButton,
      page: () => const FloatingActionButtonView(),
      binding: FloatingActionButtonBinding(),
    ),
    GetPage(
      name: Routes.swipeActions,
      page: () => const SwipeActionsView(),
      binding: SwipeActionsBinding(),
    ),
    GetPage(
      name: Routes.chart,
      page: () => const ChartView(),
      binding: ChartBinding(),
    ),
    GetPage(
      name: Routes.iconPicker,
      page: () => const IconPickerView(),
      binding: IconPickerBinding(),
    ),
    GetPage(
      name: Routes.cachedImage,
      page: () => const CachedImageView(),
      binding: CachedImageBinding(),
    ),
    GetPage(
      name: Routes.qrCode,
      page: () => const QrCodeView(),
      binding: QrCodeBinding(),
    ),
  ];
}
