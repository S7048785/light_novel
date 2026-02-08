import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // 1. 定义私有颜色常数
  static const Color _lightPrimary2 = Color(0xFFFFB7C5);
  static const Color _lightPrimary = Color(0xFFff8eaa);
  static const Color _lightSecondary = Color(0xFFBAE6FD);
  static const Color _lightBackground = Color(0xFFFDF2F8);
  static const Color _lightContainer = Colors.white;

  static const Color _darkPrimary = Color(0xFFE5989B);
  static const Color _darkSecondary = Color(0xFF334155);
  static const Color _darkBackground = Color(0xFF0F172A);
  static const Color _darkSurface = Color(0xFF1E293B);
  static const Color _darkContainer = _darkSecondary;

  // ffd9df
  // --- 浅色主题 ---
  static ThemeData get lightTheme {
    return ThemeData(
      fontFamily: "Poppins",
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: _lightPrimary).copyWith(
        primary: _lightPrimary,
        secondary: _lightSecondary,
        // 背景色
        surface: Color(0xfff8f7f6),
        primaryContainer: _lightPrimary2,
        // surface: _lightBackground,
        surfaceContainer: _lightBackground,
        onPrimary: Colors.white,

        onSecondary: Color(0xFF0369A1), // 深蓝文字适配浅蓝背景
      ),
      // 设置全局卡片圆角（符合您要求的扁平带圆角）
      // cardTheme: CardTheme(
      //   elevation: 2,
      //   shadowColor: _lightPrimary.withOpacity(0.2),
      //   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      // ),
      textTheme: TextTheme(
        // 默认文字样式
        bodyMedium: TextStyle(fontSize: 16, color: Colors.grey.shade700),
        bodyLarge: TextStyle(fontSize: 18, color: Colors.grey.shade700),
        titleSmall: TextStyle(fontSize: 14, color: Colors.grey.shade700),
        titleLarge: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        titleMedium: TextStyle(fontSize: 16, color: Colors.grey.shade700),
        labelMedium: TextStyle(fontSize: 14, color: Colors.grey.shade800),
        labelLarge: TextStyle(fontSize: 18, color: Colors.grey.shade800),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: Color(0xFF212529),
      ),
      // 底部导航栏样式
      navigationBarTheme: NavigationBarThemeData(),
      tabBarTheme: TabBarThemeData(
        indicatorColor: _lightPrimary,
        dividerColor: Colors.grey.shade100,
        unselectedLabelColor: Colors.grey.shade500,
      ),
    );
  }

  // --- 深色主题 ---
  static ThemeData get darkTheme {
    return ThemeData(
      fontFamily: "Poppins",
      useMaterial3: true,
      colorScheme:
          ColorScheme.fromSeed(
            brightness: Brightness.dark,
            seedColor: _darkPrimary,
          ).copyWith(
            primary: _darkPrimary,
            secondary: _darkSecondary,
            surface: _darkSurface,

            // surface: _darkBackground,
            surfaceContainer: _darkBackground,
          ),
      // textTheme: GoogleFonts.notoSansScTextTheme(ThemeData.dark().textTheme),
      // cardTheme: CardTheme(
      //   elevation: 0,
      //   color: _darkSurface,
      //   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      // ),
      textTheme: TextTheme(
        // 默认文字样式
        bodyMedium: TextStyle(fontSize: 16, ),
        titleLarge: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        titleMedium: TextStyle(fontSize: 16,),
        labelMedium: TextStyle(fontSize: 14, ),
        labelLarge: TextStyle(fontSize: 18)
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: Color(0xFF212529),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        // selectedItemColor: _darkPrimary,
        // unselectedItemColor: Color(0xFF64748B),
        // backgroundColor: _darkSurface,
        // selectedIconTheme: IconThemeData(color: _darkPrimary),
      ),
      tabBarTheme: TabBarThemeData(
        indicatorColor: Colors.red,

        // dividerColor: Colors.grey.shade900,
        unselectedLabelColor: Colors.grey.shade500,
      ),
    );
  }
}

extension CustomColorSchemeX on ColorScheme {
  Color? get smallBoxColor1 =>
      brightness == Brightness.light ? Colors.blue : Colors.red;

  Color? get bottomBarIconColor =>
      brightness == Brightness.light ? Colors.white : Color(0xffffdada);

  Color get backgroundContainerColor =>
      brightness == Brightness.light ? AppTheme._lightContainer : AppTheme._darkContainer;
}
