class Page {
  num? size;
  num? number;
  num? totalElements;
  num? totalPages;

  Page({this.size, this.number, this.totalElements, this.totalPages});

  Map<String, dynamic> toJson() => {
    "size": size,
    "number": number,
    "totalElements": totalElements,
    "totalPages": totalPages,
  };

  Page.fromJson(dynamic json) {
    size = json["size"];
    number = json["number"];
    totalElements = json["totalElements"];
    totalPages = json["totalPages"];
  }
}

class Data {
  List<dynamic>? contentList;
  Page? page;

  Data({this.contentList, this.page});

  Map<String, dynamic> toJson() => {
    "content": contentList,
    "page": page?.toJson(),
  };

  // ✅ BUG FIX: contentList to'ldirilmayotgan edi
  Data.fromJson(dynamic json) {
    if (json["content"] != null) {
      contentList = List<dynamic>.from(json["content"]);
    } else {
      contentList = [];
    }
    page = json["page"] != null ? Page.fromJson(json["page"]) : null;
  }
}

class ProductModel {
  bool? success;
  num? statusCode;
  String? timestamp;
  String? path;
  String? method;
  String? message;
  Data? data;
  dynamic meta;

  ProductModel({
    this.success,
    this.statusCode,
    this.timestamp,
    this.path,
    this.method,
    this.message,
    this.data,
    this.meta,
  });

  Map<String, dynamic> toJson() => {
    "success": success,
    "statusCode": statusCode,
    "timestamp": timestamp,
    "path": path,
    "method": method,
    "message": message,
    "data": data?.toJson(),
    "meta": meta,
  };

  ProductModel.fromJson(dynamic json) {
    success = json["success"];
    statusCode = json["statusCode"];
    timestamp = json["timestamp"];
    path = json["path"];
    method = json["method"];
    message = json["message"];
    data = json["data"] != null ? Data.fromJson(json["data"]) : null;
    meta = json["meta"];
  }
}