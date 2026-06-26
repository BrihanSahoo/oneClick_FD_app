class DeliveryAddress {
  const DeliveryAddress({
    required this.id,
    required this.label,
    required this.addressLine,
    required this.city,
    required this.pincode,
    this.isDefault = false,
  });

  final String id;
  final String label;
  final String addressLine;
  final String city;
  final String pincode;
  final bool isDefault;

  DeliveryAddress copyWith({bool? isDefault}) {
    return DeliveryAddress(
      id: id,
      label: label,
      addressLine: addressLine,
      city: city,
      pincode: pincode,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  String get fullAddress => '$addressLine, $city - $pincode';

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'label': label,
        'addressLine': addressLine,
        'city': city,
        'pincode': pincode,
        'isDefault': isDefault,
      };

  factory DeliveryAddress.fromJson(Map<String, dynamic> json) {
    return DeliveryAddress(
      id: json['id'] as String? ?? '',
      label: json['label'] as String? ?? 'Home',
      addressLine: json['addressLine'] as String? ?? '',
      city: json['city'] as String? ?? '',
      pincode: json['pincode'] as String? ?? '',
      isDefault: json['isDefault'] as bool? ?? false,
    );
  }
}
