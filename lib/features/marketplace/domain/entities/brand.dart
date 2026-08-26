import 'marketplace_enums.dart';

class Brand {
  final String id;
  final String name;
  final String logo;
  final String description;
  final SellerVerificationStatus verificationStatus;

  const Brand({
    required this.id,
    required this.name,
    required this.logo,
    required this.description,
    this.verificationStatus = SellerVerificationStatus.verified,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'logo': logo,
      'description': description,
      'verificationStatus': verificationStatus.name,
    };
  }

  factory Brand.fromJson(Map<String, dynamic> json) {
    return Brand(
      id: json['id'] as String,
      name: json['name'] as String,
      logo: json['logo'] as String? ?? '',
      description: json['description'] as String? ?? '',
      verificationStatus: SellerVerificationStatus.values.firstWhere(
        (e) => e.name == json['verificationStatus'],
        orElse: () => SellerVerificationStatus.verified,
      ),
    );
  }
}
