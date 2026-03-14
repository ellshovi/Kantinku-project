class ProductItem {
  final String id;
  final String name;
  final String category;
  int quantity;
  bool isSelected;
  final int price;
  final String imageUrl;
  final int stok;

  ProductItem({
    required this.id,
    required this.name,
    required this.category,
    this.quantity = 0,
    this.isSelected = false,
    required this.price,
    this.imageUrl = '',
    required this.stok,
  });

  void toggleSelection() {
    isSelected = !isSelected;
  }
}