class ApiConfig {
  // آدرس پایه API
  static const String baseUrl = 'https://api.openai.com/v1';

  static const String apiKey = 'infip-f3cf5c47';
  
  // Endpoints
  static const String generateEndpoint = '/images/generations';
  static const String healthEndpoint = '/health';
  
  // تنظیمات پیشفرض
  static const String defaultModel = 'dall-e-3';
  static const String defaultSize = '1024x1024';
  static const int defaultCount = 2;
  
  // Timeout
  static const Duration sendTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  
  // مقادیر معتبر برای size
  static const List<String> validSizes = [
    '256x256',
    '512x512',
    '1024x1024',
    '1792x1024',
    '1024x1792',
  ];
  
  // مقادیر معتبر برای model
  static const List<String> validModels = [
    'dall-e-2',
    'dall-e-3',
  ];
  
  // بررسی valid بودن size
  static bool isValidSize(String size) {
    return validSizes.contains(size);
  }
  
  // بررسی valid بودن model
  static bool isValidModel(String model) {
    return validModels.contains(model);
  }
}