import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../pages/frame/frame_page.dart';
import '../../pages/home/home_controller.dart';
import '../../pages/login/login_page.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final homeController = Get.find<HomeController>();
    try {
      await homeController.getData();
      Get.off(() => const FramePage());
    } catch (e) {
      Get.off(() => const LoginPage());
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
