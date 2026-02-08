
import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:light_novel/pages/frame/frame_page.dart';
import 'package:light_novel/stores/read_settings_store.dart';
import 'package:light_novel/theme/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final savedThemeMode = await AdaptiveTheme.getThemeMode();
  await ReadSettingsStore.init(); // 添加这行
  runApp(MyApp(savedThemeMode: savedThemeMode));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.savedThemeMode});

  final AdaptiveThemeMode? savedThemeMode;

  @override
  Widget build(BuildContext context) {
    return AdaptiveTheme(
      light: AppTheme.lightTheme,
      dark: AppTheme.darkTheme,
      initial: savedThemeMode ?? AdaptiveThemeMode.light,
      debugShowFloatingThemeButton: true,
      builder: (theme, darkTheme) => GetMaterialApp(
        title: 'LightNovel',
        theme: theme,
        darkTheme: darkTheme,
        home: const FramePage(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
