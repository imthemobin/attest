import 'dart:io';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:akssaz_mobile/data/services/photo_service.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:akssaz_mobile/domain/entities/image_generation.dart';

class SimpleImageRepository {
  final Dio _dio;
  final SimplePhotoService _photoService;
  static const String _historyFileName = 'image_history.json';
  
  // API Key برای Infip.pro
  static const String _apiKey = 'infip-f3cf5c47'; // 🔑 اینجا API Key خود را قرار دهید
  static const String _baseUrl = 'https://api.infip.pro/v1';
  
  SimpleImageRepository({
    Dio? dio,
    SimplePhotoService? photoService,
  })  : _dio = dio ?? Dio(),
        _photoService = photoService ?? SimplePhotoService();

  // Headers با API Key
  Map<String, String> get _headers {
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $_apiKey',
    };
  }

  // دریافت لیست مدل‌های موجود
  Future<List<Map<String, String>>> getAvailableModels() async {
    try {
      print('📋 دریافت لیست مدل‌های موجود...');
      
      final response = await _dio.get(
        '$_baseUrl/models',
        options: Options(headers: _headers),
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final models = (data['data'] as List)
            .map<Map<String, String>>((model) => {
                  'id': model['id'] as String,
                  'name': model['name'] as String,
                })
            .toList();
        
        print('✅ ${models.length} مدل دریافت شد');
        return models;
      } else {
        throw Exception('خطا در دریافت مدل‌ها: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ خطا در دریافت مدل‌ها: $e');
      rethrow;
    }
  }

  // تولید تصاویر
  Future<ImageGeneration> generateImages({
    required String prompt,
    required String model,
    required String size,
    required int n,
  }) async {
    try {
      print('🚀 ارسال درخواست به Infip.pro API...');
      print('📝 Prompt: $prompt');
      print('🤖 Model: $model');
      print('📏 Size: $size');
      print('🔢 Count: $n');
      print('🌐 Endpoint: $_baseUrl/images/generations');

      // اعتبارسنجی ورودی‌ها
      _validateInput(prompt, model, size, n);

      // برای تست - اگر API Key ندارید، این خط را آنکامنت کنید:
      // return await _simulateApiResponse(prompt, model, size, n);

      // استفاده از API واقعی Infip.pro
      return await _callInfipApi(prompt, model, size, n);
      
    } catch (e) {
      print('❌ خطا در تولید تصویر: $e');
      rethrow;
    }
  }

  // اعتبارسنجی ورودی‌ها
  void _validateInput(String prompt, String model, String size, int n) {
    if (prompt.trim().isEmpty) {
      throw Exception('Prompt نمی‌تواند خالی باشد');
    }
    
    if (n < 1 || n > 4) {
      throw Exception('تعداد تصاویر باید بین ۱ تا ۴ باشد');
    }
    
    final validSizes = ['1024x1024', '1792x1024', '1024x1792'];
    if (!validSizes.contains(size)) {
      throw Exception('سایز نامعتبر. سایزهای معتبر: ${validSizes.join(", ")}');
    }
    
    // لیست مدل‌های معتبر از داکیومنت
    final validModels = [
      'img3', 'img4', 'qwen', 'flux-schnell', 
      'lucid-origin', 'phoenix', 'sdxl', 'sdxl-lite'
    ];
    
    if (!validModels.contains(model)) {
      throw Exception('مدل نامعتبر. مدل‌های معتبر: ${validModels.join(", ")}');
    }
  }

  // متد واقعی برای فراخوانی Infip.pro API
  Future<ImageGeneration> _callInfipApi(
  String prompt,
  String model,
  String size,
  int n,
) async {
  try {
    final response = await _dio.post(
      '$_baseUrl/images/generations',
      data: {
        'model': model,
        'prompt': prompt,
        'n': n,
        'size': size,
      },
      options: Options(
        headers: _headers,
        sendTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
      ),
    );

    print('✅ پاسخ از Infip.pro دریافت شد (کد: ${response.statusCode})');
    
    // لاگ کامل پاسخ برای دیباگ
    print('📊 ساختار پاسخ کامل: ${response.data}');
    print('📊 نوع پاسخ: ${response.data.runtimeType}');
    
    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = response.data;
      
      // چک کردن ساختارهای مختلف پاسخ
      List<String> images = [];
      
      // حالت 1: فیلد images مستقیماً
      if (data['images'] != null && data['images'] is List) {
        images = List<String>.from(data['images']);
        print('📸 تصاویر از فیلد images: ${images.length} تصویر');
      }
      // حالت 2: فیلد data که شامل images است
      else if (data['data'] != null && data['data'] is List) {
        final dataList = data['data'] as List;
        if (dataList.isNotEmpty) {
          // اگر data لیست URLهاست
          if (dataList.first is String) {
            images = List<String>.from(dataList);
          }
          // اگر data لیست آبجکت‌های دارای url است
          else if (dataList.first is Map && (dataList.first as Map).containsKey('url')) {
            images = dataList.map<String>((item) => item['url'] as String).toList();
          }
        }
        print('📸 تصاویر از فیلد data: ${images.length} تصویر');
      }
      // حالت 3: فیلد result
      else if (data['result'] != null && data['result'] is List) {
        images = List<String>.from(data['result']);
        print('📸 تصاویر از فیلد result: ${images.length} تصویر');
      }
      // حالت 4: خود پاسخ لیست URLهاست
      else if (data is List) {
        images = List<String>.from(data);
        print('📸 پاسخ مستقیم لیست: ${images.length} تصویر');
      }
      
      print('🔍 تعداد تصاویر استخراج شده: ${images.length}');
      
      if (images.isEmpty) {
        // بررسی اگر پیام خطایی وجود دارد
        final errorMsg = data['error'] ?? data['message'] ?? 'هیچ تصویری تولید نشد';
        print('⚠️ خطای API: $errorMsg');
        throw Exception(errorMsg);
      }

      // استخراج seed اگر وجود دارد
      final seed = data['seed'] ?? data['id'] ?? DateTime.now().millisecondsSinceEpoch;
      
      final generation = ImageGeneration(
        id: '${DateTime.now().millisecondsSinceEpoch}_$seed',
        imageUrls: images,
        prompt: prompt,
        model: model,
        size: size,
        count: n,
        createdAt: DateTime.now(),
      );

      // ذخیره در تاریخچه
      await saveToHistory(generation);
      
      print('🎉 ${images.length} تصویر تولید شد (Seed: $seed)');
      
      // لاگ URL تصاویر (۱۰ کاراکتر اول)
      for (var i = 0; i < images.length; i++) {
        print('🖼️ تصویر ${i + 1}: ${images[i].substring(0, min(50, images[i].length))}...');
      }
      
      return generation;
    } else {
      print('❌ کد وضعیت غیر ۲۰۰: ${response.statusCode}');
      print('❌ بدنه پاسخ: ${response.data}');
      throw Exception('خطای API: ${response.statusCode} - ${response.data}');
    }
  } on DioException catch (e) {
    print('❌ خطای دیو: ${e.type} - ${e.message}');
    print('❌ پاسخ خطا: ${e.response?.data}');
    
    String errorMessage = _getErrorMessage(e);
    throw Exception(errorMessage);
  } catch (e) {
    print('❌ خطای ناشناخته: $e');
    print('❌ Stack trace: ${e.toString()}');
    throw Exception('خطا در ارتباط با سرویس: $e');
  }
}

  // تبدیل خطاهای دیو به پیام فارسی
  String _getErrorMessage(DioException e) {
    if (e.response?.statusCode == 401) {
      return 'API Key نامعتبر است. لطفاً API Key را بررسی کنید.';
    } else if (e.response?.statusCode == 402) {
      return 'موجودی کیف پول کافی نیست.';
    } else if (e.response?.statusCode == 429) {
      return 'محدودیت درخواست. لطفاً کمی صبر کنید.';
    } else if (e.response?.statusCode == 400) {
      final data = e.response?.data;
      if (data is Map && data.containsKey('error')) {
        return data['error'].toString();
      }
      return 'درخواست نامعتبر. لطفاً ورودی‌ها را بررسی کنید.';
    } else if (e.response?.statusCode == 500) {
      return 'خطای سرور. لطفاً بعداً تلاش کنید.';
    } else if (e.type == DioExceptionType.connectionTimeout) {
      return 'اتصال به سرور timeout شد. لطفاً اینترنت خود را بررسی کنید.';
    } else if (e.type == DioExceptionType.receiveTimeout) {
      return 'دریافت پاسخ timeout شد. سرور در حال پردازش است.';
    } else if (e.type == DioExceptionType.connectionError) {
      return 'خطا در اتصال به اینترنت.';
    } else {
      return 'خطا در ارتباط با سرویس: ${e.message}';
    }
  }

  // متد شبیه‌سازی برای تست (وقتی API Key واقعی ندارید)
  Future<ImageGeneration> _simulateApiResponse(
    String prompt,
    String model,
    String size,
    int n,
  ) async {
    print('🔄 در حال شبیه‌سازی پاسخ API (برای تست)...');
    
    // تأخیر برای شبیه‌سازی لودینگ
    await Future.delayed(const Duration(seconds: 3));
    
    // تولید URLهای تصویری شبیه‌سازی شده با Picsum
    final imageUrls = List.generate(n, (index) {
      final seed = DateTime.now().millisecondsSinceEpoch + index;
      
      // تبدیل size به ابعاد
      final dimensions = size.split('x');
      final width = dimensions[0];
      final height = dimensions.length > 1 ? dimensions[1] : dimensions[0];
      
      return 'https://picsum.photos/seed/$seed/$width/$height';
    });

    final generation = ImageGeneration(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      imageUrls: imageUrls,
      prompt: prompt,
      model: model,
      size: size,
      count: n,
      createdAt: DateTime.now(),
    );

    // ذخیره در تاریخچه
    await saveToHistory(generation);
    
    print('✅ شبیه‌سازی تکمیل شد: ${imageUrls.length} تصویر تولید شد');
    return generation;
  }

  // تست اتصال API
  Future<bool> testApiConnection() async {
    try {
      print('🔌 تست اتصال به Infip.pro API...');
      
      final response = await _dio.get(
        '$_baseUrl/models',
        options: Options(
          headers: _headers,
          sendTimeout: const Duration(seconds: 10),
        ),
      );
      
      final isConnected = response.statusCode == 200;
      print(isConnected ? '✅ API در دسترس است' : '❌ API مشکل دارد');
      
      return isConnected;
    } catch (e) {
      print('❌ خطا در تست اتصال: $e');
      return false;
    }
  }

  Future<bool> saveImageToGallery(String imageUrl) async {
    try {
      print('💾 شروع ذخیره تصویر در گالری: $imageUrl');
      
      final success = await _photoService.saveImageFromUrl(imageUrl);

      if (success) {
        print('✅ تصویر با موفقیت در گالری ذخیره شد');
        return true;
      } else {
        print('❌ خطا در ذخیره تصویر در گالری');
        return false;
      }
    } catch (e) {
      print('❌ خطا در ذخیره تصویر در گالری: $e');
      return false;
    }
  }

  Future<void> saveToHistory(ImageGeneration generation) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final historyFile = File('${directory.path}/$_historyFileName');
      
      List<ImageGeneration> history = await getHistory();
      
      // اضافه کردن جدید به ابتدای لیست
      history.insert(0, generation);
      
      // محدود کردن به 50 مورد
      if (history.length > 50) {
        history = history.sublist(0, 50);
      }
      
      final jsonList = history.map((g) => g.toJson()).toList();
      await historyFile.writeAsString(jsonEncode(jsonList));
      
      print('💾 ذخیره در تاریخچه: ${history.length} مورد');
    } catch (e) {
      print('⚠️ خطا در ذخیره تاریخچه: $e');
    }
  }

  Future<List<ImageGeneration>> getHistory() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final historyFile = File('${directory.path}/$_historyFileName');
      
      if (!await historyFile.exists()) {
        return [];
      }
      
      final content = await historyFile.readAsString();
      final jsonList = jsonDecode(content) as List;
      
      return jsonList.map((json) => 
        ImageGeneration.fromJson(json as Map<String, dynamic>)
      ).toList();
    } catch (e) {
      print('⚠️ خطا در خواندن تاریخچه: $e');
      return [];
    }
  }

  Future<void> deleteFromHistory(String id) async {
    try {
      final history = await getHistory();
      final newHistory = history.where((g) => g.id != id).toList();
      
      final directory = await getApplicationDocumentsDirectory();
      final historyFile = File('${directory.path}/$_historyFileName');
      
      final jsonList = newHistory.map((g) => g.toJson()).toList();
      await historyFile.writeAsString(jsonEncode(jsonList));
      
      print('🗑️ حذف از تاریخچه: $id');
    } catch (e) {
      print('❌ خطا در حذف از تاریخچه: $e');
      rethrow;
    }
  }

  Future<void> clearHistory() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final historyFile = File('${directory.path}/$_historyFileName');
      
      if (await historyFile.exists()) {
        await historyFile.delete();
        print('🧹 تاریخچه پاک شد');
      }
    } catch (e) {
      print('❌ خطا در پاکسازی تاریخچه: $e');
      rethrow;
    }
  }
}