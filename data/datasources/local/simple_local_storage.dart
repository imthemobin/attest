import 'dart:convert';
import 'package:akssaz_mobile/domain/entities/image_generation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SimpleLocalStorage {
  static const String _storageKey = 'axksaz_history';

  Future<void> saveGeneration(ImageGeneration generation) async {
    final prefs = await SharedPreferences.getInstance();
    final history = await getGenerations();
    history.insert(0, generation);
    
    final jsonList = history.map((g) => g.toJson()).toList();
    await prefs.setString(_storageKey, json.encode(jsonList));
  }

  Future<List<ImageGeneration>> getGenerations() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_storageKey);
    
    if (jsonString == null) {
      return [];
    }
    
    try {
      final jsonList = json.decode(jsonString) as List;
      return jsonList.map((json) => ImageGeneration.fromJson(json)).toList();
    } catch (e) {
      print('Error loading history: $e');
      return [];
    }
  }

  Future<void> clearGenerations() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }
}