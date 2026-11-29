import 'package:cloud_firestore/cloud_firestore.dart';

class StanModel {
  final String id;
  final String penjualId;
  final String namaStan;
  final String? description;
  final String? profileSeller;
  final bool isOpen;
  final int jumlahMenu;
  final double saldo;
  final String? deviceToken;
  final DateTime createdAt;
  final DateTime updatedAt;

  StanModel({
    required this.id,
    required this.penjualId,
    required this.namaStan,
    this.description,
    this.profileSeller,
    required this.isOpen,
    this.jumlahMenu = 0,
    this.saldo = 0.0,
    this.deviceToken,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'penjual_id': penjualId,
      'nama_stan': namaStan,
      'deskripsi_stan': description,
      'profile_seller': profileSeller,
      'is_open': isOpen,
      'jumlah_menu': jumlahMenu,
      'saldo': saldo,
      'device_token': deviceToken,
      'created_at': Timestamp.fromDate(createdAt),
      'updated_at': Timestamp.fromDate(updatedAt),
    };
  }

  factory StanModel.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>;
    return StanModel(
      id: snapshot.id,
      penjualId: data['penjual_id'] ?? data['uId'] ?? snapshot.id,
      namaStan: data['shopName'] ?? data['shop_name'] ?? data['nama_stan'] ?? '',
      description: data['deskripsi_stan'],
      profileSeller: data['profile_seller'],
      isOpen: data['is_open'] ?? false,
      jumlahMenu: data['jumlah_menu'] ?? 0,
      saldo: (data['saldo'] as num?)?.toDouble() ?? 0.0,
      deviceToken: data['device_token'],
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updated_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  StanModel copyWith({
    String? namaStan,
    String? description,
    String? profileSeller,
    bool? isOpen,
    int? jumlahMenu,
    double? saldo,
    String? deviceToken,
    DateTime? updatedAt,
  }) {
    return StanModel(
      id: id,
      penjualId: penjualId,
      namaStan: namaStan ?? this.namaStan,
      description: description ?? this.description,
      profileSeller: profileSeller ?? this.profileSeller,
      isOpen: isOpen ?? this.isOpen,
      jumlahMenu: jumlahMenu ?? this.jumlahMenu,
      saldo: saldo ?? this.saldo,
      deviceToken: deviceToken ?? this.deviceToken,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  static StanModel empty() => StanModel(
    id: '',
    penjualId: '',
    namaStan: '',
    isOpen: false,
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  );
}