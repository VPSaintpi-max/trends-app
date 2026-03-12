enum ProductSource { amazon, aliexpress, temu, wildberries, unknown }

class Product {
  final String id;
  final String title;
  final String description;
  final String? descriptionRu;
  final double price;
  final String sourceUrl;
  final ProductSource source;
  final List<String> images;
  final String? videoUrl;
  final int trendScore;
  final double rating;
  final DateTime scoredAt;

  const Product({
    required this.id,
    required this.title,
    required this.description,
    this.descriptionRu,
    required this.price,
    required this.sourceUrl,
    required this.source,
    required this.images,
    this.videoUrl,
    required this.trendScore,
    required this.rating,
    required this.scoredAt,
  });

  String localizedDescription(bool isRu) =>
      isRu && descriptionRu != null ? descriptionRu! : description;

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'] as String,
        title: json['title'] as String,
        description: (json['description'] as String?) ?? '',
        descriptionRu: json['description_ru'] as String?,
        price: (json['price'] as num).toDouble(),
        sourceUrl: json['source_url'] as String,
        source: _parseSource(json['source'] as String?),
        images: List<String>.from(json['images'] as List),
        videoUrl: json['video_url'] as String?,
        trendScore: json['trend_score'] as int,
        rating: (json['rating'] as num).toDouble(),
        scoredAt: DateTime.parse(json['scored_at'] as String),
      );

  static ProductSource _parseSource(String? value) {
    switch (value) {
      case 'amazon':
        return ProductSource.amazon;
      case 'aliexpress':
        return ProductSource.aliexpress;
      case 'temu':
        return ProductSource.temu;
      case 'wildberries':
        return ProductSource.wildberries;
      default:
        return ProductSource.unknown;
    }
  }

  // Внутреннее использование (скрыто от клиентов)
  String get sourceLabel {
    switch (source) {
      case ProductSource.amazon:
        return '🛒 Amazon';
      case ProductSource.aliexpress:
        return '🧧 AliExpress';
      case ProductSource.temu:
        return '🛍️ Temu';
      case ProductSource.wildberries:
        return '🫐 Wildberries';
      default:
        return '🏪 Store';
    }
  }

  // 🚀 86-100 | 🟢 61-85 | 🟡 31-60 | 🔴 1-30
  String get scoreTier {
    if (trendScore >= 86) return '🚀';
    if (trendScore >= 61) return '🟢';
    if (trendScore >= 31) return '🟡';
    return '🔴';
  }
}
