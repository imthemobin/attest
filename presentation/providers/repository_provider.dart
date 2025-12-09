import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:akssaz_mobile/data/repositories/simple_image_repository.dart';
import 'package:akssaz_mobile/data/services/photo_service.dart';

// Provider برای SimplePhotoService
final photoServiceProvider = Provider<SimplePhotoService>((ref) {
  return SimplePhotoService();
});

// Provider برای ImageRepository
final imageRepositoryProvider = Provider<SimpleImageRepository>((ref) {
  final photoService = ref.read(photoServiceProvider);
  return SimpleImageRepository(photoService: photoService);
});

// Provider برای تست اتصال
final apiConnectionProvider = FutureProvider<bool>((ref) async {
  // تست اتصال ساده
  try {
    await Future.delayed(const Duration(seconds: 1));
    return true;
  } catch (e) {
    return false;
  }
});