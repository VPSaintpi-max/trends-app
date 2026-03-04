import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/product.dart';
import '../core/constants/app_constants.dart';
import 'mock_data.dart';

class ProductService {
  final Dio _dio;

  ProductService()
      : _dio = Dio(BaseOptions(
          baseUrl: AppConstants.backendUrl,
          connectTimeout: const Duration(seconds: 5),
          receiveTimeout: const Duration(seconds: 10),
        ));

  Future<List<Product>> fetchTrending() async {
    try {
      final response = await _dio.get('/products');
      final List data = response.data as List;
      return data
          .map((j) => Product.fromJson(j as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // Fallback to mock data when backend is unavailable
      await Future.delayed(const Duration(seconds: 1));
      return MockData.products;
    }
  }

  Future<Product> fetchById(String id) async {
    try {
      final response = await _dio.get('/products/$id');
      return Product.fromJson(response.data as Map<String, dynamic>);
    } catch (_) {
      return MockData.getById(id);
    }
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
