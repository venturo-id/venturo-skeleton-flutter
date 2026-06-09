import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_bottom_nav.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_icons.dart';
import 'package:venturo_skeleton/app/modules/components_gallery/views/gallery_view.dart';
import 'package:venturo_skeleton/app/modules/feature_gallery/bindings/feature_gallery_binding.dart';
import 'package:venturo_skeleton/app/modules/feature_gallery/views/feature_gallery_view.dart';
import 'package:venturo_skeleton/app/modules/home/controllers/home_controller.dart';
import 'package:venturo_skeleton/app/modules/products/views/products_view.dart';
import 'package:venturo_skeleton/app/modules/profile/views/profile_view.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  static const List<Widget> _tabs = [
    ProductsView(),
    GalleryView(),
    _FeatureGalleryTab(),
    ProfileView(),
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        body: IndexedStack(index: controller.tabIndex.value, children: _tabs),
        bottomNavigationBar: AdaptiveBottomNav(
          currentIndex: controller.tabIndex.value,
          onTap: controller.changeTab,
          items: [
            AdaptiveNavItem(icon: AdaptiveIcons.bag, label: 'Products'),
            AdaptiveNavItem(icon: AdaptiveIcons.grid, label: 'Components'),
            const AdaptiveNavItem(
              icon: Icons.auto_awesome_outlined,
              label: 'Features',
            ),
            AdaptiveNavItem(icon: AdaptiveIcons.person, label: 'Profile'),
          ],
        ),
      ),
    );
  }
}

/// Wraps [FeatureGalleryView] so its binding runs when the tab is selected —
/// without this, `Get.find<FeatureGalleryController>` would fail because the
/// home route binding doesn't include it.
class _FeatureGalleryTab extends StatefulWidget {
  const _FeatureGalleryTab();

  @override
  State<_FeatureGalleryTab> createState() => _FeatureGalleryTabState();
}

class _FeatureGalleryTabState extends State<_FeatureGalleryTab> {
  @override
  void initState() {
    super.initState();
    FeatureGalleryBinding().dependencies();
  }

  @override
  Widget build(BuildContext context) => const FeatureGalleryView();
}
