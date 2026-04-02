import 'package:dio/dio.dart';
import 'package:flutter_application_tess/core/services/local_storage_service.dart';

class DioClient {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com';

  final Dio _dio;
  final LocalStorageService _localStorage;

  DioClient(LocalStorageService localStorage)
      : _localStorage = localStorage,
        _dio = Dio(
          BaseOptions(
            baseUrl: _baseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 15),
            headers: {'Accept': 'application/json'},
          ),
        ) {
    // // BaseOptions
    // () // Dio
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // dDomatis isikan token dari SharedPrefrences
          final token = await _localStorage.getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }

          handler.next(options);
        },
        onResponse: (response, handler) {
          handler.next(response);
        },
        onError: (DioException error, handler) {
          handler.next(error);
        },
      ),
    );
  }

  Dio get dio => _dio;
}
