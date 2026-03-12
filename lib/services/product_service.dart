import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/product.dart';
import 'mock_data.dart';

class ProductService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<List<Product>> fetchTrending() async {
    try {
      final data = await _supabase
          .from('products')
          .select()
          .order('trend_score', ascending: false)
          .limit(100);

      return (data as List)
          .map((j) => Product.fromJson(j as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return MockData.products;
    }
  }

  Future<Product> fetchById(String id) async {
    try {
      final data = await _supabase
          .from('products')
          .select()
          .eq('id', id)
          .single();
      return Product.fromJson(data as Map<String, dynamic>);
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
