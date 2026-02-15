import 'package:dio/dio.dart';

class ApiClient {
  final Dio dio;

  ApiClient({Dio? dio}) : dio = dio ?? Dio();

  Future<Response> get(String url, {Map<String, dynamic>? params}) async {
    final response = await dio.get(url, queryParameters: params);
    return response;
  }
}
