import 'package:dio/dio.dart';
import 'package:gbk_codec/gbk_codec.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart';
import 'package:light_novel/utils/ToastUtil.dart';
import 'package:light_novel/utils/request.dart';

enum LoginDuration {
  one("0"),
  day("86400"), // 1 day
  month("2592000"); // 1 month
  // year("31536000"); // 1 year

  final String value;
  const LoginDuration(this.value);
}

class LoginService {
  /// 登录
  /// [username] 用户名
  /// [password] 密码
  /// [duration] 时长
  static Future<bool> login(String username, String password, LoginDuration duration) async {
    // TODO: implement login
    final res = await dioRequest.post("/login.php",query: {
      "do": "submit",
    }, params: FormData.fromMap({
      "username": username,
      "password": password,
      "usecookie": duration.value,
      "action": "login"
    }));

    String htmlString = gbk_bytes.decode(res.data);

    dom.Document doc = parse(htmlString);

    if (doc.querySelector("title")!.nodes[0].text == "登录成功") {
      print(doc.querySelector("title")!.nodes[0].text);
      return true;
    } else {
      final blockContent = doc.querySelector(".blockcontent");
      final errorMsg = blockContent?.nodes[1].text ?? "登录失败";
      ToastUtil.showText(errorMsg);
    }

    return false;
  }
}