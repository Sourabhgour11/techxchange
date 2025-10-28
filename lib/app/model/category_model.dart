class CategoryModel {
  final int categoryId;
  final String categoryName;
  final String image;
  final String createTime;

  CategoryModel({
    required this.categoryId,
    required this.categoryName,
    required this.image,
    required this.createTime,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      categoryId: json['category_id'] ?? 0,
      categoryName: json['category_name'] ?? '',
      image: json['image'] ?? '',
      createTime: json['createtime'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category_id': categoryId,
      'category_name': categoryName,
      'image': image,
      'createtime': createTime,
    };
  }

  @override
  String toString() {
    return 'CategoryModel(categoryId: $categoryId, categoryName: $categoryName, image: $image, createTime: $createTime)';
  }
}

class CategoryResponse {
  final bool success;
  final List<String> messages;
  final List<CategoryModel> categories;

  CategoryResponse({
    required this.success,
    required this.messages,
    required this.categories,
  });

  factory CategoryResponse.fromJson(Map<String, dynamic> json) {
    return CategoryResponse(
      success: json['success'] ?? false,
      messages: (json['msg'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      categories: (json['categories_arr'] as List<dynamic>?)
          ?.map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'msg': messages,
      'categories_arr': categories.map((e) => e.toJson()).toList(),
    };
  }
}
