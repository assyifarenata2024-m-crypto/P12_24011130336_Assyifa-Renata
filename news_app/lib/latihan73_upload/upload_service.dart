import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';
import '../core/dio_error.dart';

class UploadService {
  UploadService()
      : _dio = Dio(
          BaseOptions(
            baseUrl: 'https://tmpfiles.org/api/v1',
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 30),
          ),
        ) {
    _dio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        final client = HttpClient();
        client.badCertificateCallback = (cert, host, port) => true;
        return client;
      },
    );
  }

  final Dio _dio;

  Future<String> uploadFoto(
    File file, {
    void Function(double progress)? onProgress,
  }) async {
    final namaFile = file.path.split(Platform.pathSeparator).last;
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(file.path, filename: namaFile),
    });

    try {
      final res = await _dio.post(
        '/upload',
        data: formData,
        onSendProgress: (terkirim, total) {
          if (total > 0) onProgress?.call(terkirim / total);
        },
      );
      final data = res.data as Map<String, dynamic>;
      final rawUrl = data['data']['url'] as String;
      return rawUrl
          .replaceFirst('http://', 'https://')
          .replaceFirst('tmpfiles.org/', 'tmpfiles.org/dl/');
    } on DioException catch (e) {
      debugPrint('=== DIO ERROR: ${e.error} ===');
      throw mapDioError(e);
    }
  }
}