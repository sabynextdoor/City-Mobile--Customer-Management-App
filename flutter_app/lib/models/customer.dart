import 'package:uuid/uuid.dart';

class Customer {
  String id;
  String customerId;
  String name;
  String phone;
  String alternatePhone;
  String address;
  String notes;
  String createdAt;
  String updatedAt;

  Customer({
    String? id,
    this.customerId = '',
    this.name = '',
    this.phone = '',
    this.alternatePhone = '',
    this.address = '',
    this.notes = '',
    String? createdAt,
    this.updatedAt = '',
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now().toIso8601String();

  Map<String, dynamic> toMap() => {
    'id': id, 'customer_id': customerId, 'name': name, 'phone': phone,
    'alternate_phone': alternatePhone, 'address': address, 'notes': notes,
    'created_at': createdAt, 'updated_at': updatedAt,
  };

  factory Customer.fromMap(Map<String, dynamic> m) => Customer(
    id: m['id'], customerId: m['customer_id'] ?? '', name: m['name'] ?? '',
    phone: m['phone'] ?? '', alternatePhone: m['alternate_phone'] ?? '',
    address: m['address'] ?? '', notes: m['notes'] ?? '',
    createdAt: m['created_at'], updatedAt: m['updated_at'] ?? '',
  );
}