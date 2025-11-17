class BannerModel {
  final String? id;
  final String? title;
  final String? subtitle;
  final String? description;
  final String? imageUrl;
  final String? linkUrl;
  final int? position;
  final bool? isActive;
  final DateTime? startDate;
  final DateTime? endDate;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  BannerModel({
    this.id,
    this.title,
    this.subtitle,
    this.description,
    this.imageUrl,
    this.linkUrl,
    this.position,
    this.isActive,
    this.startDate,
    this.endDate,
    this.createdAt,
    this.updatedAt,
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    return BannerModel(
      id: json['_id'],
      title: json['title'],
      subtitle: json['subtitle'],
      description: json['description'],
      imageUrl: json['imageUrl'],
      linkUrl: json['linkUrl'],
      position: json['position'],
      isActive: json['isActive'],
      startDate: _parseDate(json['startDate']),
      endDate: _parseDate(json['endDate']),
      createdAt: _parseDate(json['createdAt']),
      updatedAt: _parseDate(json['updatedAt']),
    );
  }

  /// ---------- TO JSON ----------
  Map<String, dynamic> toJson() {
    return {
      "_id": id,
      "title": title,
      "subtitle": subtitle,
      "description": description,
      "imageUrl": imageUrl,
      "linkUrl": linkUrl,
      "position": position,
      "isActive": isActive,
      "startDate": startDate?.toIso8601String(),
      "endDate": endDate?.toIso8601String(),
      "createdAt": createdAt?.toIso8601String(),
      "updatedAt": updatedAt?.toIso8601String(),
    };
  }

  /// ---------- COPY WITH ----------
  BannerModel copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? description,
    String? imageUrl,
    String? linkUrl,
    int? position,
    bool? isActive,
    DateTime? startDate,
    DateTime? endDate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BannerModel(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      linkUrl: linkUrl ?? this.linkUrl,
      position: position ?? this.position,
      isActive: isActive ?? this.isActive,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

DateTime? _parseDate(dynamic value) {
  if (value == null) return null;
  try {
    return DateTime.parse(value.toString());
  } catch (_) {
    return null;
  }
}

class BannerPagination {
  final List<BannerModel> items;
  final int page;
  final int limit;
  final int total;
  final int pages;
  final bool hasPrev;
  final bool hasNext;
  final int? prevPage;
  final int? nextPage;

  BannerPagination({
    required this.items,
    required this.page,
    required this.limit,
    required this.total,
    required this.pages,
    required this.hasPrev,
    required this.hasNext,
    required this.prevPage,
    required this.nextPage,
  });

  factory BannerPagination.fromJson(Map<String, dynamic> json) {
    return BannerPagination(
      items: (json["items"] as List)
          .map((e) => BannerModel.fromJson(e))
          .toList(),
      page: json["meta"]["page"],
      limit: json["meta"]["limit"],
      total: json["meta"]["total"],
      pages: json["meta"]["pages"],
      hasPrev: json["meta"]["hasPrev"],
      hasNext: json["meta"]["hasNext"],
      prevPage: json["meta"]["prevPage"],
      nextPage: json["meta"]["nextPage"],
    );
  }
}
