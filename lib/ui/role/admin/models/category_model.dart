class Page {
  num? size;
  num? number;
  num? totalElements;
  num? totalPages;

  Page({this.size, this.number, this.totalElements, this.totalPages});

  factory Page.fromJson(dynamic json) => Page(
    size: json["size"],
    number: json["number"],
    totalElements: json["totalElements"],
    totalPages: json["totalPages"],
  );

  Map<String, dynamic> toJson() => {
    "size": size,
    "number": number,
    "totalElements": totalElements,
    "totalPages": totalPages,
  };
}

// Bitta kategoriya uchun model
class CategoryItem {
  String? id;
  String? name;
  String? imageUrl;
  int? sortOrder;
  bool? active;

  CategoryItem({this.id, this.name, this.imageUrl, this.sortOrder, this.active});

  factory CategoryItem.fromJson(dynamic json) => CategoryItem(
    id: json['id']?.toString(),
    name: json['name']?.toString(),
    imageUrl: json['imageUrl']?.toString(),
    sortOrder: json['sortOrder'] != null ? int.tryParse(json['sortOrder'].toString()) : null,
    active: json['active'] is bool ? json['active'] : json['active']?.toString() == 'true',
  );

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (id != null) map['id'] = id;
    if (name != null) map['name'] = name;
    if (imageUrl != null) map['imageUrl'] = imageUrl;
    if (sortOrder != null) map['sortOrder'] = sortOrder;
    if (active != null) map['active'] = active;
    return map;
  }

  @override
  String toString() => 'CategoryItem(id: $id, name: $name, sortOrder: $sortOrder)';
}

// Server javobi uchun wrapper
class CategoryResponse {
  bool? success;
  num? statusCode;
  String? message;
  CategoryData? data;

  CategoryResponse({this.success, this.statusCode, this.message, this.data});

  factory CategoryResponse.fromJson(dynamic json) => CategoryResponse(
    success: json["success"],
    statusCode: json["statusCode"],
    message: json["message"],
    data: json["data"] != null ? CategoryData.fromJson(json["data"]) : null,
  );
}

class CategoryData {
  List<CategoryItem>? content;
  Page? page;

  CategoryData({this.content, this.page});

  factory CategoryData.fromJson(dynamic json) => CategoryData(
    content: json["content"] != null
        ? (json["content"] as List)
        .map((e) => CategoryItem.fromJson(e))
        .toList()
        : [],
    page: json["page"] != null ? Page.fromJson(json["page"]) : null,
  );
}