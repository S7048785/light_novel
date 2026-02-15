import 'package:shared_preferences/shared_preferences.dart';


class UserStore {
  static SharedPreferences? _prefs;
  /// 初始化
  static Future<void> _init() async {
    if (_prefs != null) return;
    _prefs = await SharedPreferences.getInstance();
  }

  /// 获取用户名和密码
  static Future<(String, String)> getUserInfo() async {
    await _init();
    return (_prefs!.getString('username') ?? "", _prefs!.getString('password') ?? "");
  }
  /// 保存用户名和密码
  static Future<void> saveUserInfo(String username, String password) async {
    await _init();
    await _prefs!.setString('username', username);
    await _prefs!.setString('password', password);
  }
}