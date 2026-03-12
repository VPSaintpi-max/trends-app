class DeliveryAddress {
  final String fullName;
  final String phone;
  final String country;
  final String city;
  final String? district;
  final String street;
  final String zipCode;

  const DeliveryAddress({
    required this.fullName,
    required this.phone,
    required this.country,
    required this.city,
    this.district,
    required this.street,
    required this.zipCode,
  });

  factory DeliveryAddress.fromJson(Map<String, dynamic> json) =>
      DeliveryAddress(
        fullName: json['full_name'] as String,
        phone: json['phone'] as String,
        country: json['country'] as String,
        city: json['city'] as String,
        district: json['district'] as String?,
        street: json['street'] as String,
        zipCode: json['zip_code'] as String,
      );

  Map<String, dynamic> toJson() => {
        'full_name': fullName,
        'phone': phone,
        'country': country,
        'city': city,
        if (district != null) 'district': district,
        'street': street,
        'zip_code': zipCode,
      };

  String get formatted {
    final parts = [street, ?district, city, country, zipCode];
    return parts.join(', ');
  }
}

// Варианты доставки
class DeliveryOption {
  final String id;
  final String name;
  final String description;
  final double price;
  final int daysMin;
  final int daysMax;

  const DeliveryOption({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.daysMin,
    required this.daysMax,
  });

  String get daysLabel => '$daysMin–$daysMax days';

  // Стандартные варианты
  static const List<DeliveryOption> options = [
    DeliveryOption(
      id: 'standard',
      name: 'Standard Delivery',
      description: 'Regular shipping',
      price: 4.99,
      daysMin: 7,
      daysMax: 14,
    ),
    DeliveryOption(
      id: 'express',
      name: 'Express Delivery',
      description: 'Fast shipping',
      price: 12.99,
      daysMin: 3,
      daysMax: 5,
    ),
    DeliveryOption(
      id: 'free',
      name: 'Free Delivery',
      description: 'Available on orders over \$50',
      price: 0.0,
      daysMin: 14,
      daysMax: 21,
    ),
  ];
}
