import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../models/user_model.dart';


class UserRepository extends GetxController {
  static UserRepository get instance => Get.find();
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Get user by ID
  Future<UserModel?> getUserById(String userId) async {
    try {
      final penjualDoc = await _db.collection('penjual').doc(userId).get();
      if (penjualDoc.exists) return UserModel.fromSnapshot(penjualDoc);

      final pembeliDoc = await _db.collection('pembeli').doc(userId).get();
      if (pembeliDoc.exists) return UserModel.fromSnapshot(pembeliDoc);
      return null;
    } catch (e) {
      print('Error getting user: $e');
      return null;
    }
  }

  // Update user
  Future<void> updateUser(UserModel user) async {
    try {
      final collection = user.isPenjual ? 'penjual' : 'pembeli';
      await _db.collection(collection).doc(user.id).update(user.toMap());
    } catch (e) {
      throw 'Gagal update user: $e';
    }
  }

  // Update stan status untuk penjual
  Future<void> updateStanStatus(String userId, bool isActive) async {
    try {
      await _db.collection('penjual').doc(userId).update({
        'is_stan_active': isActive,
        'updated_at': Timestamp.now(),
      });
    } catch (e) {
      throw 'Gagal update status stan: $e';
    }
  }
}