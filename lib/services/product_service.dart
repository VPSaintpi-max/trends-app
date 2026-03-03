import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/product.dart';
import 'mock_data.dart';

class ProductService {
  // Имитирует сетевой запрос — возвращает мок данные с задержкой
  Future<List<Product>> fetchTrending() async {
    await Future.delayed(const Duration(seconds: 2));
    return MockData.products;
  }

  Future<Product> fetchById(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return MockData.getById(id);
  }
}

final productServiceProvider = Provider((_) => ProductService());

final trendingProductsProvider = FutureProvider<List<Product>>((ref) {
  return ref.read(productServiceProvider).fetchTrending();
});

final productDetailProvider =
    FutureProvider.family<Product, String>((ref, id) {
  return ref.read(productServiceProvider).fetchById(id);
});
