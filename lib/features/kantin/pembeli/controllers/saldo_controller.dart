import 'package:get/get.dart';

enum PaymentMethod { saldo, tunai }

class SaldoController extends GetxController {
  RxInt selectedAmountIndex = 0.obs;

  setAmount (index) {
    selectedAmountIndex.value = index;
  }

  var selectedMethod = PaymentMethod.saldo.obs;

  void setPaymentMethod(PaymentMethod method) {
    selectedMethod.value = method;
    update();
  }
}