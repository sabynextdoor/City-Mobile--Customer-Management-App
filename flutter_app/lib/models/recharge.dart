import 'package:uuid/uuid.dart';

class Recharge {
  String id;
  String customerName;
  String customerPhone;
  String provider;
  String type;
  String planName;
  double amount;
  String validity;
  String transactionId;
  String status;
  String dateTaken;
  String notes;
  String createdAt;
  String updatedAt;

  Recharge({
    String? id,
    this.customerName = '',
    this.customerPhone = '',
    this.provider = 'Jio',
    this.type = 'Prepaid',
    this.planName = '',
    this.amount = 0,
    this.validity = '',
    this.transactionId = '',
    this.status = 'Success',
    this.notes = '',
    String? dateTaken,
    String? createdAt,
    this.updatedAt = '',
  })  : id = id ?? const Uuid().v4(),
        dateTaken = dateTaken ?? DateTime.now().toIso8601String(),
        createdAt = createdAt ?? DateTime.now().toIso8601String();

  Map<String, dynamic> toMap() => {
    'id': id, 'customer_name': customerName, 'customer_phone': customerPhone,
    'provider': provider, 'type': type, 'plan_name': planName,
    'amount': amount, 'validity': validity, 'transaction_id': transactionId,
    'status': status, 'notes': notes, 'date_taken': dateTaken,
    'created_at': createdAt, 'updated_at': updatedAt,
  };

  factory Recharge.fromMap(Map<String, dynamic> m) => Recharge(
    id: m['id'], customerName: m['customer_name'] ?? '',
    customerPhone: m['customer_phone'] ?? '',
    provider: m['provider'] ?? 'Jio', type: m['type'] ?? 'Prepaid',
    planName: m['plan_name'] ?? '', amount: (m['amount'] ?? 0).toDouble(),
    validity: m['validity'] ?? '', transactionId: m['transaction_id'] ?? '',
    status: m['status'] ?? 'Success', notes: m['notes'] ?? '',
    dateTaken: m['date_taken'] ?? '', createdAt: m['created_at'],
    updatedAt: m['updated_at'] ?? '',
  );
}
