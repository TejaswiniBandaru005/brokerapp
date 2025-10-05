class PropertyModel {
  final String id;
  final String brokerId;
  final String title;
  final String description;
  final String propertyType;
  final String address;
  final String city;
  final String state;
  final double latitude;
  final double longitude;
  final double? rentPrice;
  final double? salePrice;
  final double areaSqft;
  final String ownershipStatus;
  final String availabilityStatus;
  final List<String> images;
  final List<String> amenities;
  final Map<String, dynamic> nearbyFacilities;
  final DateTime createdAt;
  final DateTime updatedAt;

  PropertyModel({
    required this.id,
    required this.brokerId,
    required this.title,
    required this.description,
    required this.propertyType,
    required this.address,
    required this.city,
    required this.state,
    required this.latitude,
    required this.longitude,
    this.rentPrice,
    this.salePrice,
    required this.areaSqft,
    required this.ownershipStatus,
    required this.availabilityStatus,
    this.images = const [],
    this.amenities = const [],
    this.nearbyFacilities = const {},
    required this.createdAt,
    required this.updatedAt,
  });

  factory PropertyModel.fromJson(Map<String, dynamic> json) {
    return PropertyModel(
      id: json['id'] as String,
      brokerId: json['broker_id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      propertyType: json['property_type'] as String,
      address: json['address'] as String,
      city: json['city'] as String,
      state: json['state'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      rentPrice: (json['rent_price'] as num?)?.toDouble(),
      salePrice: (json['sale_price'] as num?)?.toDouble(),
      areaSqft: (json['area_sqft'] as num).toDouble(),
      ownershipStatus: json['ownership_status'] as String,
      availabilityStatus: json['availability_status'] as String,
      images: List<String>.from(json['images'] ?? []),
      amenities: List<String>.from(json['amenities'] ?? []),
      nearbyFacilities: Map<String, dynamic>.from(json['nearby_facilities'] ?? {}),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'broker_id': brokerId,
      'title': title,
      'description': description,
      'property_type': propertyType,
      'address': address,
      'city': city,
      'state': state,
      'latitude': latitude,
      'longitude': longitude,
      'rent_price': rentPrice,
      'sale_price': salePrice,
      'area_sqft': areaSqft,
      'ownership_status': ownershipStatus,
      'availability_status': availabilityStatus,
      'images': images,
      'amenities': amenities,
      'nearby_facilities': nearbyFacilities,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  String get priceDisplay {
    if (rentPrice != null) {
      return '₹${rentPrice!.toStringAsFixed(0)}/month';
    } else if (salePrice != null) {
      return '₹${salePrice!.toStringAsFixed(0)}';
    }
    return 'Price on request';
  }
}
