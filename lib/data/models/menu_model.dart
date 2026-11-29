import 'package:cloud_firestore/cloud_firestore.dart';

class MenuModel {
  final String menuId;
  final String stanId;
  final String namaMenu;
  final String deskripsi;
  final String fotoMenu;
  final double harga;
  final String kategori;
  final String penjualId;
  final bool isAvailable;
  final int stok;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  MenuModel({
    required this.menuId,
    required this.stanId,
    required this.namaMenu,
    required this.deskripsi,
    required this.fotoMenu,
    required this.harga,
    required this.kategori,
    required this.penjualId,
    required this.isAvailable,
    required this.stok,
    this.createdAt,
    this.updatedAt,
  });

  factory MenuModel.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MenuModel(
      menuId: doc.id,
      stanId: data['stan_id'] ?? '',
      namaMenu: data['nama_menu'] ?? '',
      deskripsi: data['deskripsi'] ?? '',
      fotoMenu: data['foto_menu'] ?? '',
      harga: (data['harga'] as num?)?.toDouble() ?? 0.0,
      kategori: data['kategori'] ?? 'makanan',
      penjualId: data['penjual_id'] ?? '',
      isAvailable: data['is_available'] ?? true,
      stok: (data['stok'] as num?)?.toInt() ?? 0,
      createdAt: (data['created_at'] as Timestamp?)?.toDate(),
      updatedAt: (data['updated_at'] as Timestamp?)?.toDate(),
    );
  }

  factory MenuModel.fromQuerySnapshot(QueryDocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MenuModel(
      menuId: doc.id,
      stanId: data['stan_id'] ?? '',
      namaMenu: data['nama_menu'] ?? '',
      deskripsi: data['deskripsi'] ?? '',
      fotoMenu: data['foto_menu'] ?? '',
      harga: (data['harga'] as num?)?.toDouble() ?? 0.0,
      kategori: data['kategori'] ?? 'makanan',
      penjualId: data['penjual_id'] ?? '',
      isAvailable: data['is_available'] ?? true,
      stok: (data['stok'] as num?)?.toInt() ?? 0,
      createdAt: (data['created_at'] as Timestamp?)?.toDate(),
      updatedAt: (data['updated_at'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'stan_id': stanId,
      'nama_menu': namaMenu,
      'deskripsi': deskripsi,
      'foto_menu': fotoMenu,
      'harga': harga,
      'kategori': kategori,
      'penjual_id': penjualId,
      'is_available': isAvailable,
      'stok': stok,
      'created_at': createdAt != null ? Timestamp.fromDate(createdAt!) : Timestamp.now(),
      'updated_at': updatedAt != null ? Timestamp.fromDate(updatedAt!) : Timestamp.now(),
    };
  }

  MenuModel copyWith({
    String? menuId,
    String? stanId,
    String? namaMenu,
    String? deskripsi,
    String? fotoMenu,
    double? harga,
    String? kategori,
    String? penjualId,
    bool? isAvailable,
    int? stok,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MenuModel(
      menuId: menuId ?? this.menuId,
      stanId: stanId ?? this.stanId,
      namaMenu: namaMenu ?? this.namaMenu,
      deskripsi: deskripsi ?? this.deskripsi,
      fotoMenu: fotoMenu ?? this.fotoMenu,
      harga: harga ?? this.harga,
      kategori: kategori ?? this.kategori,
      penjualId: penjualId ?? this.penjualId,
      isAvailable: isAvailable ?? this.isAvailable,
      stok: stok ?? this.stok,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}