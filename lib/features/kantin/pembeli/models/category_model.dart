import '../../../../utils/constants/image_strings.dart';

class CategoryModel {
  final String title;
  final String image;

  CategoryModel({
    required this.title,
    required this.image,
  });

  static final List<CategoryModel> categories = [
    CategoryModel(title: "Makanan", image: TImages.foodIcon),
    CategoryModel(title: "Minuman", image: TImages.drinkIcon),
    CategoryModel(title: "Camilan", image: TImages.snackIcon),
  ];
}