import 'package:uuid/uuid.dart';

class ServiceRecord {
  String id;
  String orderNumber;
  String customerId;
  String customerName;
  String customerPhone;
  String serviceUsed;
  String serviceDescription;
  String deviceModel;
  String dateTaken;
  String dateDelivered;
  double paymentAmount;
  String paymentStatus;
  String paymentMethod;
  String status;
  String notes;
  String createdAt;
  String updatedAt;

  ServiceRecord({
    String? id,
    this.orderNumber = '',
    this.customerId = '',
    this.customerName = '',
    this.customerPhone = '',
    this.serviceUsed = '',
    this.serviceDescription = '',
    this.deviceModel = '',
    String? dateTaken,
    this.dateDelivered = '',
    this.paymentAmount = 0,
    this.paymentStatus = 'Pending',
    this.paymentMethod = 'Cash',
    this.status = 'Received',
    this.notes = '',
    String? createdAt,
    this.updatedAt = '',
  })  : id = id ?? const Uuid().v4(),
        dateTaken = dateTaken ?? DateTime.now().toIso8601String(),
        createdAt = createdAt ?? DateTime.now().toIso8601String();

  double get totalPaid => paymentStatus == 'Paid' ? paymentAmount : 0;
  double get balance => paymentStatus == 'Paid' ? 0 : paymentAmount;

  ServiceRecord copyWith({
    String? orderNumber,
    String? customerId,
    String? customerName,
    String? customerPhone,
    String? serviceUsed,
    String? serviceDescription,
    String? deviceModel,
    String? dateTaken,
    String? dateDelivered,
    double? paymentAmount,
    String? paymentStatus,
    String? paymentMethod,
    String? status,
    String? notes,
  }) {
    return ServiceRecord(
      id: id,
      orderNumber: orderNumber ?? this.orderNumber,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      serviceUsed: serviceUsed ?? this.serviceUsed,
      serviceDescription: serviceDescription ?? this.serviceDescription,
      deviceModel: deviceModel ?? this.deviceModel,
      dateTaken: dateTaken ?? this.dateTaken,
      dateDelivered: dateDelivered ?? this.dateDelivered,
      paymentAmount: paymentAmount ?? this.paymentAmount,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id, 'order_number': orderNumber, 'customer_id': customerId,
    'customer_name': customerName, 'customer_phone': customerPhone,
    'service_used': serviceUsed, 'service_description': serviceDescription,
    'device_model': deviceModel, 'date_taken': dateTaken,
    'date_delivered': dateDelivered, 'payment_amount': paymentAmount,
    'payment_status': paymentStatus, 'payment_method': paymentMethod,
    'status': status, 'notes': notes,
    'created_at': createdAt, 'updated_at': updatedAt,
  };

  factory ServiceRecord.fromMap(Map<String, dynamic> m) => ServiceRecord(
    id: m['id'], orderNumber: m['order_number'] ?? '',
    customerId: m['customer_id'] ?? '', customerName: m['customer_name'] ?? '',
    customerPhone: m['customer_phone'] ?? '',
    serviceUsed: m['service_used'] ?? '',
    serviceDescription: m['service_description'] ?? '',
    deviceModel: m['device_model'] ?? '',
    dateTaken: m['date_taken'] ?? '', dateDelivered: m['date_delivered'] ?? '',
    paymentAmount: (m['payment_amount'] ?? 0).toDouble(),
    paymentStatus: m['payment_status'] ?? 'Pending',
    paymentMethod: m['payment_method'] ?? 'Cash',
    status: m['status'] ?? 'Received', notes: m['notes'] ?? '',
    createdAt: m['created_at'], updatedAt: m['updated_at'] ?? '',
  );
}
