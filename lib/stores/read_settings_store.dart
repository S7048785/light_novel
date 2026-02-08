import 'package:shared_preferences/shared_preferences.dart';
import '../pages/read/read_controller.dart';

/// 阅读设置持久化存储
class ReadSettingsStore {
  static const String _keyFontSize = 'read_font_size';
  static const String _keyLineHeight = 'read_line_height';
  static const String _keyPageMode = 'read_page_mode';

  static SharedPreferences? _prefs;

  /// 初始化
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// 确保已初始化
  static Future<void> _ensureInitialized() async {
    if (_prefs == null) {
      await init();
    }
  }

  /// 保存字体大小
  static Future<void> saveFontSize(int size) async {
    await _ensureInitialized();
    await _prefs!.setInt(_keyFontSize, size);
  }

  /// 保存行距
  static Future<void> saveLineHeight(double height) async {
    await _ensureInitialized();
    await _prefs!.setDouble(_keyLineHeight, height);
  }

  /// 保存翻页模式
  static Future<void> savePageMode(PageMode mode) async {
    await _ensureInitialized();
    await _prefs!.setInt(_keyPageMode, mode.index);
  }

  /// 加载所有设置
  static Future<({int fontSize, double lineHeight, PageMode pageMode})> loadAllSettings() async {
    await _ensureInitialized();
    return (
      fontSize: _prefs?.getInt(_keyFontSize) ?? 18,
      lineHeight: _prefs?.getDouble(_keyLineHeight) ?? 1.8,
      pageMode: PageMode.values[_prefs?.getInt(_keyPageMode) ?? 0],
    );
  }
}
