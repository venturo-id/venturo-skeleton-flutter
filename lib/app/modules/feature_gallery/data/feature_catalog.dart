import 'package:flutter/material.dart';
import 'package:venturo_skeleton/app/modules/feature_gallery/models/feature_entry.dart';
import 'package:venturo_skeleton/app/routes/app_routes.dart';

/// The catalog of every feature shown on the Feature Gallery index. Keep this
/// list in sync with the routes registered in [AppPages].
class FeatureCatalog {
  FeatureCatalog._();

  static const List<FeatureEntry> entries = [
    FeatureEntry(
      title: 'UI Components',
      description: 'Buttons, inputs, pickers, dialogs, snackbars, and adaptive widgets.',
      icon: Icons.widgets_outlined,
      route: Routes.componentsGallery,
    ),
    FeatureEntry(
      title: 'Color palette',
      description: 'Switch between brand color presets at runtime.',
      icon: Icons.color_lens_outlined,
      route: Routes.colorPalette,
    ),
    FeatureEntry(
      title: 'Dynamic font',
      description: 'Pick a font family and adjust the global text scale.',
      icon: Icons.text_fields_outlined,
      route: Routes.dynamicFont,
    ),
    FeatureEntry(
      title: 'Multi-language',
      description: 'Live-switch between EN / ID / JA via GetX translations.',
      icon: Icons.translate_outlined,
      route: Routes.i18n,
    ),
    FeatureEntry(
      title: 'Social & biometric auth',
      description: 'Sign in with Google, Apple, and unlock with FaceID/Touch.',
      icon: Icons.fingerprint_outlined,
      route: Routes.socialAuth,
    ),
    FeatureEntry(
      title: 'Field validation',
      description: 'Form with email, password, phone, match-confirm rules.',
      icon: Icons.rule_outlined,
      route: Routes.fieldValidation,
    ),
    FeatureEntry(
      title: 'Image upload',
      description: 'Camera, gallery, and drag-drop the iOS screenshot popup.',
      icon: Icons.image_outlined,
      route: Routes.imageUpload,
    ),
    FeatureEntry(
      title: 'Multi-file upload',
      description: 'Pick many files at once with type filtering and preview.',
      icon: Icons.attach_file_outlined,
      route: Routes.multiFileUpload,
    ),
    FeatureEntry(
      title: 'Media player',
      description: 'Play MP4 and HLS streams via Chewie + video_player.',
      icon: Icons.play_circle_outline,
      route: Routes.mediaPlayer,
    ),
    FeatureEntry(
      title: 'Select search',
      description: 'Searchable dropdown with autofocus on the search field.',
      icon: Icons.search_outlined,
      route: Routes.selectSearch,
    ),
    FeatureEntry(
      title: 'Load more',
      description: 'Infinite scroll pagination with shimmer placeholders.',
      icon: Icons.expand_more_outlined,
      route: Routes.loadmore,
    ),
    FeatureEntry(
      title: 'Webview',
      description: 'Inline webview with progress bar and back-forward nav.',
      icon: Icons.public_outlined,
      route: Routes.webview,
    ),
    FeatureEntry(
      title: 'Security',
      description: 'Screen capture block, app lock, jailbreak/root check.',
      icon: Icons.security_outlined,
      route: Routes.security,
    ),
    FeatureEntry(
      title: 'Image crop',
      description: 'Crop and rotate user-selected images.',
      icon: Icons.crop_outlined,
      route: Routes.imageCrop,
    ),
    FeatureEntry(
      title: 'Floating action button',
      description: 'Plain, extended, and speed-dial multi-FAB.',
      icon: Icons.add_circle_outline,
      route: Routes.floatingActionButton,
    ),
    FeatureEntry(
      title: 'Swipe actions',
      description: 'Short swipe to delete, long swipe edits with haptic.',
      icon: Icons.swipe_outlined,
      route: Routes.swipeActions,
    ),
    FeatureEntry(
      title: 'Charts',
      description: 'Line, bar, and pie charts powered by fl_chart.',
      icon: Icons.bar_chart_outlined,
      route: Routes.chart,
    ),
    FeatureEntry(
      title: 'Icon picker',
      description: 'Grid of Material icons with search and recent.',
      icon: Icons.emoji_emotions_outlined,
      route: Routes.iconPicker,
    ),
    FeatureEntry(
      title: 'Cached image',
      description: 'Disk-cached network images with shimmer + error fallback.',
      icon: Icons.image_outlined,
      route: Routes.cachedImage,
    ),
    FeatureEntry(
      title: 'QR code',
      description: 'Generate QR codes and scan them with the camera.',
      icon: Icons.qr_code_2_outlined,
      route: Routes.qrCode,
    ),
  ];
}
