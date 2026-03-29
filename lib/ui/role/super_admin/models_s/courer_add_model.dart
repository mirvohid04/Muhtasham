class CourerAddModel {
  String? name;
  String? username;
  String? phoneNumber;
  String? password;
  String? courierType;
  String? vehicleNumber;
  String? carModel;

  CourerAddModel(
      {this.name, this.username, this.phoneNumber, this.password, this.courierType, this.vehicleNumber, this.carModel});

  CourerAddModel copyWith(
      {String? name, String? username, String? phoneNumber, String? password, String? courierType, String? vehicleNumber, String? carModel}) =>
      CourerAddModel(name: name ?? this.name,
          username: username ?? this.username,
          phoneNumber: phoneNumber ?? this.phoneNumber,
          password: password ?? this.password,
          courierType: courierType ?? this.courierType,
          vehicleNumber: vehicleNumber ?? this.vehicleNumber,
          carModel: carModel ?? this.carModel);

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map["name"] = name;
    map["username"] = username;
    map["phoneNumber"] = phoneNumber;
    map["password"] = password;
    map["courierType"] = courierType;
    map["vehicleNumber"] = vehicleNumber;
    map["carModel"] = carModel;
    return map;
  }

  CourerAddModel.fromJson(dynamic json){
    name = json["name"];
    username = json["username"];
    phoneNumber = json["phoneNumber"];
    password = json["password"];
    courierType = json["courierType"];
    vehicleNumber = json["vehicleNumber"];
    carModel = json["carModel"];
  }
}