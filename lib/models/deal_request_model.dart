class DealRequestModel {
  final String id;
  final String customerId;
  final String brokerId;
  final String propertyId;
  final String status;
  final String initialMessage;
  final double? dealAmount;
  final DateTime createdAt;
  final DateTime updatedAt;

  final String? customerName;
  final String? customerPhone;
  final String? customerBusinessType;
  final String? propertyTitle;
  final String? propertyAddress;

  DealRequestModel({
    required this.id,
    required this.customerId,
    required this.brokerId,
    required this.propertyId,
    required this.status,
    required this.initialMessage,
    this.dealAmount,
    required this.createdAt,
    required this.updatedAt,
    this.customerName,
    this.customerPhone,
    this.customerBusinessType,
    this.propertyTitle,
    this.propertyAddress,
  });

  factory DealRequestModel.fromJson(Map<String, dynamic> json) {
    return DealRequestModel(
      id: json['id'] as String,
      customerId: json['customer_id'] as String,
      brokerId: json['broker_id'] as String,
      propertyId: json['property_id'] as String,
      status: json['status'] as String,
      initialMessage: json['initial_message'] as String,
      dealAmount: (json['deal_amount'] as num?)?.toDouble(),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      customerName: json['customer_name'] as String?,
      customerPhone: json['customer_phone'] as String?,
      customerBusinessType: json['customer_business_type'] as String?,
      propertyTitle: json['property_title'] as String?,
      propertyAddress: json['property_address'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customer_id': customerId,
      'broker_id': brokerId,
      'property_id': propertyId,
      'status': status,
      'initial_message': initialMessage,
      'deal_amount': dealAmount,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  bool get isPending => status == 'pending';
  bool get isInProgress => status == 'in_progress';
  bool get isCompleted => status == 'completed';
  bool get isCancelled => status == 'cancelled';
}
