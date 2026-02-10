import 'package:shared_preferences/shared_preferences.dart';

class UserStore {
  static String? id;
  static String? PHPSESSID;

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    id = prefs.getString('user_id');
    PHPSESSID = prefs.getString('PHPSESSID');
  }

  /// 判断是否登录
  static bool isLogged() {
    // return id?.isNotEmpty ?? false;
    return PHPSESSID?.isNotEmpty ?? false;
  }

  static String getPHPSESSID() {
    return PHPSESSID ?? "";
  }
  static Future<void> setPHPSESSID(String phpssid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('PHPSESSID', phpssid);
    PHPSESSID = phpssid;
  }
  static Future<void> removePHPSESSID() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('PHPSESSID');
    PHPSESSID = null;
  }

  static String getUserId() {
    // return id ?? "";
    return PHPSESSID ?? "";
  }

  static Future<void> setUserId(String userid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_id', userid);
    id = userid;
  }

  static Future<void> removeUserId() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_id');
    id = null;
  }

}