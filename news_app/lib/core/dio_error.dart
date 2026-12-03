import 'package:dio/dio.dart';
import 'api_exception.dart';

ApiException mapDioError(DioException e) {
  final code = e.response?.statusCode;
  if (e.type == DioExceptionType.badResponse) {
    if (code == 401) {
      return const ApiException('Sesi berakhir, silakan login ulang (401)');
    }
    if (code == 403) {
      return const ApiException('Anda tidak memiliki akses (403)');
    }
    if (code == 404) {
      return const ApiException('Data tidak ditemukan (404)');
    }
    if (code != null && code >= 500) {
      return ApiException('Server sedang bermasalah ($code)');
    }
    return ApiException('Permintaan ditolak server ($code)');
  }

  final pesan = switch (e.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout =>
      'Koneksi lambat, silakan coba lagi',
    DioExceptionType.connectionError => 'Tidak ada koneksi internet',
    DioExceptionType.cancel => 'Permintaan dibatalkan',
    _ => 'Terjadi kesalahan, silakan coba lagi',
  };
  return ApiException(pesan);
}