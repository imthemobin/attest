// import 'package:path_provider/path_provider.dart';
// import 'package:akssaz_mobile/domain/entities/image_generation.dart';

// class ImageLocalDataSource {
//   static const String _boxName = 'image_generations';
//   static const String _generationsKey = 'generations_list';

//   Future<Box> _openBox() async {
//     return await Hive.openBox<Map>(_boxName);
//   }

//   Future<void> saveGeneration(ImageGeneration generation) async {
//     final box = await _openBox();
//     final generations = await getGenerations();
//     generations.insert(0, generation);
    
//     final data = generations.map((g) => g.toJson()).toList();
//     await box.put(_generationsKey, data);
//   }

//   Future<List<ImageGeneration>> getGenerations() async {
//   final box = await _openBox();
//   final data = box.get(_generationsKey);
  
//   if (data == null) {
//     return [];
//   }
  
//   try {
//     final List<dynamic> list = data as List<dynamic>;
//     return list.map((json) {
//       final Map<String, dynamic> generationMap = Map<String, dynamic>.from(json);
//       return ImageGeneration.fromJson(generationMap);
//     }).toList();
//   } catch (e) {
//     return [];
//   }
// }

//   Future<void> deleteGeneration(String id) async {
//     final box = await _openBox();
//     final generations = await getGenerations();
//     final newGenerations = generations.where((g) => g.id != id).toList();
    
//     final data = newGenerations.map((g) => g.toJson()).toList();
//     await box.put(_generationsKey, data);
//   }

//   Future<void> deleteAllGenerations() async {
//     final box = await _openBox();
//     await box.clear();
//   }
// }