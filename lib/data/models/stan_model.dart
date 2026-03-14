import 'package:cloud_firestore/cloud_firestore.dart';

class StanModel {
  final String id;
  final String penjualId;
  final String namaStan;
  final String? description;
  final String? imageUrl;
  final bool isOpen;
  final int jumlahMenu;
  final DateTime createdAt;
  final DateTime updatedAt;

  StanModel({
    required this.id,
    required this.penjualId,
    required this.namaStan,
    this.description,
    this.imageUrl,
    required this.isOpen,
    this.jumlahMenu = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'penjual_id': penjualId,
      'nama_stan': namaStan,
      'deskripsi_stan': description,
      'image_url': imageUrl,
      'is_open': isOpen,
      'jumlah_menu': jumlahMenu,
      'created_at': Timestamp.fromDate(createdAt),
      'updated_at': Timestamp.fromDate(updatedAt),
    };
  }

  // Create from Firestore Document
  factory StanModel.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>;
    return StanModel(
      id: snapshot.id,
      penjualId: data['penjual_id'] ?? '',
      namaStan: data['nama_stan'] ?? '',
      description: data['deskripsi_stan'],
      imageUrl: data['image_url'],
      isOpen: data['is_open'] ?? false,
      jumlahMenu: data['jumlah_menu'] ?? 0,
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updated_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // Copy with method
  StanModel copyWith({
    String? namaStan,
    String? description,
    String? imageUrl,
    bool? isOpen,
    int? jumlahMenu,
    DateTime? updatedAt,
  }) {
    return StanModel(
      id: id,
      penjualId: penjualId,
      namaStan: namaStan ?? this.namaStan,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      isOpen: isOpen ?? this.isOpen,
      jumlahMenu: jumlahMenu ?? this.jumlahMenu,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  // Empty instance
  static StanModel empty() => StanModel(
    id: '',
    penjualId: '',
    namaStan: '',
    isOpen: false,
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  );
}