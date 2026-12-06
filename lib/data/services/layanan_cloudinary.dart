import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'respons_json.dart';

/// LayananCloudinary (LAYANAN): HANYA urusan HTTP + JSON mentah ke API upload
/// Cloudinary. Tidak menyimpan state, tidak mengenal Hasil/Kegagalan:
/// galat dilempar sebagai exception (ApiException, TimeoutException,
/// http.ClientException, FormatException) lalu diterjemahkan oleh repository.
class LayananCloudinary {
  LayananCloudinary({
    http.Client? klien,
    Duration batasWaktu = const Duration(seconds: 15),
  }) : _klien = klien ?? http.Client(),
       _batasWaktu = batasWaktu;

  // Samakan dengan VITE_CLOUDINARY_CLOUD_NAME di kopikita-web/.env
  static const _cloudName = 'djdz9inbp';
  // Samakan dengan VITE_CLOUDINARY_UPLOAD_PRESET di kopikita-web/.env
  static const _uploadPreset = 'kopikita_menu';

  final http.Client _klien; // Bisa diganti MockClient saat tes
  final Duration _batasWaktu; // Lewat dari ini -> TimeoutException

  /// POST multipart; mengembalikan JSON jawaban Cloudinary.
  Future<Map<String, dynamic>> unggahGambar(
    Uint8List bytes, {
    required String folder,
  }) async {
    final Uri alamat = Uri.https(
      'api.cloudinary.com',
      '/v1_1/$_cloudName/image/upload',
    );
    final http.MultipartRequest permintaan = http.MultipartRequest('POST', alamat)
      ..fields['upload_preset'] = _uploadPreset
      ..fields['folder'] = folder
      ..files.add(
        http.MultipartFile.fromBytes('file', bytes, filename: 'foto.jpg'),
      );
    final http.Response respons = await _klien
        .send(permintaan)
        .then(http.Response.fromStream)
        .timeout(_batasWaktu);
    return bacaJsonObjek(respons);
  }

  /// Menutup http.Client (dipanggil Provider lewat parameter `dispose`).
  void tutup() => _klien.close();
}