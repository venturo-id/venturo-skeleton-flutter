import 'package:venturo_skeleton/app/shared/models/product_model.dart';
import 'package:venturo_skeleton/app/shared/models/user_model.dart';

/// Local fake data used when [AppConfig.useMock] is true (offline dev, demos,
/// widget tests). Mirrors the dummyjson shape so swapping mock <-> real is
/// transparent to controllers.
class MockData {
  MockData._();

  static const UserModel user = UserModel(
    id: 1,
    username: 'emilys',
    email: 'emily.johnson@x.dummyjson.com',
    firstName: 'Emily',
    lastName: 'Johnson',
    image: 'https://dummyjson.com/icon/emilys/128',
  );

  static const List<String> categories = [
    'smartphones',
    'laptops',
    'fragrances',
    'skincare',
    'groceries',
    'home-decoration',
  ];

  static final List<ProductModel> products = List.generate(24, (i) {
    final id = i + 1;
    final category = categories[i % categories.length];
    return ProductModel(
      id: id,
      title: '${_titleFor(category)} #$id',
      description:
          'A great ${category.replaceAll('-', ' ')} item. This is mock data '
          'shown because USE_MOCK is enabled.',
      price: 19.99 + i * 5,
      discountPercentage: i % 3 == 0 ? 12.5 : 0,
      rating: 3.5 + (i % 5) * 0.3,
      stock: i % 4 == 0 ? 0 : 10 + i,
      brand: 'Brand ${String.fromCharCode(65 + (i % 6))}',
      category: category,
      thumbnail: 'https://dummyjson.com/image/200x200/008080/ffffff?text=$id',
      images: ['https://dummyjson.com/image/400x400/008080/ffffff?text=$id'],
    );
  });

  static String _titleFor(String category) => switch (category) {
    'smartphones' => 'Phone',
    'laptops' => 'Laptop',
    'fragrances' => 'Perfume',
    'skincare' => 'Cream',
    'groceries' => 'Snack',
    _ => 'Decor',
  };
}
