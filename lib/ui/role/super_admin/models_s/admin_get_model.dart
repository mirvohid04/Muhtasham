class AdminGetModel {
  String? id;
  String? name;
  String? username;
  String? phoneNumber;
  String? status;
  List<String>? roles;

  AdminGetModel({
    this.id,
    this.name,
    this.username,
    this.phoneNumber,
    this.status,
    this.roles, required String password,
  });

  AdminGetModel.fromJson(dynamic json) {
    id          = json["id"];
    name        = json["name"];
    username    = json["username"];
    phoneNumber = json["phoneNumber"];
    status      = json["status"];
    roles       = json["roles"] != null
        ? List<String>.from(json["roles"])
        : [];
  }

  Map<String, dynamic> toJson() => {
    "id":          id,
    "name":        name,
    "username":    username,
    "phoneNumber": phoneNumber,
    "status":      status,
    "roles":       roles,
  };
}