import 'package:canteen/features/authentication/controllers/signin/auth_controller.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class GetUserDataController extends GetxController {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final AuthController authController = Get.put(AuthController());

  Future<List<QueryDocumentSnapshot<Object?>>> getUserData(String uId) async {
    final String userType = authController.userType.value;

    // ✅ PERBAIKAN: Gunakan huruf kecil untuk konsistensi
    String collectionName = userType == 'Penjual' ? 'penjual' : 'pembeli';
    print("Getting user data from collection: $collectionName for uId: $uId");

    try {
      final QuerySnapshot userData = await firestore
          .collection(collectionName)
          .where('uId', isEqualTo: uId)
          .get();

      if (userData.docs.isEmpty) {
        print("❌ No user data found in $collectionName");
      } else {
        print("✅ Found user data: ${userData.docs[0].data()}");
      }

      return userData.docs;
    } catch (e) {
      print("❌ Error getting user data: $e");
      return [];
    }
  }
}