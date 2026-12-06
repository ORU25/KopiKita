import '../entities/cart_item.dart';
import '../hasil.dart';

/// CartLocalRepository: KONTRAK penyimpanan keranjang di perangkat (domain).
/// ViewModel hanya mengenal kontrak ini; implementasinya (SQLite) ada di
/// data/local/cart_local_repository.dart.
abstract class CartLocalRepository {
  /// Menyimpan seluruh isi keranjang (replace all).
  Future<Hasil<void>> simpanSemua(List<CartItem> items);

  /// Memuat seluruh isi keranjang yang tersimpan.
  Future<Hasil<List<CartItem>>> muatSemua();

  /// Menghapus semua item keranjang (setelah checkout berhasil).
  Future<Hasil<void>> hapusSemua();
}
