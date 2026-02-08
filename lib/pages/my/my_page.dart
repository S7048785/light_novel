
import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:light_novel/theme/theme.dart';
import 'package:styled_widget/styled_widget.dart';

class MyPage extends StatelessWidget {
  const MyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return [ElevatedButton(
      onPressed: () {
        // Get.changeTheme(Get.isDarkMode? AppTheme.lightTheme : AppTheme.darkTheme);
        // 切换主题
        AdaptiveTheme.of(context).toggleThemeMode();
        // 获取当前主题模式 bool
        Get.isDarkMode;
      },
      child: const Text('Toggle Theme Mode'),
    ),
    ].toColumn();
  }
}
