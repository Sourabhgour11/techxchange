import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../utilities/app_api_url.dart';
import '../../utilities/app_localstorage.dart';

class HomeApi {
  static Future<Map<String, dynamic>> getHomeData({
    required String userId,
    required String productLimit,
  }) async {
    print('getHomeData api calling: $userId ');
    final uri = Uri.parse(
      '${AppApiUrl.getHomePageData}?user_id=$userId&product_limit=$productLimit',
    );
    print('getHomeData uri: $uri');
    final String token = await AppLocalStorage.getUserToken();
    print('getHomeData token: $token');
    final response = await http.get(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      print('getHomeData failed: HTTP ${response.statusCode}');
      throw Exception('getHomeData failed: HTTP ${response.statusCode}');
    }

    try {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      print('getHomeData response: $body');
      return body;
    } catch (e) {
      print('getHomeData parse error: $e');
      throw Exception('getHomeData parse error: $e');
    }
  }
}
