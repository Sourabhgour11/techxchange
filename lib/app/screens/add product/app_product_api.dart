import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../utilities/app_api_url.dart';
import '../../utilities/app_localstorage.dart';

class AppProductApi {
  /// Add a new category using multipart/form-data
  /// Payload: category_name
  /// Returns a list of category names from the server response when available,
  /// otherwise returns a single-item list with the submitted name.
  static Future<List<String>> addCategory(String categoryName) async {
    final uri = Uri.parse(AppApiUrl.addCategory);
    final request = http.MultipartRequest('POST', uri)
      ..fields['category_name'] = categoryName;

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('addCategory failed: HTTP ${response.statusCode}');
    }

    try {
      final body = jsonDecode(response.body);

      // Common patterns: { success: true, data: [...] } or { category_name: '...' }
      if (body is Map<String, dynamic>) {
        // Attempt to extract an array of category names
        final dynamic data =
            body['data'] ?? body['categories'] ?? body['category_name'];
        if (data is List) {
          return data.map((e) => e.toString()).toList();
        }
        if (data is String) {
          return [data];
        }
      }
      // Fallback: return submitted value
      return [categoryName];
    } catch (_) {
      // If response isn't JSON or unexpected, fallback to the submitted value
      return [categoryName];
    }
  }

  /// Add a new category and attempt to return its category_id
  static Future<String> addCategoryReturnId(String categoryName) async {
    print('addCategory Api Calling : $categoryName');
    final uri = Uri.parse(AppApiUrl.addCategory);
    final String token = await AppLocalStorage.getUserToken();
    final request = http.MultipartRequest('POST', uri)
      ..headers.addAll({
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      })
      ..fields['category_name'] = categoryName;

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'addCategoryReturnId failed: HTTP ${response.statusCode}',
      );
    }
    try {
      final body = jsonDecode(response.body);
      print('addCategoryReturnId response: $body');
      // Try common places where an id might be present
      if (body is Map<String, dynamic>) {
        // 1) class_data map (observed in your response)
        final dynamic classData = body['class_data'];
        if (classData is Map<String, dynamic>) {
          final dynamic id = classData['category_id'] ?? classData['id'];
          print('addCategoryReturnId class_data id: $id');
          if (id != null && id.toString().isNotEmpty) return id.toString();
        }

        // 2) data/category/category_data map
        final dynamic data =
            body['data'] ?? body['category'] ?? body['category_data'];
        if (data is Map<String, dynamic>) {
          final dynamic id = data['category_id'] ?? data['id'];
          print('addCategoryReturnId id: $id');
          if (id != null && id.toString().isNotEmpty) return id.toString();
        }

        // 3) category_data list
        if (body['category_data'] is List &&
            (body['category_data'] as List).isNotEmpty) {
          final dynamic first = (body['category_data'] as List).first;
          if (first is Map<String, dynamic>) {
            final dynamic id = first['category_id'] ?? first['id'];
            print('addCategoryReturnId id (list): $id');
            if (id != null && id.toString().isNotEmpty) return id.toString();
          }
        }

        // 4) class_data list (defensive)
        if (body['class_data'] is List &&
            (body['class_data'] as List).isNotEmpty) {
          final dynamic first = (body['class_data'] as List).first;
          if (first is Map<String, dynamic>) {
            final dynamic id = first['category_id'] ?? first['id'];
            print('addCategoryReturnId class_data id (list): $id');
            if (id != null && id.toString().isNotEmpty) return id.toString();
          }
        }

        // 5) Fallback: maybe top-level id
        final dynamic idTop = body['category_id'] ?? body['id'];
        print('addCategoryReturnId idTop: $idTop');
        if (idTop != null && idTop.toString().isNotEmpty) {
          return idTop.toString();
        }
      }
    } catch (e) {
      print('addCategoryReturnId parse error: $e');
    }
    print('addCategoryReturnId error');
    return '';
  }

  /// Add a new brand using multipart/form-data
  /// Payload: category_id, brand_name
  /// Returns the created brand name (if provided by the API), otherwise the submitted name.
  static Future<String> addBrand({
    required String categoryId,
    required String brandName,
  }) async {
    print('addBrand Api Calling : $categoryId, $brandName');
    final uri = Uri.parse(AppApiUrl.addBrand);
    final String token = await AppLocalStorage.getUserToken();
    final request = http.MultipartRequest('POST', uri)
      ..headers.addAll({
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      })
      ..fields['category_id'] = categoryId
      ..fields['brand_name'] = brandName;

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('addBrand failed: HTTP ${response.statusCode}');
    }

    try {
      final body = jsonDecode(response.body);
      print('addBrand response: $body');
      if (body is Map<String, dynamic>) {
        // Try common keys that might contain the brand name
        final dynamic data =
            body['data'] ?? body['brand'] ?? body['brand_name'];
        if (data is Map) {
          final dynamic name = data['brand_name'] ?? data['name'];
          print('addBrand name: $name');
          if (name is String && name.isNotEmpty) return name;
        }
        if (data is String && data.isNotEmpty) {
          print('addBrand data: $data');
          return data;
        }
      }
      // Fallback to submitted value
      print('addBrand brandName: $brandName');
      return brandName;
    } catch (_) {
      // If response isn't JSON or unexpected, fallback to the submitted value
      print('addBrand error');
      return brandName;
    }
  }

  /// Add a new brand and attempt to return its brand_id
  static Future<String> addBrandReturnId({
    required String categoryId,
    required String brandName,
  }) async {
    final uri = Uri.parse(AppApiUrl.addBrand);
    final String token = await AppLocalStorage.getUserToken();
    final request = http.MultipartRequest('POST', uri)
      ..headers.addAll({
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      })
      ..fields['category_id'] = categoryId
      ..fields['brand_name'] = brandName;

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('addBrandReturnId failed: HTTP ${response.statusCode}');
    }
    try {
      final body = jsonDecode(response.body);
      print('addBrandReturnId response: $body');
      if (body is Map<String, dynamic>) {
        final dynamic data =
            body['data'] ?? body['brand'] ?? body['brand_data'];
        if (data is Map<String, dynamic>) {
          final dynamic id = data['brand_id'] ?? data['id'];
          print('addBrandReturnId id: $id');
          if (id != null && id.toString().isNotEmpty) return id.toString();
        }
        // Fallbacks
        final dynamic idTop = body['brand_id'] ?? body['id'];
        if (idTop != null && idTop.toString().isNotEmpty) {
          print('addBrandReturnId idTop: $idTop');
        }
        return idTop.toString();
      }
    } catch (_) {
      print('addBrandReturnId error');
    }
    return '';
  }

  /// Get brands for a user and category
  /// GET: get_brand?user_id={userId}&category_id={categoryId}
  /// Returns a list of brand names
  static Future<List<Brand>> getBrands({
    required String userId,
    required String categoryId,
  }) async {
    final uri = Uri.parse(
      '${AppApiUrl.getBrand}?user_id=$userId&category_id=$categoryId',
    );
    print('getBrands46: $uri');

    final String token = await AppLocalStorage.getUserToken();
    print('getBrands token: $token');

    final response = await http.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );

    print('getBrands response: ${response.body}');

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('getBrands failed: HTTP ${response.statusCode}');
    }

    try {
      final body = jsonDecode(response.body);
      if (body is Map<String, dynamic>) {
        print('getBrands47: $body');
        final dynamic arr =
            body['brands_arr'] ?? body['brand_arr'] ?? body['data'];
        print('getBrands48: $arr');
        if (arr is List) {
          return arr
              .whereType<Map<String, dynamic>>()
              .map((e) => Brand.fromJson(e))
              .where((b) => b.id.isNotEmpty && b.name.isNotEmpty)
              .toList();
        }
      }
      return [];
    } catch (e) {
      print('❌ Error parsing getBrands response: $e');
      return [];
    }
  }

  /// Add multiple products with images using multipart/form-data
  /// Fields:
  /// - products: JSON string array of objects
  /// - product_approve_status: string (from local storage)
  /// - images_product_{productIndex}[imageIndex]: file(s)
  static Future<bool> addProducts({
    required List<Map<String, dynamic>> products,
    required Map<int, List<String>> imageFilePathsByProduct,
    required String approveStatus,
  }) async {
    print("Product Details :- $products");
    final uri = Uri.parse(AppApiUrl.addProduct);
    final String token = await AppLocalStorage.getUserToken();

    final request = http.MultipartRequest('POST', uri)
      ..headers.addAll({
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      });
    request.headers.addAll({
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    });

    // Add products JSON
    request.fields['products'] = jsonEncode(products);

    // Add approve status
    request.fields['product_approve_status'] = approveStatus;

    // Get user subscription ID from local storage
    String userSubscriptionId = '0'; // Default fallback
    try {
      final String subscriptionDetailsJson =
          await AppLocalStorage.getUserSubscriptionDetails();
      if (subscriptionDetailsJson.isNotEmpty &&
          subscriptionDetailsJson != 'null') {
        final Map<String, dynamic> subscriptionDetails = jsonDecode(
          subscriptionDetailsJson,
        );
        print('Subscription Details: $subscriptionDetails');
        userSubscriptionId =
            subscriptionDetails['subscription_id']?.toString() ?? '0';
        print('User subscription ID: $userSubscriptionId');
      }
    } catch (e) {
      print('Error getting user subscription ID: $e');
    }

    request.fields['user_subscription_id'] = userSubscriptionId;

    // Add images per product
    for (final entry in imageFilePathsByProduct.entries) {
      final int productIndex = entry.key;
      final List<String> paths = entry.value;
      for (int i = 0; i < paths.length; i++) {
        final String path = paths[i];
        final String fieldName = 'images_product_$productIndex[$i]';
        try {
          request.files.add(await http.MultipartFile.fromPath(fieldName, path));
        } catch (_) {
          // Skip invalid file path
        }
      }
    }

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    try {
      final Map<String, dynamic> body = jsonDecode(response.body);
      print('addProducts response: $body');

      // If successful, store product_count in local storage
      if (body['success'] == true) {
        final dynamic productCount = body['product_count'];
        if (productCount != null) {
          await AppLocalStorage.setUserProductLimit(productCount.toString());
          print('Stored product count: $productCount');
        }
      }

      return body['success'] == true;
    } catch (_) {
      return response.statusCode >= 200 && response.statusCode < 300;
    }
  }
}

class Brand {
  final String id;
  final String name;

  Brand({required this.id, required this.name});

  factory Brand.fromJson(Map<String, dynamic> json) {
    return Brand(
      id: json['brand_id']?.toString() ?? '',
      name: json['brand_name']?.toString() ?? '',
    );
  }

  @override
  String toString() => name;

  // Important for dropdown comparison
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Brand && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
