import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class UserInfo {
  String id;
  String username;

  UserInfo({
    required this.id,
    required this.username,
  });

  factory UserInfo.fromJson(Map<String, dynamic> json) => UserInfo(
    id: json['id'],
    username: json['username'],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'username': username,
  };
}

class UserStore {
  static UserInfo? userInfo;
  static String? PHPSESSID;

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('user');
    userInfo = userJson != null ? UserInfo.fromJson(jsonDecode(userJson)) : null;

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

  static Future<void> setUserInfo(String id, String username) async {
    final prefs = await SharedPreferences.getInstance();
    userInfo = UserInfo(id: id, username: username);
    await prefs.setString('user', jsonEncode(UserInfo(id: id, username: username).toJson()));
  }

  // 获取
  static UserInfo? getUserInfo() {
    return userInfo;
  }


}