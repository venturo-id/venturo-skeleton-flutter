import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_bottom_nav.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_icons.dart';
import 'package:venturo_skeleton/app/modules/components_gallery/views/gallery_view.dart';
import 'package:venturo_skeleton/app/modules/home/controllers/home_controller.dart';
import 'package:venturo_skeleton/app/modules/products/views/products_view.dart';
import 'package:venturo_skeleton/app/modules/profile/views/profile_view.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  static const List<Widget> _tabs = [
    ProductsView(),
    GalleryView(),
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
            AdaptiveNavItem(icon: AdaptiveIcons.person, label: 'Profile'),
          ],
        ),
      ),
    );
  }
}
