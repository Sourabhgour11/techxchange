import 'dart:convert';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';

class DraftProduct {
  final String id;
  final String name;
  final String? selectedCategory;
  final String? customCategory;
  final String? customBrand;
  final String? brandId;
  final String brandText;
  final String specification;
  final String description;
  final String price;
  final String minOrderQty;
  final String availableQty;
  final bool showPriceOnDetails;
  final List<String> imagePaths; // Store file paths instead of File objects
  final DateTime savedAt;

  DraftProduct({
    required this.id,
    required this.name,
    this.selectedCategory,
    this.customCategory,
    this.customBrand,
    this.brandId,
    required this.brandText,
    required this.specification,
    required this.description,
    required this.price,
    required this.minOrderQty,
    required this.availableQty,
    required this.showPriceOnDetails,
    required this.imagePaths,
    required this.savedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'selectedCategory': selectedCategory,
      'customCategory': customCategory,
      'customBrand': customBrand,
      'brandId': brandId,
      'brandText': brandText,
      'specification': specification,
      'description': description,
      'price': price,
      'minOrderQty': minOrderQty,
      'availableQty': availableQty,
      'showPriceOnDetails': showPriceOnDetails,
      'imagePaths': imagePaths,
      'savedAt': savedAt.toIso8601String(),
    };
  }

  factory DraftProduct.fromJson(Map<String, dynamic> json) {
    return DraftProduct(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      selectedCategory: json['selectedCategory'],
      customCategory: json['customCategory'],
      customBrand: json['customBrand'],
      brandId: json['brandId'],
      brandText: json['brandText'] ?? '',
      specification: json['specification'] ?? '',
      description: json['description'] ?? '',
      price: json['price'] ?? '',
      minOrderQty: json['minOrderQty'] ?? '',
      availableQty: json['availableQty'] ?? '',
      showPriceOnDetails: json['showPriceOnDetails'] ?? false,
      imagePaths: List<String>.from(json['imagePaths'] ?? []),
      savedAt: DateTime.parse(
        json['savedAt'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }
}

class DraftStorage {
  static const String _draftsKey = 'product_drafts';
  static const String _currentDraftKey = 'current_draft';

  // Save a single draft product
  static Future<bool> saveDraft(DraftProduct draft) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final drafts = await getAllDrafts();

      // Remove existing draft with same ID if it exists
      drafts.removeWhere((d) => d.id == draft.id);

      // Add new draft
      drafts.add(draft);

      // Save all drafts
      final draftsJson = drafts.map((d) => d.toJson()).toList();
      await prefs.setString(_draftsKey, jsonEncode(draftsJson));

      return true;
    } catch (e) {
      print('Error saving draft: $e');
      return false;
    }
  }

  // Save multiple drafts as a batch (for multiple products)
  static Future<bool> saveDraftBatch(List<DraftProduct> drafts) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final existingDrafts = await getAllDrafts();

      // Remove existing drafts with same IDs if they exist
      for (final draft in drafts) {
        existingDrafts.removeWhere((d) => d.id == draft.id);
      }

      // Add all new drafts
      existingDrafts.addAll(drafts);

      // Save all drafts
      final draftsJson = existingDrafts.map((d) => d.toJson()).toList();
      await prefs.setString(_draftsKey, jsonEncode(draftsJson));

      return true;
    } catch (e) {
      print('Error saving draft batch: $e');
      return false;
    }
  }

  // Get all saved drafts
  static Future<List<DraftProduct>> getAllDrafts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final draftsString = prefs.getString(_draftsKey);

      if (draftsString == null || draftsString.isEmpty) {
        return [];
      }

      final List<dynamic> draftsJson = jsonDecode(draftsString);
      return draftsJson.map((json) => DraftProduct.fromJson(json)).toList();
    } catch (e) {
      print('Error loading drafts: $e');
      return [];
    }
  }

  // Get a specific draft by ID
  static Future<DraftProduct?> getDraftById(String id) async {
    try {
      final drafts = await getAllDrafts();
      return drafts.firstWhere((d) => d.id == id);
    } catch (e) {
      print('Error getting draft by ID: $e');
      return null;
    }
  }

  // Delete a draft by ID
  static Future<bool> deleteDraft(String id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final drafts = await getAllDrafts();

      // Remove draft with specified ID
      drafts.removeWhere((d) => d.id == id);

      // Save updated drafts
      final draftsJson = drafts.map((d) => d.toJson()).toList();
      await prefs.setString(_draftsKey, jsonEncode(draftsJson));

      return true;
    } catch (e) {
      print('Error deleting draft: $e');
      return false;
    }
  }

  // Clear all drafts
  static Future<bool> clearAllDrafts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_draftsKey);
      return true;
    } catch (e) {
      print('Error clearing drafts: $e');
      return false;
    }
  }

  // Save current work in progress (temporary save)
  static Future<bool> saveCurrentDraft(List<DraftProduct> products) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final draftsJson = products.map((d) => d.toJson()).toList();
      await prefs.setString(_currentDraftKey, jsonEncode(draftsJson));
      return true;
    } catch (e) {
      print('Error saving current draft: $e');
      return false;
    }
  }

  // Load current work in progress
  static Future<List<DraftProduct>> loadCurrentDraft() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final draftsString = prefs.getString(_currentDraftKey);

      if (draftsString == null || draftsString.isEmpty) {
        return [];
      }

      final List<dynamic> draftsJson = jsonDecode(draftsString);
      return draftsJson.map((json) => DraftProduct.fromJson(json)).toList();
    } catch (e) {
      print('Error loading current draft: $e');
      return [];
    }
  }

  // Clear current work in progress
  static Future<bool> clearCurrentDraft() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_currentDraftKey);
      return true;
    } catch (e) {
      print('Error clearing current draft: $e');
      return false;
    }
  }

  // Convert File objects to paths for storage
  static List<String> filesToPaths(List<File> files) {
    return files.map((file) => file.path).toList();
  }

  // Convert paths back to File objects (check if files still exist)
  static List<File> pathsToFiles(List<String> paths) {
    return paths
        .where((path) => File(path).existsSync())
        .map((path) => File(path))
        .toList();
  }
}
