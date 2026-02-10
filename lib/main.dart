
import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:light_novel/models/favorite_item.dart';
import 'package:light_novel/models/history_item.dart';
import 'package:light_novel/pages/frame/frame_page.dart';
import 'package:light_novel/pages/home/home_controller.dart';
import 'package:light_novel/pages/login/login_page.dart';
import 'package:light_novel/pages/splash/splash_page.dart';
import 'package:light_novel/services/hive_service.dart';
import 'package:light_novel/stores/read_settings_store.dart';
import 'package:light_novel/stores/user_store.dart';
import 'package:light_novel/theme/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final savedThemeMode = await AdaptiveTheme.getThemeMode();
  await _init();
  runApp(MyApp(savedThemeMode: savedThemeMode));
}

Future<void> _init() async {
  await Hive.initFlutter();
  Hive.registerAdapter(HistoryItemAdapter());
  Hive.registerAdapter(FavoriteItemAdapter());
  final hiveService = HiveService();
  await hiveService.init();
  Get.put(hiveService);
  await ReadSettingsStore.init();
  await UserStore.init();
  Get.put(HomeController());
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
        home: const SplashPage(),
        builder: BotToastInit(), //1.调用BotToastInit
        navigatorObservers: [BotToastNavigatorObserver()], //2.注册路由观察者
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
