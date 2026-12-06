import 'dart:async';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../../domain/hasil.dart';
import '../../domain/repositories/foto_repository.dart';
import '../api_exception.dart';
import '../models/unggahan_cloudinary.dart';
import '../services/layanan_cloudinary.dart';

/// FotoRepositoryCloudinary (REPOSITORY): meminta JSON mentah ke layanan,
/// mengubahnya menjadi model, lalu menerjemahkan SEMUA galat jaringan menjadi
/// Kegagalan milik aplikasi (UI tidak pernah melihat exception HTTP).
class FotoRepositoryCloudinary implements FotoRepository {
  FotoRepositoryCloudinary(this._layanan, {this.folder = 'foto-profil'});

  final LayananCloudinary _layanan;
  final String folder; // Unsigned preset wajib mengizinkan folder ini

  @override
  Future<Hasil<String>> unggah(Uint8List bytes) async {
    try {
      final Map<String, dynamic> json = await _layanan.unggahGambar(
        bytes,
        folder: folder,
      );
      return Berhasil(UnggahanCloudinary.fromJson(json).secureUrl);
    } on TimeoutException {
      return const Gagal(TanpaKoneksi());
    } on http.ClientException {
      return const Gagal(TanpaKoneksi());
    } on ApiException catch (galat) {
      return Gagal(LayananBermasalah('cloudinary-${galat.kodeStatus}'));
    } on FormatException {
      return const Gagal(LayananBermasalah('cloudinary-json'));
    }
  }
}