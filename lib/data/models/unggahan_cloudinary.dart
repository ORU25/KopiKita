/// UnggahanCloudinary: model JSON jawaban upload Cloudinary.
/// `fromJson` memvalidasi isi jawaban; bila tidak valid melempar
/// FormatException agar repository menerjemahkannya menjadi Kegagalan.
class UnggahanCloudinary {
  const UnggahanCloudinary({required this.secureUrl, this.publicId});

  final String secureUrl;
  final String? publicId;

  factory UnggahanCloudinary.fromJson(Map<String, dynamic> json) {
    final Object? url = json['secure_url'];
    if (url is! String || url.isEmpty) {
      throw const FormatException('secure_url kosong');
    }
    final Object? id = json['public_id'];
    return UnggahanCloudinary(
      secureUrl: url,
      publicId: id is String ? id : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'secure_url': secureUrl,
    'public_id': publicId,
  };
}