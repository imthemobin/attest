import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:akssaz_mobile/domain/entities/image_generation.dart';
import 'package:akssaz_mobile/presentation/providers/image_provider.dart';
import 'package:akssaz_mobile/presentation/providers/repository_provider.dart';

class ResultsScreen extends ConsumerStatefulWidget {
  final ImageGeneration generation;

  const ResultsScreen({super.key, required this.generation});

  @override
  ConsumerState<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends ConsumerState<ResultsScreen> {
  List<bool> _savedStatus = [];
  List<bool> _savingStatus = [];

  @override
  void initState() {
    super.initState();
    _savedStatus = List.filled(widget.generation.imageUrls.length, false);
    _savingStatus = List.filled(widget.generation.imageUrls.length, false);
  }

  Future<void> _saveImageToGallery(int index) async {
    if (_savingStatus[index]) return;

    setState(() {
      _savingStatus[index] = true;
    });

    try {
      final repository = ref.read(imageRepositoryProvider);
      final success = await repository.saveImageToGallery(
        widget.generation.imageUrls[index],
      );

      if (success) {
        setState(() {
          _savedStatus[index] = true;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('تصویر با موفقیت در گالری ذخیره شد ✅'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('خطا در ذخیره تصویر ❌'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطا: ${e.toString()}'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      setState(() {
        _savingStatus[index] = false;
      });
    }
  }

  Future<void> _saveAllImages() async {
    for (var i = 0; i < widget.generation.imageUrls.length; i++) {
      if (!_savedStatus[i]) {
        await _saveImageToGallery(i);
        await Future.delayed(const Duration(milliseconds: 500));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('نتایج تولید'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: _saveAllImages,
            tooltip: 'ذخیره همه',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Prompt
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ایده:',
                        style: GoogleFonts.vazirmatn(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.generation.prompt,
                        style: GoogleFonts.vazirmatn(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // اطلاعات تولید
              Row(
                children: [
                  _buildInfoChip(
                    icon: Icons.model_training,
                    text: widget.generation.model,
                  ),
                  const SizedBox(width: 8),
                  _buildInfoChip(
                    icon: Icons.aspect_ratio,
                    text: widget.generation.size,
                  ),
                  const SizedBox(width: 8),
                  _buildInfoChip(
                    icon: Icons.image,
                    text: '${widget.generation.count} تصویر',
                  ),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // لیست تصاویر
              Text(
                'تصاویر تولید شده:',
                style: GoogleFonts.vazirmatn(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              
              const SizedBox(height: 16),
              
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.8,
                ),
                itemCount: widget.generation.imageUrls.length,
                itemBuilder: (context, index) {
                  return _buildImageCard(index, theme);
                },
              ),
              
              const SizedBox(height: 32),
              
              // دکمه ذخیره همه
              if (widget.generation.imageUrls.length > 1)
                ElevatedButton.icon(
                  onPressed: _saveAllImages,
                  icon: const Icon(Icons.download),
                  label: const Text('ذخیره همه تصاویر'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip({required IconData icon, required String text}) {
    return Chip(
      avatar: Icon(icon, size: 16),
      label: Text(text),
    );
  }

  Widget _buildImageCard(int index, ThemeData theme) {
    final imageUrl = widget.generation.imageUrls[index];
    final isSaved = _savedStatus[index];
    final isSaving = _savingStatus[index];

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Stack(
        children: [
          // تصویر
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              imageUrl,
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Center(
                  child: CircularProgressIndicator(
                    value: loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded /
                            loadingProgress.expectedTotalBytes!
                        : null,
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey[200],
                  child: const Center(
                    child: Icon(Icons.broken_image, size: 40, color: Colors.grey),
                  ),
                );
              },
            ),
          ),
          
          // Overlay برای دکمه‌ها
          Positioned(
            bottom: 8,
            right: 8,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isSaving)
                    const Padding(
                      padding: EdgeInsets.all(8),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  else if (isSaved)
                    IconButton(
                      icon: const Icon(Icons.check, color: Colors.green),
                      onPressed: null,
                      tooltip: 'ذخیره شده',
                    )
                  else
                    IconButton(
                      icon: const Icon(Icons.download, color: Colors.white),
                      onPressed: () => _saveImageToGallery(index),
                      tooltip: 'ذخیره در گالری',
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}