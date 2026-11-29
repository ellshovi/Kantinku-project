import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../data/models/order_model.dart';

class SaldoController extends GetxController {
  static SaldoController get instance => Get.find();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Saldo dari Firestore
  final RxDouble saldo = 0.0.obs;
  final RxBool isLoadingSaldo = true.obs;

  // State pilihan nominal & metode
  final RxInt selectedAmountIndex = 0.obs;
  final Rx<PaymentMethod> selectedMethod = PaymentMethod.saldo.obs;

  @override
  void onInit() {
    super.onInit();
    _listenSaldo();
  }

  /// Stream saldo realtime dari Firestore
  void _listenSaldo() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    _db.collection('pembeli').doc(uid).snapshots().listen((doc) {
      if (doc.exists) {
        saldo.value = (doc.data()?['saldo'] as num?)?.toDouble() ?? 0;
      }
      isLoadingSaldo.value = false;
    }, onError: (_) {
      isLoadingSaldo.value = false;
    });
  }

  void setAmount(int index) {
    selectedAmountIndex.value = index;
  }

  void setPaymentMethod(PaymentMethod method) {
    selectedMethod.value = method;
    update();
  }

  /// Format saldo untuk ditampilkan
  String get formattedSaldo {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(saldo.value);
  }

  /// Cek apakah saldo cukup untuk transaksi
  bool hasCukupSaldo(double amount) => saldo.value >= amount;

  /// Kurangi saldo setelah pembayaran berhasil
  Future<bool> kurangiSaldo(double amount) async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) return false;

      if (!hasCukupSaldo(amount)) {
        Get.snackbar(
          'Saldo Tidak Cukup',
          'Saldo kamu tidak mencukupi untuk transaksi ini',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          icon: const Icon(Icons.warning_rounded, color: Colors.white),
        );
        return false;
      }

      await _db.collection('pembeli').doc(uid).update({
        'saldo': FieldValue.increment(-amount),
        'updated_at': Timestamp.now(),
      });

      return true;
    } catch (_) {
      Get.snackbar(
        'Gagal',
        'Transaksi gagal, coba lagi',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }
  }

  /// Muat ulang saldo secara manual
  Future<void> refreshSaldo() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    isLoadingSaldo.value = true;
    final doc = await _db.collection('pembeli').doc(uid).get();
    if (doc.exists) {
      saldo.value = (doc.data()?['saldo'] as num?)?.toDouble() ?? 0;
    }
    isLoadingSaldo.value = false;
  }
}