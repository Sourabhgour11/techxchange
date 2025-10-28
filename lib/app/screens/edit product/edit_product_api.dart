import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../utilities/app_api_url.dart';
import '../../utilities/app_localstorage.dart';

class EditProductApi {
  static Future<Map<String, dynamic>> editProduct({
    required Map<String, dynamic> product,
    required Map<int, List<String>> imageFilePathsByProduct,
    required String approveStatus,
  }) async {
    print("Edit Product Details :- $product");
    print(
      "Edit Product Image File Paths By Product :- $imageFilePathsByProduct",
    );
    print("Edit Product Approve Status :- $approveStatus");
    print('Edit Product Fields Payloads: $product');
    final uri = Uri.parse(AppApiUrl.editProduct);
    final String token = await AppLocalStorage.getUserToken();

    final request = http.MultipartRequest('POST', uri)
      ..headers.addAll({
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      });

    // Add all product fields individually
    request.fields['product_name'] = product['product_name']?.toString() ?? '';
    request.fields['category_id'] = product['category_id']?.toString() ?? '';
    request.fields['specification'] =
        product['specification']?.toString() ?? '';
    request.fields['product_description'] =
        product['product_description']?.toString() ?? '';
    request.fields['price'] = product['price']?.toString() ?? '';
    request.fields['min_order_qty'] = product['quantity']?.toString() ?? '';
    request.fields['available_qty'] = product['avg_quantity']?.toString() ?? '';
    request.fields['user_id'] = product['user_id']?.toString() ?? '';
    request.fields['brand_id'] = product['brand_id']?.toString() ?? '';
    request.fields['price_status'] = product['price_status']?.toString() ?? '';
    request.fields['product_id'] = product['product_id']?.toString() ?? '';
    request.fields['product_approve_status'] = approveStatus;

    print('All request fields: ${request.fields}');
    print('Total fields count: ${request.fields.length}');
    print('Quantity field: ${request.fields['quantity']}');
    print('Avg quantity field: ${request.fields['avg_quantity']}');
    // Add images for the product
    print('Adding images for ${imageFilePathsByProduct.length} products');
    for (final entry in imageFilePathsByProduct.entries) {
      final int productIndex = entry.key;
      final List<String> paths = entry.value;
      print('Product $productIndex has ${paths.length} images');
      for (int i = 0; i < paths.length; i++) {
        final String path = paths[i];
        final String fieldName = 'images';
        print('Adding image: $fieldName -> $path');
        try {
          // Check if file exists
          final file = File(path);
          if (await file.exists()) {
            print('File exists: $path');
            print('File size: ${await file.length()} bytes');
            final multipartFile = await http.MultipartFile.fromPath(
              fieldName,
              path,
            );
            request.files.add(multipartFile);
            print('Successfully added image: $fieldName');
          } else {
            print('File does not exist: $path');
          }
        } catch (e) {
          print('Failed to add image $fieldName: $e');
          print('Error type: ${e.runtimeType}');
        }
      }
    }
    print('Total files added: ${request.files.length}');

    print(
      'Sending request with ${request.files.length} files and ${request.fields.length} fields',
    );
    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    print('Response status code: ${response.statusCode}');
    print('Response headers: ${response.headers}');
    print('editProduct response: ${response.body}');
    try {
      final Map<String, dynamic> body = jsonDecode(response.body);
      print('editProduct response: $body');
      return {
        'success': body['success'] == true,
        'message': body['msg'] ?? body['message'] ?? 'Unknown error occurred',
        'data': body['data'] ?? body,
      };
    } catch (e) {
      print('Error parsing editProduct response: $e');
      return {
        'success': response.statusCode >= 200 && response.statusCode < 300,
        'message': 'Network error occurred',
        'data': null,
      };
    }
  }

  static Future<Map<String, dynamic>> deleteProduct({
    required String productId,
  }) async {
    print("Delete Product ID 110: $productId");

    final uri = Uri.parse(AppApiUrl.deleteProduct);
    final String token = await AppLocalStorage.getUserToken();

    try {
      final response = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'product_id': productId}),
      );

      print('Delete Product Response Status: ${response.statusCode}');
      print('Delete Product Response: ${response.body}');

      final Map<String, dynamic> body = jsonDecode(response.body);
      return {
        'success': body['success'] == true,
        'message': body['msg'] ?? body['message'] ?? 'Unknown error occurred',
        'data': body['data'] ?? body,
      };
    } catch (e) {
      print('Error in deleteProduct API: $e');
      return {
        'success': false,
        'message': 'Network error occurred while deleting product',
        'data': null,
      };
    }
  }

  static Future<Map<String, dynamic>> deleteImage({
    required String productImageId,
  }) async {
    print("Delete Image API - Product Image ID: $productImageId");

    final uri = Uri.parse(AppApiUrl.deleteImage);
    final String token = await AppLocalStorage.getUserToken();

    try {
      final response = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'product_image_id': productImageId}),
      );

      print('Delete Image Response Status: ${response.statusCode}');
      print('Delete Image Response: ${response.body}');

      final Map<String, dynamic> body = jsonDecode(response.body);
      return {
        'success': body['success'] == true,
        'message': body['msg'] ?? body['message'] ?? 'Unknown error occurred',
        'data': body['data'] ?? body,
      };
    } catch (e) {
      print('Error in deleteImage API: $e');
      return {
        'success': false,
        'message': 'Network error occurred while deleting image',
        'data': null,
      };
    }
  }
}
