import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:light_novel/pages/login/login_controller.dart';
import 'package:styled_widget/styled_widget.dart';

import '../../services/login_service.dart';

class LoginPage extends GetView<LoginController> {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final LoginController controller = Get.put(LoginController());

    return Scaffold(
      body: SafeArea(
        child:
            [
                  _buildHeader(context),
                  const Gap(16),
                  _buildForm(),
                  const Gap(28),
                  Text.rich(
                    TextSpan(
                      text: "还没有账号?",
                      style: TextStyle(),
                      children: [
                        TextSpan(
                          text: "  立即注册",
                          style: TextStyle(
                            color: Color(0xfff42559),
                            fontWeight: FontWeight.bold,
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = controller.toRegister,
                        ),
                      ],
                    ),
                  ),
                ]
                .toColumn(mainAxisAlignment: MainAxisAlignment.center)
                .padding(horizontal: 16, bottom: 24),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return [
      Text("欢迎回来", style: Theme.of(context).textTheme.titleLarge),
      Gap(8),
      Text("开启你的轻小说之旅", style: Theme.of(context).textTheme.titleMedium),
    ].toColumn();
  }

  Widget _buildForm() {
    return [
      [
        Text("邮箱/用户名"),
        const Gap(8),
        TextField(
          controller: controller.emailController,
          decoration: InputDecoration(
            prefixIcon: Icon(Icons.person, color: Colors.grey.shade600),
            hintText: "请输入邮箱或用户名",
            hintStyle: TextStyle(color: Colors.grey.shade600),
            // 启用时的边框
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Color(0x9d8eb9f5), width: 1),
              borderRadius: BorderRadius.circular(20),
            ),
            border: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.red, width: 1),
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
        ),
      ].toColumn(crossAxisAlignment: CrossAxisAlignment.start),
      const Gap(32),
      [
        Text("密码"),
        const Gap(8),
        Obx(
          () => TextField(
            controller: controller.passwordController,
            decoration: InputDecoration(
              suffixIcon: IconButton(
                icon: Icon(
                  color: Colors.grey.shade600,
                  controller.isPasswordVisible.value
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: controller.togglePasswordVisibility,
              ),
              prefixIcon: Icon(Icons.lock, color: Colors.grey.shade600),
              hintText: "请输入密码",
              hintStyle: TextStyle(color: Colors.grey.shade600),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Color(0x9d8eb9f5), width: 1),
                borderRadius: BorderRadius.circular(20),
              ),
              border: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.red, width: 1),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            keyboardType: TextInputType.visiblePassword,
            obscureText: !controller.isPasswordVisible.value,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => controller.login(),
          ),
        ),
      ].toColumn(crossAxisAlignment: CrossAxisAlignment.start),
      const Gap(24),
      Obx(
        () => [
          DropdownButton<LoginDuration>(
            value: controller.loginDuration.value,
            hint: const Text('请选择一个选项'),
            // 当 selectedValue 为 null 时显示
            onChanged: (LoginDuration? newValue) {
              controller.loginDuration.value = newValue!;
            },
            borderRadius: BorderRadius.circular(20),
            underline: SizedBox(),
            padding: const .symmetric(horizontal: 16),
            menuWidth: 120,
            items: [
              DropdownMenuItem<LoginDuration>(value: LoginDuration.one, child: Text('选项1')),
              DropdownMenuItem<LoginDuration>(value: LoginDuration.day, child: Text('选项2')),
              DropdownMenuItem<LoginDuration>(value: LoginDuration.month, child: Text('选项3').decorated(color: Colors.red, borderRadius: BorderRadius.circular(20))),
            ],
          ).decorated(color: Colors.white, borderRadius: BorderRadius.circular(20)),
          [
            Checkbox(
              value: controller.isRememberPassword.value,
              onChanged: (value) {},
            ),
            Text("记住密码", style: TextStyle(color: Colors.blue)),
          ].toRow().gestures(onTap: () => controller.rememberPassword()),
        ].toRow(mainAxisAlignment: MainAxisAlignment.spaceBetween),
      ),
      const Gap(24),
      Obx(
        () =>
            ElevatedButton(
                  onPressed: controller.isLoading.value
                      ? null
                      : controller.login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xfff42559),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: controller.isLoading.value
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text(
                          '登录',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                )
                .constrained(width: double.infinity, height: 60)
                .decorated(
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: Color(0x4df42559),
                      blurRadius: 15,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
      ),
    ].toColumn().padding(horizontal: 16);
  }
}
