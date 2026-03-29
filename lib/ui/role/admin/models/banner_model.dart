// banner_model.dart
class BannerModel {
  final String? id;
  final String title;
  final String? imageUrl;
  final int sortOrder;
  final String expiresAt;
  final bool? isActive;  // Sizning modelingizda isActive

  BannerModel({
    this.id,
    required this.title,
    this.imageUrl,
    required this.sortOrder,
    required this.expiresAt,
    this.isActive,
  });

  // Serverga yuborish uchun (POST/PUT) - BACKEND KUTAYOTGAN NOMLAR
  Map<String, dynamic> toJson() => {
    'title': title,
    'sortOrder': sortOrder,
    'expiresAt': expiresAt,
    'active': isActive,  // ✅ MUHIM: isActive emas, 'active' deb yuborish kerak!
    if (imageUrl != null && imageUrl!.isNotEmpty) 'imageUrl': imageUrl,
  };

  // Serverdan olish uchun (GET) - BACKEND QAYTARADIGAN NOMLAR
  factory BannerModel.fromJson(Map<String, dynamic> json) {
    return BannerModel(
      id: json['id']?.toString(),
      title: json['title'] ?? '',
      imageUrl: json['imageUrl'],
      sortOrder: json['sortOrder'] is int ? json['sortOrder'] : 0,
      expiresAt: json['expiresAt'] ?? '',
      isActive: json['active'] ?? false,  // ✅ MUHIM: 'active' ni o'qish
    );
  }
}