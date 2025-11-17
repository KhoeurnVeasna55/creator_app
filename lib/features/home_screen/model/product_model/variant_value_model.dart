class VariantValue {
  final String id;
  final String label;
  final String value;
  final Map<String, dynamic>? meta;

  VariantValue({
    required this.id,
    required this.label,
    required this.value,
    this.meta,
  });

  factory VariantValue.fromJson(Map<String, dynamic> json) {
    return VariantValue(
      id: json["_id"] ?? "",
      label: json["label"] ?? "",
      value: json["value"] ?? "",
      meta: json["meta"],
    );
  }
}
