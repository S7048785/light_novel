import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:light_novel/pages/frame/frame_page.dart';
import 'package:light_novel/services/login_service.dart';
import 'package:light_novel/stores/user_store.dart';
import 'package:light_novel/utils/ToastUtil.dart';

import '../home/home_controller.dart';
import '../home/home_page.dart';

class LoginController extends GetxController {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final isLoading = false.obs;
  final isPasswordVisible = false.obs;
  var isLogin = false;

  String? emailError;
  String? passwordError;

  void forgetPassword() {
    // Get.to(() => ForgetPasswordPage());
  }

  /// 切换密码可见性
  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  /// 登录
  Future<void> login() async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      ToastUtil.showText('请填写正确的用户名和密码');
      return;
    }

    isLoading.value = true;

    try {

      bool isTrue = await LoginService.login(email, password, LoginDuration.one);
      if (isTrue) {
        isLogin = true;
        final homeController = Get.find<HomeController>();
        await homeController.getData();
        Get.offAll(() => FramePage());
      }
      else {
        print('登录失败');
      }
      isLoading.value = false;
    } catch (e) {
      print(e.toString());
      isLoading.value = false;

    }
  }

  /// 跳转注册
  void toRegister() {
    // Get.to(() => RegisterPage());
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
