class Content {
  String? id;
  String? title;
  num? discountPercentage;
  num? fixedDiscountAmount;
  String? startDate;
  String? endDate;
  bool? active;

  Content(
      {this.id, this.title, this.discountPercentage, this.fixedDiscountAmount, this.startDate, this.endDate, this.active});

  Content copyWith(
      {String? id, String? title, num? discountPercentage, num? fixedDiscountAmount, String? startDate, String? endDate, bool? active}) =>
      Content(id: id ?? this.id,
          title: title ?? this.title,
          discountPercentage: discountPercentage ?? this.discountPercentage,
          fixedDiscountAmount: fixedDiscountAmount ?? this.fixedDiscountAmount,
          startDate: startDate ?? this.startDate,
          endDate: endDate ?? this.endDate,
          active: active ?? this.active);

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map["id"] = id;
    map["title"] = title;
    map["discountPercentage"] = discountPercentage;
    map["fixedDiscountAmount"] = fixedDiscountAmount;
    map["startDate"] = startDate;
    map["endDate"] = endDate;
    map["active"] = active;
    return map;
  }

  Content.fromJson(dynamic json){
    id = json["id"];
    title = json["title"];
    discountPercentage = json["discountPercentage"];
    fixedDiscountAmount = json["fixedDiscountAmount"];
    startDate = json["startDate"];
    endDate = json["endDate"];
    active = json["active"];
  }
}

class Page {
  num? size;
  num? number;
  num? totalElements;
  num? totalPages;

  Page({this.size, this.number, this.totalElements, this.totalPages});

  Page copyWith(
      {num? size, num? number, num? totalElements, num? totalPages}) =>
      Page(size: size ?? this.size,
          number: number ?? this.number,
          totalElements: totalElements ?? this.totalElements,
          totalPages: totalPages ?? this.totalPages);

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map["size"] = size;
    map["number"] = number;
    map["totalElements"] = totalElements;
    map["totalPages"] = totalPages;
    return map;
  }

  Page.fromJson(dynamic json){
    size = json["size"];
    number = json["number"];
    totalElements = json["totalElements"];
    totalPages = json["totalPages"];
  }
}

class Data {
  List<Content>? contentList;
  Page? page;

  Data({this.contentList, this.page});

  Data copyWith({List<Content>? contentList, Page? page}) =>
      Data(contentList: contentList ?? this.contentList,
          page: page ?? this.page);

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (contentList != null) {
      map["content"] = contentList?.map((v) => v.toJson()).toList();
    }
    if (page != null) {
      map["page"] = page?.toJson();
    }
    return map;
  }

  Data.fromJson(dynamic json){
    if (json["content"] != null) {
      contentList = [];
      json["content"].forEach((v) {
        contentList?.add(Content.fromJson(v));
      });
    }
    page = json["page"] != null ? Page.fromJson(json["page"]) : null;
  }
}

class PromationModels {
  bool? success;
  num? statusCode;
  String? timestamp;
  String? path;
  String? method;
  String? message;
  Data? data;
  dynamic meta;

  PromationModels(
      {this.success, this.statusCode, this.timestamp, this.path, this.method, this.message, this.data, this.meta});

  PromationModels copyWith(
      {bool? success, num? statusCode, String? timestamp, String? path, String? method, String? message, Data? data, dynamic meta}) =>
      PromationModels(success: success ?? this.success,
          statusCode: statusCode ?? this.statusCode,
          timestamp: timestamp ?? this.timestamp,
          path: path ?? this.path,
          method: method ?? this.method,
          message: message ?? this.message,
          data: data ?? this.data,
          meta: meta ?? this.meta);

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map["success"] = success;
    map["statusCode"] = statusCode;
    map["timestamp"] = timestamp;
    map["path"] = path;
    map["method"] = method;
    map["message"] = message;
    if (data != null) {
      map["data"] = data?.toJson();
    }
    map["meta"] = meta;
    return map;
  }

  PromationModels.fromJson(dynamic json){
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