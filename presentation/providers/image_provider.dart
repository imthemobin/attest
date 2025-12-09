import 'package:akssaz_mobile/presentation/providers/repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:akssaz_mobile/domain/entities/image_generation.dart';
import 'package:akssaz_mobile/data/repositories/simple_image_repository.dart';

class ImageState {
  final List<ImageGeneration> history;
  final ImageGeneration? currentGeneration;
  final bool isLoading;
  final String? error;

  const ImageState({
    this.history = const [],
    this.currentGeneration,
    this.isLoading = false,
    this.error,
  });

  ImageState copyWith({
    List<ImageGeneration>? history,
    ImageGeneration? currentGeneration,
    bool? isLoading,
    String? error,
  }) {
    return ImageState(
      history: history ?? this.history,
      currentGeneration: currentGeneration ?? this.currentGeneration,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class ImageNotifier extends StateNotifier<ImageState> {
  final SimpleImageRepository _repository;

  ImageNotifier(this._repository) : super(const ImageState()) {
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    try {
      final history = await _repository.getHistory();
      state = state.copyWith(history: history);
    } catch (e) {
      print('خطا در بارگذاری تاریخچه: $e');
    }
  }

  Future<void> generateImages({
    required String prompt,
    required String model,
    required String size,
    required int n,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final generation = await _repository.generateImages(
        prompt: prompt,
        model: model,
        size: size,
        n: n,
      );

      await _loadHistory(); // بارگذاری مجدد تاریخچه

      state = state.copyWith(currentGeneration: generation, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  Future<void> deleteFromHistory(String id) async {
    try {
      await _repository.deleteFromHistory(id);
      await _loadHistory();
    } catch (e) {
      print('خطا در حذف از تاریخچه: $e');
    }
  }

  Future<void> clearHistory() async {
    try {
      await _repository.clearHistory();
      state = state.copyWith(history: []);
    } catch (e) {
      print('خطا در پاکسازی تاریخچه: $e');
    }
  }

  Future<void> refreshHistory() async {
    await _loadHistory();
  }
}

final imageProvider = StateNotifierProvider<ImageNotifier, ImageState>((ref) {
  final repository = ref.read(imageRepositoryProvider);
  return ImageNotifier(repository);
});
