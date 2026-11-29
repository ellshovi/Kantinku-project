class ProductItem {
  final String menuId;
  final String namaMenu;
  final String kategori;
  int quantity;
  bool isSelected;
  final double harga;
  final String fotoMenu;
  final int stok;

  ProductItem({
    required this.menuId,
    required this.namaMenu,
    required this.kategori,
    this.quantity = 0,
    this.isSelected = false,
    required this.harga,
    this.fotoMenu = '',
    required this.stok,
  });

  void toggleSelection() {
    isSelected = !isSelected;
  }
}
