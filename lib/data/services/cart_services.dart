import 'package:get/get.dart';

import '../models/menu_model.dart';

class CartItem {
  final MenuModel menu;
  int quantity;
  String? catatan;

  CartItem({
    required this.menu,
    this.quantity = 1,
    this.catatan,
  });

  double get subtotal => menu.harga * quantity;
}

class CartService extends GetxController {
  static CartService get instance => Get.find();

  final RxList<CartItem> _cartItems = <CartItem>[].obs;
  List<CartItem> get cartItems => _cartItems;

  final Rx<String?> _selectedStanId = Rx<String?>(null);
  String? get selectedStanId => _selectedStanId.value;

  /// Total items
  int get totalItems => _cartItems.fold(0, (sum, item) => sum + item.quantity);

  /// Total price
  double get totalPrice => _cartItems.fold(0, (sum, item) => sum + item.subtotal);

  /// Add to cart
  void addToCart(MenuModel menu, {int quantity = 1, String? catatan}) {
    // Cek apakah dari stan yang sama
    if (_selectedStanId.value != null &&
        _selectedStanId.value != menu.stanId) {
      Get.defaultDialog(
        title: 'Peringatan',
        middleText: 'Anda hanya bisa memesan dari satu stan. Hapus keranjang sebelumnya?',
        textConfirm: 'Ya, Hapus',
        textCancel: 'Batal',
        onConfirm: () {
          clearCart();
          _addItemToCart(menu, quantity, catatan);
          Get.back();
        },
      );
    } else {
      _addItemToCart(menu, quantity, catatan);
    }
  }

  void _addItemToCart(MenuModel menu, int quantity, String? catatan) {
    /// Cek apakah sudah ada di cart
    final existingIndex = _cartItems.indexWhere((item) => item.menu.menuId == menu.menuId);

    if (existingIndex != -1) {
      /// Update quantity
      _cartItems[existingIndex].quantity += quantity;
      _cartItems[existingIndex].catatan = catatan ?? _cartItems[existingIndex].catatan;
    } else {
      /// Add new item
      _cartItems.add(CartItem(menu: menu, quantity: quantity, catatan: catatan));
      _selectedStanId.value = menu.stanId;
    }
  }

  /// Update quantity
  void updateQuantity(String menuId, int newQuantity) {
    final index = _cartItems.indexWhere(
          (item) => item.menu.menuId == menuId,
    );

    if (index != -1) {
      if (newQuantity <= 0) {
        removeFromCart(menuId);
      } else {
        _cartItems[index].quantity = newQuantity;

        // WAJIB untuk refresh RxList
        _cartItems.refresh();
      }
    }
  }

  /// Remove from cart
  void removeFromCart(String menuId) {
    _cartItems.removeWhere((item) => item.menu.menuId == menuId);
    if (_cartItems.isEmpty) {
      _selectedStanId.value = null;
    }
  }

  /// Clear cart
  void clearCart() {
    _cartItems.clear();
    _selectedStanId.value = null;
  }

  /// Update catatan
  void updateCatatan(String menuId, String catatan) {
    final index = _cartItems.indexWhere((item) => item.menu.menuId == menuId);
    if (index != -1) {
      _cartItems[index].catatan = catatan;
    }
  }
}