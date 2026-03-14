import 'package:cloud_firestore/cloud_firestore.dart';

enum KategoriMenu { makanan, minuman, camilan }

class MenuModel {
  final String id;
  final String stanId;
  final String penjualId;
  final String namaMenu;
  final String deskripsi;
  final KategoriMenu kategori;
  final int harga;
  final int stok;
  final String? imageUrl;
  final bool isAvailable;
  final DateTime createdAt;
  final DateTime updatedAt;

  MenuModel({
    required this.id,
    required this.stanId,
    required this.penjualId,
    required this.namaMenu,
    required this.deskripsi,
    required this.kategori,
    required this.harga,
    required this.stok,
    this.imageUrl,
    required this.isAvailable,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'stan_id': stanId,
      'penjual_id': penjualId, // Konsisten dengan query di repository
      'nama_menu': namaMenu,
      'deskripsi_menu': deskripsi,
      'kategori': kategori.name,
      'harga': harga,
      'stok': stok,
      'image_url': imageUrl, // Konsisten dengan repository (image_url)
      'is_available': isAvailable,
      'created_at': Timestamp.fromDate(createdAt), // snake_case untuk konsistensi
      'updated_at': Timestamp.fromDate(updatedAt),
    };
  }

  /// Create from Firestore Document
  factory MenuModel.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>;
    return MenuModel.fromMap(data, snapshot.id);
  }

  /// Create from Map
  factory MenuModel.fromMap(Map<String, dynamic> map, [String? docId]) {
    KategoriMenu parseKategori(String? kategoriStr) {
      switch (kategoriStr?.toLowerCase()) {
        case 'makanan':
          return KategoriMenu.makanan;
        case 'minuman':
          return KategoriMenu.minuman;
        case 'camilan':
          return KategoriMenu.camilan;
        default:
          return KategoriMenu.makanan;
      }
    }

    return MenuModel(
      id: docId ?? map['id'] ?? '',
      stanId: map['stan_id'] ?? '',
      penjualId: map['penjual_id'] ?? map['penjual_id'] ?? '', // Support both formats
      namaMenu: map['nama_menu'] ?? '',
      deskripsi: map['deskripsi_menu'] ?? '',
      kategori: parseKategori(map['kategori']),
      harga: map['harga'] ?? 0,
      stok: map['stok'] ?? 0,
      imageUrl: map['image_url'] ?? map['image_url'], // Support both formats
      isAvailable: map['is_available'] ?? true,
      createdAt: (map['created_at'] as Timestamp?)?.toDate() ??
          (map['created_at'] as Timestamp?)?.toDate() ??
          DateTime.now(),
      updatedAt: (map['updated_at'] as Timestamp?)?.toDate() ??
          (map['updated_at'] as Timestamp?)?.toDate() ??
          DateTime.now(),
    );
  }

  /// Copy with method
  MenuModel copyWith({
    String? namaMenu,
    String? deskripsi,
    KategoriMenu? kategori,
    int? harga,
    int? stok,
    String? imageUrl,
    bool? isAvailable,
    DateTime? updatedAt,
  }) {
    return MenuModel(
      id: id,
      stanId: stanId,
      penjualId: penjualId,
      namaMenu: namaMenu ?? this.namaMenu,
      deskripsi: deskripsi ?? this.deskripsi,
      kategori: kategori ?? this.kategori,
      harga: harga ?? this.harga,
      stok: stok ?? this.stok,
      imageUrl: imageUrl ?? this.imageUrl,
      isAvailable: isAvailable ?? this.isAvailable,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  /// Empty instance
  static MenuModel empty() => MenuModel(
    id: '',
    stanId: '',
    penjualId: '',
    namaMenu: '',
    deskripsi: '',
    kategori: KategoriMenu.makanan,
    harga: 0,
    stok: 0,
    isAvailable: true,
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  );
}