class Product {
  final String id;
  final String title;
  final String description;
  final double price;
  final String sourceUrl;
  final List<String> images;
  final String? videoUrl;
  final int trendScore;
  final double rating;
  final DateTime scoredAt;

  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.sourceUrl,
    required this.images,
    this.videoUrl,
    required this.trendScore,
    required this.rating,
    required this.scoredAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'] as String,
        title: json['title'] as String,
        description: (json['description'] as String?) ?? '',
        price: (json['price'] as num).toDouble(),
        sourceUrl: json['source_url'] as String,
        images: List<String>.from(json['images'] as List),
        videoUrl: json['video_url'] as String?,
        trendScore: json['trend_score'] as int,
        rating: (json['rating'] as num).toDouble(),
        scoredAt: DateTime.parse(json['scored_at'] as String),
      );

  // 🚀 86-100 | 🟢 61-85 | 🟡 31-60 | 🔴 1-30
  String get scoreTier {
    if (trendScore >= 86) return '🚀';
    if (trendScore >= 61) return '🟢';
    if (trendScore >= 31) return '🟡';
    return '🔴';
  }
}
