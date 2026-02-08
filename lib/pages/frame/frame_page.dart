import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:light_novel/pages/frame/frame_controller.dart';
import 'package:light_novel/pages/my/my_page.dart';
import 'package:light_novel/theme/theme.dart';

import '../home/home_page.dart';
import '../shelf/shelf_page.dart';

class FramePage extends GetView<FrameController> {
  const FramePage({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(FrameController());
    return Scaffold(
      body: SafeArea(
        child: Obx(
          () => IndexedStack(
            index: controller.selectedIndex.value,
            children: [const HomePage(), const ShelfPage(), const MyPage()],
          ),
        ),
      ),
      bottomNavigationBar: Obx(
        () => NavigationBar(
          selectedIndex: controller.selectedIndex.value,
          onDestinationSelected: (index) => controller.changeIndex(index),

          destinations: [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              label: '首页',
            ),
            NavigationDestination(
              icon: Icon(Icons.date_range_outlined),
              label: '书架',
              selectedIcon: Icon(Icons.date_range),
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outlined),
              label: '我的',
              selectedIcon: Icon(Icons.person),
            ),
          ],
        ),
      ),
    );
  }
}
