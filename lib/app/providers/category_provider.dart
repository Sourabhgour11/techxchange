import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../model/app_check_api_status.dart';
import '../utilities/app_api_url.dart';

class CategoryProvider extends ChangeNotifier {
  final TextEditingController searchController = TextEditingController();
  bool isLoadingCategories = false;

  List<Map<String, dynamic>> _filteredCategories = [];
  List<Map<String, dynamic>> get filteredCategories => _filteredCategories;

  final List<Map<String, dynamic>> _availableCategories = [];
  List<Map<String, dynamic>> get availableCategories => _availableCategories;

  // Speech to Text
  late stt.SpeechToText _speech;
  bool _isListening = false;
  bool _speechAvailable = false;
  String _lastWords = '';

  // Speech getters
  bool get isListening => _isListening;
  bool get speechAvailable => _speechAvailable;
  String get lastWords => _lastWords;

  CategoryProvider() {
    _speech = stt.SpeechToText();
    // Initially, maybe load categories from API
    loadCategories();
    initSpeech();
  }

  void searchCategories(String query) {
    if (query.isEmpty) {
      _filteredCategories = List.from(_availableCategories);
    } else {
      _filteredCategories = _availableCategories
          .where(
            (category) => (category['name'] as String).toLowerCase().contains(
              query.toLowerCase(),
            ),
          )
          .toList();
    }
    notifyListeners();
  }

  void clearSearch() {
    searchController.clear();
    _filteredCategories = List.from(_availableCategories);
    notifyListeners();
  }

  // ✅ SPEECH TO TEXT FUNCTIONALITY
  void initSpeech() async {
    _speechAvailable = await _speech.initialize();
    print('CategoryProvider - Speech available: $_speechAvailable');
    print(
      'CategoryProvider - Speech has permission: ${await _speech.hasPermission}',
    );
    print('CategoryProvider - Speech is available: ${_speech.isAvailable}');
    notifyListeners();
  }

  Future<void> requestSpeechPermission() async {
    if (!_speechAvailable) {
      _speechAvailable = await _speech.initialize();
      notifyListeners();
    }
  }

  void startListening() async {
    // Try to initialize speech if not available
    if (!_speechAvailable) {
      initSpeech();
      if (!_speechAvailable) {
        print('CategoryProvider - Speech recognition not available');
        return;
      }
    }

    _isListening = true;
    _lastWords = '';
    notifyListeners();

    try {
      await _speech.listen(
        onResult: (result) {
          _lastWords = result.recognizedWords;
          // Update search field with recognized words in real-time
          searchController.text = _lastWords;
          // Search categories with the current recognized text
          searchCategories(_lastWords);

          // If it's a final result, keep the text and stop listening
          if (result.finalResult) {
            _isListening = false;
          }
          notifyListeners();
        },
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 3),
        partialResults: true,
        localeId: 'en_US',
        onSoundLevelChange: (level) {
          // Optional: Handle sound level changes for visual feedback
        },
      );
    } catch (e) {
      // Handle any errors during speech recognition
      _isListening = false;
      notifyListeners();
      print('CategoryProvider - Speech recognition error: $e');
    }
  }

  void stopListening() async {
    _isListening = false;
    await _speech.stop();
    notifyListeners();
  }

  void toggleListening() {
    if (_isListening) {
      stopListening();
    } else {
      startListening();
    }
  }

  void cancelListening() async {
    _isListening = false;
    await _speech.cancel();
    notifyListeners();
  }

  Future<void> loadCategories() async {
    print('🔄 Starting to load categories...');
    isLoadingCategories = true;
    notifyListeners();

    try {
      print('📡 Making API call to: ${AppApiUrl.getCategory}');
      final response = await http.get(
        Uri.parse(AppApiUrl.getCategory),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      // Debug: print status and body
      print('📊 Category API status: ${response.statusCode}');
      print('📄 Category API body: ${response.body}');
      print(
        '🔍 ApiHelper check: ${ApiHelper.checkStatusCode(response.statusCode)}',
      );

      if (ApiHelper.checkStatusCode(response.statusCode) == 'Success') {
        final responseData = jsonDecode(response.body);
        print('📋 Response data: $responseData');

        final List<dynamic> categories = responseData['categories_arr'] ?? [];
        print('📦 Raw categories count: ${categories.length}');

        _availableCategories.clear();

        for (final category in categories) {
          print('🔍 Processing category: $category');
          if (category['category_name'] != null &&
              category['category_name'] != "Others" &&
              category['category_id'] != null) {
            final categoryData = {
              'id': category['category_id'].toString(),
              'name': (category['category_name']),
              'image': (category['image'] ?? '').toString(),
            };
            _availableCategories.add(categoryData);
            print(
              '✅ Added category: ${categoryData['name']} (ID: ${categoryData['id']})',
            );
          } else {
            print('❌ Skipped category: $category');
          }
        }

        // **Important**: Also update filtered list so UI sees something
        _filteredCategories = List.from(_availableCategories);
        print(
          '🎯 Final available categories count: ${_availableCategories.length}',
        );
        print(
          '🎯 Final filtered categories count: ${_filteredCategories.length}',
        );
      } else {
        print(
          '❌ Category API returned non-success status: ${ApiHelper.checkStatusCode(response.statusCode)}',
        );
      }
    } catch (e) {
      print('💥 Error loading categories: $e');
    } finally {
      isLoadingCategories = false;
      notifyListeners();
      print(
        '🏁 Category loading finished. Available: ${_availableCategories.length}',
      );
    }
  }

  Future<void> refreshData() async {
    await loadCategories();
  }

  @override
  void dispose() {
    searchController.dispose();
    _speech.cancel(); // Cancel any ongoing speech recognition
    super.dispose();
  }
}
