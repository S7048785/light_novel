import 'package:dio/dio.dart';
import 'package:light_novel/stores/user_store.dart';

import '../constant/api-constant.dart';

class _DioRequest {
  /// dio请求对象
  final _dio = Dio();

  /// 配置基础地址和拦截器
  _DioRequest() {
    _dio.options
      ..baseUrl = HttpConstant.BASE_URL
      ..sendTimeout = Duration(seconds: HttpConstant.TIMEOUT)
      ..receiveTimeout = Duration(seconds: HttpConstant.TIMEOUT)
      ..connectTimeout = Duration(seconds: HttpConstant.TIMEOUT);

    _addInterceptors();
  }

  /// 添加拦截器
  void _addInterceptors() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        // 请求拦截器
        onRequest: (request, handler) {
          request.headers["User-Agent"] = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36';
          request.headers["Referer"] = "https://www.wenku8.net/";
          request.headers["Cookie"] = UserStore.getPHPSESSID();
          // String userId = UserStore.getUserId();
          // if (UserStore.getUserId().isNotEmpty) {
          //   request.headers["user_id"] = userId;
          // }
          print(request.headers["Cookie"]);
          print(
            "baseUrl: ${request.baseUrl}, url: ${request.path}, query: ${request.queryParameters}, body: ${request.data}, method: ${request.method}",
          );
          // 目前无逻辑 放行所有请求
          return handler.next(request);
        },
        // 响应拦截器
        onResponse: (response, handler) {
          // 响应正常放行 否则拒绝
          if (response.statusCode! >= 200 && response.statusCode! < 300) {
            response.headers["set-cookie"]?.forEach((cookie) {
              if (cookie.contains("PHPSESSID")) {
                UserStore.setPHPSESSID(cookie);
              } else if (cookie.contains("jieqiUserInfo")) {

                RegExp regExp = RegExp("jieqiUserId=(.*?),jieqiUserName=(.*?)");
                RegExpMatch? match = regExp.firstMatch(cookie);
                if (match != null) {
                  String userId = match.group(1)!;
                  String userName = match.group(2)!;
                  UserStore.setUserInfo(userId, userName);
                }
              }
            });
            return handler.next(response);
          }
          return handler.reject(
            DioException(requestOptions: response.requestOptions),
          );
        },
        // 错误拦截器
        onError: (error, handler) {
          // 拒绝 所有错误
          return handler.reject(error);
        },
      ),
    );
  }

  /// get请求
  /// @param url 请求地址
  /// @param queryParameters 请求参数
  Future<dynamic> get(String url, {Map<String, dynamic>? params}) async {
    return await (_dio.get(url, queryParameters: params, options: Options(
      responseType: ResponseType.bytes,
    ),));
  }

  /// post请求
  Future<dynamic> post(String url, {dynamic params, Map<String, dynamic>? query}) async {
    return await (_dio.post(url, data: params, queryParameters: query, options: Options(
      responseType: ResponseType.bytes,
    )));
  }

  /// put请求
  Future<dynamic> put(String url, {Map<String, dynamic>? params}) async {
    return await (_dio.put(url, data: params));
  }

  /// delete请求
  Future<dynamic> delete(String url, {Map<String, dynamic>? params}) async {
    return await (_dio.delete(url, data: params));
  }

  /// 异步处理返回结果
  /// @param task 异步任务处理响应
  // Future<dynamic> _handleResponse(Future<Response<dynamic>> task) async {
  //   /// 等待返回结果
  //   Response<dynamic> res = await task;
  //
  //   final data = res.data;
  //   print("res: ${data.toString()}");
  //   return dynamic(
  //     code: data[HttpConstant.RESULT_FIELD_CODE],
  //     data: data[HttpConstant.RESULT_FIELD_DATA],
  //     msg: data[HttpConstant.RESULT_FIELD_MSG],
  //   );
  // }
}

/// 单例对象
final dioRequest = _DioRequest();
