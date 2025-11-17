class MainOptionModel {
  final String valueId;
  final String label;
  final Map<String, dynamic>? meta;
  final String? sampleImageUrl;
  final int totalStock;
  final List<String> variantIds;

  MainOptionModel({
    required this.valueId,
    required this.label,
    this.meta,
    this.sampleImageUrl,
    required this.totalStock,
    required this.variantIds,
  });

  factory MainOptionModel.fromJson(Map<String, dynamic> json) {
    return MainOptionModel(
      valueId: json["valueId"] ?? "",
      label: json["label"] ?? "",
      meta: json["meta"],
      sampleImageUrl: json["sampleImageUrl"],
      totalStock: json["totalStock"] ?? 0,
      variantIds: (json["variantIds"] as List? ?? [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}
