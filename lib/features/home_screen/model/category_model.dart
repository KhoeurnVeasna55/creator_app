class CategoryModel {
  final String id;
  final String name;
  final String? description;
  final String slug;
  final bool isActive;
  final String? imageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  CategoryModel({
    required this.id,
    required this.name,
    this.description,
    required this.slug,
    required this.isActive,
    this.imageUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json["_id"] ?? "",
      name: json["name"] ?? "",
      description: json["description"],
      slug: json["slug"] ?? "",
      isActive: json["isActive"] ?? false,
      imageUrl: json["imageUrl"],
      createdAt: DateTime.tryParse(json["createdAt"] ?? "") ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json["updatedAt"] ?? "") ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "_id": id,
      "name": name,
      "description": description,
      "slug": slug,
      "isActive": isActive,
      "imageUrl": imageUrl,
      "createdAt": createdAt.toIso8601String(),
      "updatedAt": updatedAt.toIso8601String(),
    };
  }
}

class CategoryState {
  final List<CategoryModel> items;
  final bool isLoading;
  final String? error;
  final int page;
  final int limit;
  final int total;
  final int pages;

  const CategoryState({
    required this.items,
    required this.isLoading,
    required this.error,
    required this.page,
    required this.limit,
    required this.total,
    required this.pages,
  });

  CategoryState copyWith({
    List<CategoryModel>? items,
    bool? isLoading,
    String? error,
    int? page,
    int? limit,
    int? total,
    int? pages,
  }) {
    return CategoryState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      page: page ?? this.page,
      limit: limit ?? this.limit,
      total: total ?? this.total,
      pages: pages ?? this.pages,
    );
  }

  factory CategoryState.initial() {
    return const CategoryState(
      items: [],
      isLoading: true,
      error: null,
      page: 1,
      limit: 10,
      total: 0,
      pages: 1,
    );
  }
}

class PaginatedCategory {
  final List<CategoryModel> items;
  final int page;
  final int limit;
  final int total;
  final int pages;

  PaginatedCategory({
    required this.items,
    required this.page,
    required this.limit,
    required this.total,
    required this.pages,
  });

  factory PaginatedCategory.fromJson(Map<String, dynamic> json) {
    return PaginatedCategory(
      items: (json["items"] as List<dynamic>)
          .map((e) => CategoryModel.fromJson(e))
          .toList(),
      page: json["page"] ?? 1,
      limit: json["limit"] ?? 10,
      total: json["total"] ?? 0,
      pages: json["pages"] ?? 1,
    );
  }
}
