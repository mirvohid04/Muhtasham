class Promotion {
  final String id;
  final String title;
  final double discountPercentage;
  final double fixedDiscountAmount;
  final String? startDate;
  final String? endDate;
  final bool active;

  Promotion({
    required this.id,
    required this.title,
    required this.discountPercentage,
    required this.fixedDiscountAmount,
    this.startDate,
    this.endDate,
    required this.active,
  });

  factory Promotion.fromJson(Map<String, dynamic> json) {
    return Promotion(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      discountPercentage: _toDouble(json['discountPercentage']),
      fixedDiscountAmount: _toDouble(json['fixedDiscountAmount']),
      startDate: json['startDate']?.toString(),
      endDate: json['endDate']?.toString(),
      active: json['active'] == true,
    );
  }

  // Yordamchi metod - turli tipdagi qiymatlarni double ga o'tkazish
  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
}

class PromotionPage {
  final List<Promotion> content;
  final int size;
  final int number;
  final int totalElements;
  final int totalPages;

  PromotionPage({
    required this.content,
    required this.size,
    required this.number,
    required this.totalElements,
    required this.totalPages,
  });

  factory PromotionPage.fromJson(Map<String, dynamic> json) {
    // ❌ Eski: json['page'] kalitini qidirish
    // ✅ Yangi: to'g'ridan-to'g'ri json'dan olish

    return PromotionPage(
      content: (json['content'] as List? ?? [])
          .map((e) => Promotion.fromJson(e as Map<String, dynamic>))
          .toList(),
      size: _toInt(json['size']),
      number: _toInt(json['number']),
      totalElements: _toInt(json['totalElements']),
      totalPages: _toInt(json['totalPages']),
    );
  }

  // Yordamchi metod
  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}