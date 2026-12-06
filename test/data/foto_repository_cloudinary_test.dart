// Uji REST Cloudinary (layanan + repository) tanpa internet memakai MockClient.
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:kopikita/data/repositories/foto_repository_cloudinary.dart';
import 'package:kopikita/data/services/layanan_cloudinary.dart';
import 'package:kopikita/domain/hasil.dart';

FotoRepositoryCloudinary buatRepo(MockClient klien, {Duration? batasWaktu}) =>
    FotoRepositoryCloudinary(
      LayananCloudinary(
        klien: klien,
        batasWaktu: batasWaktu ?? const Duration(seconds: 15),
      ),
    );

void main() {
  final bytes = Uint8List.fromList([1, 2, 3]);

  Matcher gagalDengan(Matcher kegagalan) =>
      isA<Gagal<String>>().having((g) => g.kegagalan, 'kegagalan', kegagalan);

  test('200 + secure_url → Berhasil(url)', () async {
    final klien = MockClient((req) async {
      expect(req.method, 'POST');
      expect(req.url.host, 'api.cloudinary.com');
      expect(req.url.path, contains('/image/upload'));
      return http.Response(jsonEncode({'secure_url': 'https://cdn/x.jpg'}), 200);
    });
    final h = await buatRepo(klien).unggah(bytes);
    expect(h, isA<Berhasil<String>>().having((b) => b.nilai, 'url', 'https://cdn/x.jpg'));
  });

  test('request multipart membawa upload_preset dan folder', () async {
    final klien = MockClient((req) async {
      expect(req.headers['content-type'], contains('multipart/form-data'));
      expect(req.body, contains('name="upload_preset"'));
      expect(req.body, contains('name="folder"'));
      return http.Response(jsonEncode({'secure_url': 'https://cdn/x.jpg'}), 200);
    });
    final h = await buatRepo(klien).unggah(bytes);
    expect(h, isA<Berhasil<String>>());
  });

  test('status 400 → LayananBermasalah(cloudinary-400)', () async {
    final klien = MockClient((_) async => http.Response('ditolak', 400));
    final h = await buatRepo(klien).unggah(bytes);
    expect(
      h,
      gagalDengan(isA<LayananBermasalah>().having((l) => l.kode, 'kode', 'cloudinary-400')),
    );
  });

  test('status 500 → LayananBermasalah(cloudinary-500)', () async {
    final klien = MockClient((_) async => http.Response('error', 500));
    final h = await buatRepo(klien).unggah(bytes);
    expect(
      h,
      gagalDengan(isA<LayananBermasalah>().having((l) => l.kode, 'kode', 'cloudinary-500')),
    );
  });

  test('putus koneksi → TanpaKoneksi', () async {
    final klien = MockClient((_) async => throw http.ClientException('offline'));
    final h = await buatRepo(klien).unggah(bytes);
    expect(h, gagalDengan(isA<TanpaKoneksi>()));
  });

  test('server terlalu lama (timeout) → TanpaKoneksi', () async {
    final klien = MockClient((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      return http.Response('{}', 200);
    });
    final h = await buatRepo(
      klien,
      batasWaktu: const Duration(milliseconds: 100),
    ).unggah(bytes);
    expect(h, gagalDengan(isA<TanpaKoneksi>()));
  });

  test('isi bukan JSON → LayananBermasalah(cloudinary-json)', () async {
    final klien = MockClient((_) async => http.Response('bukan json', 200));
    final h = await buatRepo(klien).unggah(bytes);
    expect(
      h,
      gagalDengan(isA<LayananBermasalah>().having((l) => l.kode, 'kode', 'cloudinary-json')),
    );
  });

  test('JSON bukan objek ([]) → LayananBermasalah, tidak crash', () async {
    final klien = MockClient((_) async => http.Response('[]', 200));
    final h = await buatRepo(klien).unggah(bytes);
    expect(h, gagalDengan(isA<LayananBermasalah>()));
  });

  test('secure_url kosong → LayananBermasalah', () async {
    final klien = MockClient(
      (_) async => http.Response(jsonEncode({'secure_url': ''}), 200),
    );
    final h = await buatRepo(klien).unggah(bytes);
    expect(h, gagalDengan(isA<LayananBermasalah>()));
  });
}