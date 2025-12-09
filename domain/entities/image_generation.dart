class ImageGeneration {
  final String id;
  final List<String> imageUrls;
  final String prompt;
  final String model;
  final String size;
  final int count;
  final DateTime createdAt;
  final bool isSavedToGallery;

  const ImageGeneration({
    required this.id,
    required this.imageUrls,
    required this.prompt,
    required this.model,
    required this.size,
    required this.count,
    required this.createdAt,
    this.isSavedToGallery = false,
  });

  factory ImageGeneration.fromJson(Map<String, dynamic> json) {
    return ImageGeneration(
      id: json['id'] as String? ?? DateTime.now().millisecondsSinceEpoch.toString(),
      imageUrls: List<String>.from(json['imageUrls'] ?? []),
      prompt: json['prompt'] as String? ?? '',
      model: json['model'] as String? ?? 'dall-e-3',
      size: json['size'] as String? ?? '1024x1024',
      count: (json['count'] as num?)?.toInt() ?? 1,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      isSavedToGallery: json['isSavedToGallery'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'imageUrls': imageUrls,
      'prompt': prompt,
      'model': model,
      'size': size,
      'count': count,
      'createdAt': createdAt.toIso8601String(),
      'isSavedToGallery': isSavedToGallery,
    };
  }

  ImageGeneration copyWith({
    String? id,
    List<String>? imageUrls,
    String? prompt,
    String? model,
    String? size,
    int? count,
    DateTime? createdAt,
    bool? isSavedToGallery,
  }) {
    return ImageGeneration(
      id: id ?? this.id,
      imageUrls: imageUrls ?? this.imageUrls,
      prompt: prompt ?? this.prompt,
      model: model ?? this.model,
      size: size ?? this.size,
      count: count ?? this.count,
      createdAt: createdAt ?? this.createdAt,
      isSavedToGallery: isSavedToGallery ?? this.isSavedToGallery,
    );
  }

  ImageGeneration markAsSaved() {
    return copyWith(isSavedToGallery: true);
  }

  String get formattedDate {
    final now = DateTime.now();
    final difference = now.difference(createdAt);
    
    if (difference.inMinutes < 1) return 'همین الان';
    if (difference.inHours < 1) return '${difference.inMinutes} دقیقه پیش';
    if (difference.inDays < 1) return '${difference.inHours} ساعت پیش';
    if (difference.inDays < 7) return '${difference.inDays} روز پیش';
    
    return '${createdAt.year}/${createdAt.month.toString().padLeft(2, '0')}/${createdAt.day.toString().padLeft(2, '0')}';
  }

  String get formattedSize {
    final dimensions = size.split('x');
    if (dimensions.length == 2) {
      final width = int.tryParse(dimensions[0]);
      final height = int.tryParse(dimensions[1]);
      if (width != null && height != null) {
        if (width > height) return 'عریض ($size)';
        if (height > width) return 'بلند ($size)';
        return 'مربعی ($size)';
      }
    }
    return size;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ImageGeneration && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'ImageGeneration(id: $id, prompt: $prompt, images: ${imageUrls.length})';
  }
}