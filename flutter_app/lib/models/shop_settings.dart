class ShopSettings {
  String id;
  String shopName;
  String ownerName;
  String phoneNumber;
  String address;
  String email;
  String upiId;
  String gstin;
  String invoiceFooterMessage;
  String termsAndConditions;
  String updatedAt;

  ShopSettings({
    this.id = '1',
    this.shopName = 'CITY MOBILE',
    this.ownerName = '',
    this.phoneNumber = '',
    this.address = '',
    this.email = '',
    this.upiId = '',
    this.gstin = '',
    this.invoiceFooterMessage = 'Thank you for your business.',
    this.termsAndConditions = 'Warranty covers replaced parts for 30 days. Physical damage not covered.',
    this.updatedAt = '',
  });

  String get phone => phoneNumber;
  String get city => address.split(',').length > 1 ? address.split(',').last.trim() : '';

  ShopSettings copyWith({
    String? shopName,
    String? ownerName,
    String? phoneNumber,
    String? address,
    String? email,
    String? upiId,
    String? gstin,
    String? invoiceFooterMessage,
    String? termsAndConditions,
  }) {
    return ShopSettings(
      id: id,
      shopName: shopName ?? this.shopName,
      ownerName: ownerName ?? this.ownerName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      address: address ?? this.address,
      email: email ?? this.email,
      upiId: upiId ?? this.upiId,
      gstin: gstin ?? this.gstin,
      invoiceFooterMessage: invoiceFooterMessage ?? this.invoiceFooterMessage,
      termsAndConditions: termsAndConditions ?? this.termsAndConditions,
      updatedAt: updatedAt,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id, 'shop_name': shopName, 'owner_name': ownerName,
    'phone_number': phoneNumber, 'address': address, 'email': email,
    'upi_id': upiId, 'gstin': gstin, 'invoice_footer_message': invoiceFooterMessage,
    'terms_and_conditions': termsAndConditions, 'updated_at': updatedAt,
  };

  factory ShopSettings.fromMap(Map<String, dynamic> m) => ShopSettings(
    id: m['id']?.toString() ?? '1',
    shopName: m['shop_name'] ?? 'CITY MOBILE',
    ownerName: m['owner_name'] ?? '',
    phoneNumber: m['phone_number'] ?? '',
    address: m['address'] ?? '',
    email: m['email'] ?? '',
    upiId: m['upi_id'] ?? '',
    gstin: m['gstin'] ?? '',
    invoiceFooterMessage: m['invoice_footer_message'] ?? 'Thank you for your business.',
    termsAndConditions: m['terms_and_conditions'] ?? '',
    updatedAt: m['updated_at'] ?? '',
  );
}
