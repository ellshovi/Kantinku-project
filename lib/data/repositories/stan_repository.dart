import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get/get.dart';

import '../models/stan_model.dart';

class StanRepository extends GetxController {
  static StanRepository get instance => Get.find();
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Get all stan (dengan atau tanpa filter)
  Future<List<StanModel>> getAllStan({bool? isOpen}) async {
    try {
      Query query = _db.collection('stan');

      if (isOpen != null) {
        query = query.where('isOpen', isEqualTo: isOpen);
      }

      final snapshot = await query.get();
      return snapshot.docs.map((doc) => StanModel.fromSnapshot(doc)).toList();
    } catch (e) {
      print('Error getting stan: $e');
      return [];
    }
  }

  // Get stan by ID
  Future<StanModel?> getStanById(String stanId) async {
    try {
      final doc = await _db.collection('stan').doc(stanId).get();
      if (doc.exists) {
        return StanModel.fromSnapshot(doc);
      }
      return null;
    } catch (e) {
      print('Error getting stan by id: $e');
      return null;
    }
  }

  // Get stan by penjual ID
  Future<StanModel?> getStanByPenjualId(String penjualId) async {
    try {
      final snapshot = await _db
          .collection('stan')
          .where('penjual_id', isEqualTo: penjualId)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return StanModel.fromSnapshot(snapshot.docs.first);
      }
      return null;
    } catch (e) {
      print('Error getting stan by penjual id: $e');
      return null;
    }
  }

  // Create stan (dipanggil saat penjual pertama kali register)
  Future<String> createStan(StanModel stan, File? imageFile) async {
    try {
      String imageUrl = '';

      if (imageFile != null) {
        final ref = _storage.ref().child('stan_images/${stan.id}.jpg');
        await ref.putFile(imageFile);
        imageUrl = await ref.getDownloadURL();
      }

      final stanData = stan.toJson();
      stanData['image_url'] = imageUrl;

      final docRef = await _db.collection('stan').add(stanData);

      // Update stan ID
      await docRef.update({'id': docRef.id});

      return docRef.id;
    } catch (e) {
      throw 'Gagal membuat stan: $e';
    }
  }

  // Update stan
  Future<void> updateStan(StanModel stan, File? newImageFile) async {
    try {
      String imageUrl = stan.imageUrl ?? '';

      if (newImageFile != null) {
        // Hapus gambar lama
        if (stan.imageUrl != null && stan.imageUrl!.isNotEmpty) {
          try {
            final oldRef = _storage.refFromURL(stan.imageUrl!);
            await oldRef.delete();
          } catch (e) {
            print('Gagal hapus gambar lama: $e');
          }
        }

        // Upload gambar baru
        final ref = _storage.ref().child('stan_images/${stan.id}.jpg');
        await ref.putFile(newImageFile);
        imageUrl = await ref.getDownloadURL();
      }

      final stanData = stan.toJson();
      stanData['image_url'] = imageUrl;
      stanData['updated_at'] = Timestamp.now();

      await _db.collection('stan').doc(stan.id).update(stanData);
    } catch (e) {
      throw 'Gagal update stan: $e';
    }
  }

  // Toggle stan status (buka/tutup)
  Future<void> toggleStanStatus(String stanId, bool isOpen) async {
    try {
      await _db.collection('stan').doc(stanId).update({
        'is_open': isOpen,
        'updated_at': Timestamp.now(),
      });
    } catch (e) {
      throw 'Gagal update status stan: $e';
    }
  }

  // Stream all stan (real-time)
  Stream<List<StanModel>> streamAllStan({bool? isOpen}) {
    Query query = _db.collection('stan');

    if (isOpen != null) {
      query = query.where('is_open', isEqualTo: isOpen);
    }

    return query.snapshots().map(
          (snapshot) => snapshot.docs.map((doc) => StanModel.fromSnapshot(doc)).toList(),
    );
  }
}