import '../entities/produk.dart';
import '../hasil.dart';

/// ProductCacheRepository: KONTRAK cache produk di perangkat (domain).
/// Implementasinya (SQLite) ada di data/local/product_cache_repository.dart.
abstract class ProductCacheRepository {
  /// Menyimpan daftar produk ke cache (replace all).
  Future<Hasil<void>> simpanSemua(List<Produk> produkList);

  /// Memuat semua produk dari cache.
  Future<Hasil<List<Produk>>> muatSemua();

  /// Memuat produk berdasarkan kategori dari cache.
  Future<Hasil<List<Produk>>> muatByKategori(String kategori);

  /// Mencari produk dari cache.
  Future<Hasil<List<Produk>>> cari(String kataKunci);

  /// Menandai produk sebagai baru dilihat.
  Future<void> tandaiDilihat(String productId);

  /// Mendapatkan produk yang baru dilihat.
  Future<Hasil<List<Produk>>> getRecentlyViewed({int limit = 10});

  /// Menghapus cache lama (lebih dari 7 hari).
  Future<void> bersihkanCacheLama();
}
