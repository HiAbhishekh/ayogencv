import 'package:cloud_firestore/cloud_firestore.dart';

/// Pricing model for handling prices and currency
class PricingModel {
  final double basePrice;
  final String currency;
  final PriceRange? priceRange;
  final List<Discount> discounts;
  final double? tax;
  final double? serviceFee;

  const PricingModel({
    required this.basePrice,
    this.currency = 'USD',
    this.priceRange,
    this.discounts = const [],
    this.tax,
    this.serviceFee,
  });

  factory PricingModel.fromMap(Map<String, dynamic> map) {
    return PricingModel(
      basePrice: (map['basePrice'] ?? 0.0).toDouble(),
      currency: map['currency'] ?? 'USD',
      priceRange: map['priceRange'] != null
          ? PriceRange.fromMap(map['priceRange'])
          : null,
      discounts: (map['discounts'] as List<dynamic>? ?? [])
          .map((d) => Discount.fromMap(d))
          .toList(),
      tax: map['tax']?.toDouble(),
      serviceFee: map['serviceFee']?.toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'basePrice': basePrice,
      'currency': currency,
      'priceRange': priceRange?.toMap(),
      'discounts': discounts.map((d) => d.toMap()).toList(),
      'tax': tax,
      'serviceFee': serviceFee,
    };
  }

  double get totalPrice {
    double total = basePrice;
    if (tax != null) total += tax!;
    if (serviceFee != null) total += serviceFee!;
    return total;
  }

  double get discountedPrice {
    double total = totalPrice;
    for (final discount in discounts) {
      total = discount.applyDiscount(total);
    }
    return total;
  }

  String get formattedPrice {
    return '${currency} ${basePrice.toStringAsFixed(2)}';
  }

  String get formattedTotalPrice {
    return '${currency} ${totalPrice.toStringAsFixed(2)}';
  }

  PricingModel copyWith({
    double? basePrice,
    String? currency,
    PriceRange? priceRange,
    List<Discount>? discounts,
    double? tax,
    double? serviceFee,
  }) {
    return PricingModel(
      basePrice: basePrice ?? this.basePrice,
      currency: currency ?? this.currency,
      priceRange: priceRange ?? this.priceRange,
      discounts: discounts ?? this.discounts,
      tax: tax ?? this.tax,
      serviceFee: serviceFee ?? this.serviceFee,
    );
  }
}

class PriceRange {
  final double min;
  final double max;

  const PriceRange({required this.min, required this.max});

  factory PriceRange.fromMap(Map<String, dynamic> map) {
    return PriceRange(
      min: (map['min'] ?? 0.0).toDouble(),
      max: (map['max'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {'min': min, 'max': max};
  }

  String get formattedRange {
    return '\$${min.toStringAsFixed(2)} - \$${max.toStringAsFixed(2)}';
  }

  PriceRange copyWith({double? min, double? max}) {
    return PriceRange(min: min ?? this.min, max: max ?? this.max);
  }
}

class Discount {
  final String type; // 'percentage' or 'fixed'
  final double value;
  final String? description;
  final DateTime? validUntil;
  final Map<String, dynamic>? conditions;

  const Discount({
    required this.type,
    required this.value,
    this.description,
    this.validUntil,
    this.conditions,
  });

  factory Discount.fromMap(Map<String, dynamic> map) {
    return Discount(
      type: map['type'] ?? 'percentage',
      value: (map['value'] ?? 0.0).toDouble(),
      description: map['description'],
      validUntil: map['validUntil'] != null
          ? (map['validUntil'] as Timestamp).toDate()
          : null,
      conditions: map['conditions'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'value': value,
      'description': description,
      'validUntil': validUntil != null ? Timestamp.fromDate(validUntil!) : null,
      'conditions': conditions,
    };
  }

  double applyDiscount(double price) {
    if (type == 'percentage') {
      return price * (1 - value / 100);
    } else {
      return (price - value).clamp(0, double.infinity);
    }
  }

  bool get isValid {
    if (validUntil == null) return true;
    return DateTime.now().isBefore(validUntil!);
  }

  String get formattedValue {
    if (type == 'percentage') {
      return '${value.toStringAsFixed(0)}%';
    } else {
      return '\$${value.toStringAsFixed(2)}';
    }
  }

  Discount copyWith({
    String? type,
    double? value,
    String? description,
    DateTime? validUntil,
    Map<String, dynamic>? conditions,
  }) {
    return Discount(
      type: type ?? this.type,
      value: value ?? this.value,
      description: description ?? this.description,
      validUntil: validUntil ?? this.validUntil,
      conditions: conditions ?? this.conditions,
    );
  }
}
