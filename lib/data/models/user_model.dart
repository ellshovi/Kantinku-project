import 'package:cloud_firestore/cloud_firestore.dart';

enum UserType { pembeli, penjual }

class UserModel {
  final String id;
  final String email;
  final String fullName;
  final String? profileImageUrl;
  final UserType userType;
  final String? deviceToken;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Khusus penjual
  final String? stanId;
  final String? shopName;
  final bool? isStanActive;
  final bool? isSeller;

  UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    this.profileImageUrl,
    required this.userType,
    this.deviceToken,
    required this.createdAt,
    required this.updatedAt,
    this.stanId,
    this.shopName,
    this.isStanActive,
    this.isSeller
  });

  /// Getter untuk mengecek apakah user adalah penjual
  bool get isPenjual => userType == UserType.penjual;
  bool get isPembeli => userType == UserType.pembeli;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'username': fullName,
      'profile_image_url': profileImageUrl,
      'user_type': userType.name,
      'device_token': deviceToken,
      'created_at': Timestamp.fromDate(createdAt),
      'updated_at': Timestamp.fromDate(updatedAt),
      'stan_id': stanId,
      'shop_name': shopName,
      'is_stan_active': isStanActive,
      'is_seller': isSeller,
    };
  }

  /// Create from Firestore Document
  factory UserModel.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>;
    return UserModel(
      id: snapshot.id,
      email: data['email'] ?? '',
      fullName: data['username'] ?? '',
      profileImageUrl: data['profile_image_url'],
      userType: data['user_type'] == 'penjual' ? UserType.penjual : UserType.pembeli,
      deviceToken: data['device_token'],
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updated_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      stanId: data['stan_id'],
      shopName: data['shop_name'],
      isStanActive: data['is_stan_active'],
      isSeller: data['is_seller'],
    );
  }

  /// Copy with method
  UserModel copyWith({
    String? email,
    String? fullName,
    String? profileImageUrl,
    UserType? userType,
    String? deviceToken,
    DateTime? updatedAt,
    String? stanId,
    String? shopName,
    bool? isStanActive,
    bool? isSeller,
  }) {
    return UserModel(
      id: id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      userType: userType ?? this.userType,
      deviceToken: deviceToken ?? this.deviceToken,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      stanId: stanId ?? this.stanId,
      shopName: shopName ?? this.shopName,
      isStanActive: isStanActive ?? this.isStanActive,
      isSeller: isSeller ?? this.isSeller,
    );
  }

  /// Empty instance
  static UserModel empty() => UserModel(
    id: '',
    email: '',
    fullName: '',
    userType: UserType.pembeli,
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  );
}