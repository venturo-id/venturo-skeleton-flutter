/// All route names live here as constants. Reference `Routes.home`, never a raw
/// `'/home'` string. Keep in sync with [AppPages].
abstract class Routes {
  Routes._();

  static const String splash = '/';
  static const String login = '/login';
  static const String home = '/home';
  static const String productDetail = '/product-detail';

  // ---- Feature gallery ----
  static const String featureGallery = '/feature-gallery';
  static const String componentsGallery = '/feature/components';
  static const String colorPalette = '/feature/color-palette';
  static const String dynamicFont = '/feature/dynamic-font';
  static const String i18n = '/feature/i18n';
  static const String socialAuth = '/feature/social-auth';
  static const String fieldValidation = '/feature/field-validation';
  static const String imageUpload = '/feature/image-upload';
  static const String multiFileUpload = '/feature/multi-file-upload';
  static const String mediaPlayer = '/feature/media-player';
  static const String selectSearch = '/feature/select-search';
  static const String loadmore = '/feature/loadmore';
  static const String webview = '/feature/webview';
  static const String security = '/feature/security';
  static const String imageCrop = '/feature/image-crop';
  static const String floatingActionButton = '/feature/floating-action-button';
  static const String swipeActions = '/feature/swipe-actions';
  static const String chart = '/feature/chart';
  static const String iconPicker = '/feature/icon-picker';
  static const String cachedImage = '/feature/cached-image';
  static const String qrCode = '/feature/qr-code';
}
