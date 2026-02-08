import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:light_novel/pages/frame/frame_page.dart';
import 'package:light_novel/stores/user_store.dart';

import '../home/home_page.dart';

class LoginController extends GetxController {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final isLoading = false.obs;
  final isPasswordVisible = false.obs;

  String? emailError;
  String? passwordError;

  void forgetPassword() {
    // Get.to(() => ForgetPasswordPage());
  }

  /// 切换密码可见性
  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  /// 验证邮箱
  bool validateEmail(String email) {
    if (email.isEmpty) {
      emailError = '请输入邮箱';
      return false;
    }
    if (!GetUtils.isEmail(email)) {
      emailError = '请输入有效的邮箱地址';
      return false;
    }
    emailError = null;
    return true;
  }

  /// 验证密码
  bool validatePassword(String password) {
    if (password.isEmpty) {
      passwordError = '请输入密码';
      return false;
    }
    if (password.length < 6) {
      passwordError = '密码长度至少6位';
      return false;
    }
    passwordError = null;
    return true;
  }

  /// 登录
  Future<void> login() async {
    Get.offAll(() => const FramePage());
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (!validateEmail(email) || !validatePassword(password)) {
      update();
      return;
    }

    isLoading.value = true;

    try {
      // 模拟登录请求
      await Future.delayed(const Duration(seconds: 1));

      // 这里替换为实际的登录API调用
      // final response = await Request.post('/api/login', data: {
      //   'email': email,
      //   'password': password,
      // });

      // 模拟登录成功
      await UserStore.setUserId('user_123');

      isLoading.value = false;
      Get.back(result: true);
    } catch (e) {
      isLoading.value = false;
      Get.snackbar(
        '登录失败',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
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
