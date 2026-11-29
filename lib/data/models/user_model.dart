import 'package:cloud_firestore/cloud_firestore.dart';

enum UserType { pembeli, penjual }

class UserModel {
  final String id;
  final String email;
  final String userName;
  final String? profileBuyer;
  final UserType userType;
  final String? deviceToken;
  final DateTime createdAt;
  final DateTime updatedAt;
  final double saldo;

  // Khusus penjual
  final bool? isStanActive;
  final bool? isSeller;

  UserModel({
    required this.id,
    required this.email,
    required this.userName,
    this.profileBuyer,
    required this.userType,
    this.deviceToken,
    required this.createdAt,
    required this.updatedAt,
    this.saldo = 0,
    this.isStanActive,
    this.isSeller,
  });

  bool get isPenjual => userType == UserType.penjual;
  bool get isPembeli => userType == UserType.pembeli;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'username': userName,
      'profile_buyer': profileBuyer,
      'user_type': userType.name,
      'device_token': deviceToken,
      'created_at': Timestamp.fromDate(createdAt),
      'updated_at': Timestamp.fromDate(updatedAt),
      'saldo': saldo,
      'is_stan_active': isStanActive,
      'is_seller': isSeller,
    };
  }

  factory UserModel.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>;
    return UserModel(
      id: snapshot.id,
      email: data['email'] ?? '',
      userName: data['username'] ?? '',
      profileBuyer: data['profile_buyer'],
      userType: data['user_type'] == 'penjual' ? UserType.penjual : UserType.pembeli,
      deviceToken: data['device_token'],
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updated_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      saldo: (data['saldo'] as num?)?.toDouble() ?? 0.0,
      isStanActive: data['is_stan_active'],
      isSeller: data['is_seller'],
    );
  }

  UserModel copyWith({
    String? email,
    String? userName,
    String? profileBuyer,
    UserType? userType,
    String? deviceToken,
    DateTime? updatedAt,
    double? saldo,
    bool? isStanActive,
    bool? isSeller,
  }) {
    return UserModel(
      id: id,
      email: email ?? this.email,
      userName: userName ?? this.userName,
      profileBuyer: profileBuyer ?? this.profileBuyer,
      userType: userType ?? this.userType,
      deviceToken: deviceToken ?? this.deviceToken,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      saldo: saldo ?? this.saldo,
      isStanActive: isStanActive ?? this.isStanActive,
      isSeller: isSeller ?? this.isSeller,
    );
  }

  static UserModel empty() => UserModel(
    id: '',
    email: '',
    userName: '',
    userType: UserType.pembeli,
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  );
}