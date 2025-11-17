class AttributeModel {
  final String id;
  final String name;
  final String code;
  final String type;
  final bool isActive;

  AttributeModel({
    required this.id,
    required this.name,
    required this.code,
    required this.type,
    required this.isActive,
  });

  factory AttributeModel.fromJson(Map<String, dynamic> json) {
    return AttributeModel(
      id: json["_id"] ?? "",
      name: json["name"] ?? "",
      code: json["code"] ?? "",
      type: json["type"] ?? "",
      isActive: json["isActive"] ?? false,
    );
  }
}
