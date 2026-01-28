import 'package:cloud_firestore/cloud_firestore.dart';

/// Address model for location information
class AddressModel {
  final String street;
  final String city;
  final String state;
  final String pincode;
  final String country;
  final Coordinates? coordinates;
  final String? landmark;

  const AddressModel({
    required this.street,
    required this.city,
    required this.state,
    required this.pincode,
    required this.country,
    this.coordinates,
    this.landmark,
  });

  factory AddressModel.fromMap(Map<String, dynamic> map) {
    return AddressModel(
      street: map['street'] ?? '',
      city: map['city'] ?? '',
      state: map['state'] ?? '',
      pincode: map['pincode'] ?? '',
      country: map['country'] ?? '',
      coordinates: map['coordinates'] != null
          ? Coordinates.fromMap(map['coordinates'])
          : null,
      landmark: map['landmark'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'street': street,
      'city': city,
      'state': state,
      'pincode': pincode,
      'country': country,
      'coordinates': coordinates?.toMap(),
      'landmark': landmark,
    };
  }

  String get fullAddress {
    final parts = [street, city, state, pincode, country];
    return parts.where((part) => part.isNotEmpty).join(', ');
  }

  String get shortAddress {
    return '$city, $state';
  }

  AddressModel copyWith({
    String? street,
    String? city,
    String? state,
    String? pincode,
    String? country,
    Coordinates? coordinates,
    String? landmark,
  }) {
    return AddressModel(
      street: street ?? this.street,
      city: city ?? this.city,
      state: state ?? this.state,
      pincode: pincode ?? this.pincode,
      country: country ?? this.country,
      coordinates: coordinates ?? this.coordinates,
      landmark: landmark ?? this.landmark,
    );
  }
}

class Coordinates {
  final double lat;
  final double lng;

  const Coordinates({required this.lat, required this.lng});

  factory Coordinates.fromMap(Map<String, dynamic> map) {
    return Coordinates(
      lat: (map['lat'] ?? 0.0).toDouble(),
      lng: (map['lng'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {'lat': lat, 'lng': lng};
  }

  Coordinates copyWith({double? lat, double? lng}) {
    return Coordinates(lat: lat ?? this.lat, lng: lng ?? this.lng);
  }
}
