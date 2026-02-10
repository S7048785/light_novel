import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ToastUtil {
  static void showText(String text) {
    final theme = Get.theme;
    // 自定义的文本Toast
    BotToast.showCustomText(
      // 仅显示1条
      onlyOne: true,
      duration: Duration(seconds: 2),
      // 生成需要显示的Widget的函数
      toastBuilder: (CancelFunc cancelFunc) => Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(12.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: Offset(0, 5),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Text(
          text,
          style: TextStyle(color: theme.colorScheme.scrim),
        ),
      ),
    );
  }
}
