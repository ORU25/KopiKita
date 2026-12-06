import 'dart:convert';

import 'package:http/http.dart' as http;

import '../api_exception.dart';

/// bacaJsonObjek: periksa kode status SEBELUM membaca isi (Pertemuan 10,
/// Bagian 5), lalu ubah isi jawaban menjadi Map.
///  - bukan 2xx            -> ApiException
///  - bukan JSON / bukan objek -> FormatException
/// Isi dibaca sebagai UTF-8 agar huruf seperti "é" atau "°" tidak rusak.
Map<String, dynamic> bacaJsonObjek(http.Response respons) {
  if (respons.statusCode < 200 || respons.statusCode >= 300) {
    throw ApiException(respons.statusCode);
  }
  final Object? data = jsonDecode(utf8.decode(respons.bodyBytes));
  if (data is! Map<String, dynamic>) {
    throw const FormatException('Bentuk JSON tidak dikenal');
  }
  return data;
}