import 'dart:async';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:path_provider/path_provider.dart';

import '../constant/api-constant.dart';

class _DioRequest {
  /// dio请求对象
  final _dio = Dio();
  Completer<void>? _initCompleter;
  // CookieJar实例
  late PersistCookieJar cookieJar;

  /// 配置基础地址和拦截器
  _DioRequest() {
    _init();
  }

  Future<void> _init() async {
    _initCompleter = Completer<void>();
    // 获取应用的文档目录（持久化存储推荐用 getApplicationDocumentsDirectory）
    // 初始化持久化 CookieJar
    final dir = await getApplicationDocumentsDirectory();
    cookieJar = PersistCookieJar(
      storage: FileStorage('${dir.path}/.cookies/'),
    );
    // 配置 Dio
    _dio.options
      ..baseUrl = HttpConstant.BASE_URL
      ..sendTimeout = Duration(seconds: HttpConstant.TIMEOUT)
      ..receiveTimeout = Duration(seconds: HttpConstant.TIMEOUT)
      ..connectTimeout = Duration(seconds: HttpConstant.TIMEOUT);

    // 添加 CookieManager 拦截器（现在用的是持久化的 cookieJar）
    _dio.interceptors.add(CookieManager(cookieJar));

    _addInterceptors();

    _initCompleter?.complete();
    _initCompleter = null;
  }

  /// 添加拦截器
  void _addInterceptors() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        // 请求拦截器
        onRequest: (request, handler) {
          request.headers["User-Agent"] = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36';
          request.headers["Referer"] = "https://www.wenku8.net/";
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
  /// 等待 Dio 完全初始化（包括 CookieJar 加载）
  Future<void> ready() => _initCompleter?.future ?? Future.value();
}

/// 单例对象
final dioRequest = _DioRequest();
