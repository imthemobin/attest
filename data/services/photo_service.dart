import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:permission_handler/permission_handler.dart';

class SimplePhotoService {
  final Dio _dio;

  SimplePhotoService({Dio? dio}) : _dio = dio ?? Dio();

  // بررسی و درخواست دسترسی
  Future<bool> checkAndRequestPermission() async {
    try {
      if (Platform.isAndroid) {
        final status = await Permission.storage.request();
        return status.isGranted;
      } else if (Platform.isIOS) {
        final state = await PhotoManager.requestPermissionExtend();
        return state.hasAccess;
      }
      return false;
    } catch (e) {
      print('خطا در بررسی دسترسی: $e');
      return false;
    }
  }

  // ذخیره تصویر از URL
  Future<bool> saveImageFromUrl(String imageUrl) async {
    try {
      // بررسی دسترسی
      final hasPermission = await checkAndRequestPermission();
      if (!hasPermission) {
        print('دسترسی به گالری داده نشد');
        return false;
      }

      // دانلود تصویر
      final response = await _dio.get(
        imageUrl,
        options: Options(responseType: ResponseType.bytes),
      );
      
      if (response.data == null) {
        print('❌ داده تصویر خالی است');
        return false;
      }

      final imageData = Uint8List.fromList(response.data as List<int>);
      
      // ذخیره در گالری
      final asset = await PhotoManager.editor.saveImage(
        imageData,
        title: 'عکس‌ساز_${DateTime.now().millisecondsSinceEpoch}.jpg',
        desc: 'ساخته شده با عکس‌ساز هوشمند', filename: '',
      );

      final success = asset != null;
      
      if (success) {
        print('✅ تصویر با موفقیت در گالری ذخیره شد');
      } else {
        print('❌ خطا در ذخیره تصویر در گالری');
      }
      
      return success;
    } catch (e) {
      print('❌ خطا در ذخیره تصویر: $e');
      return false;
    }
  }

  // ذخیره مستقیم تصویر
  Future<bool> saveImageData(Uint8List imageData) async {
    try {
      final hasPermission = await checkAndRequestPermission();
      if (!hasPermission) {
        return false;
      }

      final asset = await PhotoManager.editor.saveImage(
        imageData,
        title: 'عکس‌ساز_${DateTime.now().millisecondsSinceEpoch}.jpg', filename: '',
      );

      return asset != null;
    } catch (e) {
      print('❌ خطا در ذخیره تصویر: $e');
      return false;
    }
  }
}