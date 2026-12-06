// ApiException: server MENJAWAB, tetapi dengan kode status gagal (bukan 2xx).
// Beda dengan http.ClientException (tidak ada jawaban sama sekali) dan
// TimeoutException (jawaban terlalu lama). Pertemuan 10, Bagian 8.
class ApiException implements Exception {
  const ApiException(this.kodeStatus);

  final int kodeStatus;

  @override
  String toString() => 'ApiException: kode status $kodeStatus';
}