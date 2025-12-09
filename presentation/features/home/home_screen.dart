import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:akssaz_mobile/presentation/providers/image_provider.dart';
import 'package:akssaz_mobile/presentation/providers/theme_provider.dart';
import 'package:akssaz_mobile/presentation/features/history/history_screen.dart';
import 'package:akssaz_mobile/presentation/features/results/results_screen.dart';

import 'components/home_app_bar.dart';
import 'components/prompt_input.dart';
import 'components/advanced_settings.dart';
import 'components/inspiration_grid.dart';
import 'components/features_list.dart';
import 'components/bottom_nav_bar.dart';
import 'about/about_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final TextEditingController _promptController = TextEditingController();
  String _selectedModel = 'img3';
  String _selectedSize = '1024x1024';
  int _selectedCount = 2;
  bool _showAdvanced = false;

  // لیست مدل‌های موجود
  List<Map<String, String>> _availableModels = [
    {'id': 'img3', 'name': 'Imagen 3'},
    {'id': 'img4', 'name': 'Imagen 4'},
    {'id': 'qwen', 'name': 'Qwen'},
    {'id': 'flux-schnell', 'name': 'Flux Schnell'},
    {'id': 'lucid-origin', 'name': 'Lucid Origin'},
    {'id': 'phoenix', 'name': 'Phoenix'},
    {'id': 'sdxl', 'name': 'SDXL'},
    {'id': 'sdxl-lite', 'name': 'SDXL Lite'},
  ];

  @override
  void initState() {
    super.initState();
    _loadModels();
  }

  Future<void> _loadModels() async {
    try {
      // اگر repository متد دریافت مدل‌ها را دارد، آن را فراخوانی کنید
      // final repository = ref.read(imageRepositoryProvider);
      // final models = await repository.getAvailableModels();
      // if (models.isNotEmpty) {
      //   setState(() {
      //     _availableModels = models;
      //   });
      // }
    } catch (e) {
      print('خطا در دریافت مدل‌ها: $e');
    }
  }

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final imageState = ref.watch(imageProvider);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          const HomeAppBar(),
          SliverToBoxAdapter(
            child: Column(
              children: [
                // Prompt Input
                PromptInput(
                  controller: _promptController,
                  onChanged: (value) => setState(() {}),
                  onGenerate: imageState.isLoading ? null : _generateImage,
                ),

                // تنظیمات پیشرفته
                AdvancedSettings(
                  showAdvanced: _showAdvanced,
                  onToggle: () =>
                      setState(() => _showAdvanced = !_showAdvanced),
                  selectedModel: _selectedModel,
                  selectedSize: _selectedSize,
                  selectedCount: _selectedCount,
                  onModelChanged: (model) =>
                      setState(() => _selectedModel = model),
                  onSizeChanged: (size) => setState(() => _selectedSize = size),
                  onCountChanged: (count) =>
                      setState(() => _selectedCount = count),
                  availableModels: _availableModels,
                ),

                // دکمه تولید
                _buildGenerateButton(imageState, theme),

                // نمایش خطا
                if (imageState.error != null)
                  _buildErrorWidget(imageState.error!, theme),

                // ایده‌های الهام‌بخش
                const SizedBox(height: 24),
                InspirationGrid(
                  onSelectPrompt: (prompt) {
                    _promptController.text = prompt;
                    setState(() {});
                    _showSnackBar(
                      'ایده انتخاب شد! دکمه "ساختن تصویر" را بزنید 🎯',
                    );
                  },
                ),

                // ویژگی‌های برنامه
                const FeaturesList(),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),

      // نویگیشن پایین
      bottomNavigationBar: BottomNavBar(
        onHomeTap: () {},
        onHistoryTap: () => _navigateToHistory(context),
        onThemeTap: _toggleTheme,
        onAboutTap: () => _navigateToAbout(context),
      ),

      // Floating Action Button
      floatingActionButton: FloatingActionButton(
        onPressed: imageState.isLoading
            ? null
            : () {
                if (_promptController.text.isNotEmpty) {
                  _generateImage();
                } else {
                  _showSnackBar('لطفاً اول ایده خود را بنویسید ✏️');
                }
              },
        backgroundColor: imageState.isLoading
            ? Colors.grey
            : theme.colorScheme.primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: imageState.isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(Colors.white),
                ),
              )
            : const Icon(Icons.auto_awesome, size: 28),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Widget _buildGenerateButton(ImageState state, ThemeData theme) {
    final isDisabled = state.isLoading || _promptController.text.isEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: 58,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: isDisabled
                ? [Colors.grey, Colors.grey.shade700]!
                : [theme.colorScheme.primary, const Color(0xFF8B5CF6)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: isDisabled
              ? []
              : [
                  BoxShadow(
                    color: theme.colorScheme.primary.withOpacity(0.4),
                    blurRadius: 25,
                    offset: const Offset(0, 10),
                  ),
                ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: isDisabled ? null : _generateImage,
            child: Stack(
              children: [
                // افکت شیشه‌ای
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                ),

                // محتوای دکمه
                Center(
                  child: state.isLoading
                      ? SizedBox(
                          width: 30,
                          height: 30,
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            valueColor: AlwaysStoppedAnimation(Colors.white),
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.auto_awesome,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'ساختن تصویر جادویی',
                              style: GoogleFonts.vazirmatn(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: -0.3,
                              ),
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorWidget(String error, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF5F5),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFFEE2E2)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Color(0xFFFEE2E2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline,
                color: Color(0xFFDC2626),
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'خطا در تولید تصویر',
                    style: GoogleFonts.vazirmatn(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFDC2626),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    error.length > 100
                        ? '${error.substring(0, 100)}...'
                        : error,
                    style: GoogleFonts.vazirmatn(
                      fontSize: 12,
                      color: const Color(0xFF991B1B),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => ref.read(imageProvider.notifier).clearError(),
              icon: const Icon(Icons.close, size: 18, color: Color(0xFFDC2626)),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _generateImage() async {
    final prompt = _promptController.text.trim();
    if (prompt.isEmpty) {
      _showSnackBar('لطفاً ایده خود را بنویسید ✨');
      return;
    }

    // نمایش دیالوگ تأیید
    final shouldGenerate = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'تأیید تولید تصویر',
          style: GoogleFonts.vazirmatn(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'آیا مطمئن هستید می‌خواهید این تصویر را تولید کنید؟',
          style: GoogleFonts.vazirmatn(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('انصراف', style: GoogleFonts.vazirmatn()),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
            ),
            child: Text(
              'تولید',
              style: GoogleFonts.vazirmatn(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (shouldGenerate != true) return;

    // نمایش لودینگ
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => WillPopScope(
        onWillPop: () async => false,
        child: Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 20,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 80,
                    height: 80,
                    child: CircularProgressIndicator(
                      strokeWidth: 6,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'در حال تولید تصویر...',
                    style: GoogleFonts.vazirmatn(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'لطفاً شکیبا باشید',
                    style: GoogleFonts.vazirmatn(
                      fontSize: 14,
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    prompt.length > 30
                        ? '${prompt.substring(0, 30)}...'
                        : prompt,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.vazirmatn(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    try {
      await ref
          .read(imageProvider.notifier)
          .generateImages(
            prompt: prompt,
            model: _selectedModel,
            size: _selectedSize,
            n: _selectedCount,
          );

      final state = ref.read(imageProvider);

      // بستن دیالوگ لودینگ
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }

      if (state.error != null) {
        _showErrorDialog(state.error!);
        return;
      }

      if (state.currentGeneration == null ||
          state.currentGeneration!.imageUrls.isEmpty) {
        _showSnackBar('تصویری تولید نشد. دوباره تلاش کنید.');
        return;
      }

      // تأخیر قبل از نویگیت
      await Future.delayed(const Duration(milliseconds: 300));

      // نویگیت به صفحه نتایج
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) {
            return ResultsScreen(generation: state.currentGeneration!);
          },
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(0.0, 1.0);
            const end = Offset.zero;
            const curve = Curves.easeInOutCubicEmphasized;

            final tween = Tween(
              begin: begin,
              end: end,
            ).chain(CurveTween(curve: curve));

            return SlideTransition(
              position: animation.drive(tween),
              child: FadeTransition(opacity: animation, child: child),
            );
          },
          transitionDuration: const Duration(milliseconds: 800),
        ),
      );

      // پاک کردن متن
      _promptController.clear();
      setState(() {});

      // نمایش پیام موفقیت
      _showSuccessSnackBar(state.currentGeneration!.imageUrls.length);
    } catch (error) {
      // بستن دیالوگ لودینگ در صورت خطا
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }
      _showErrorDialog(error.toString());
    }
  }

  void _showSuccessSnackBar(int imageCount) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.green),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '$imageCount تصویر با موفقیت تولید شد! ✅',
                style: GoogleFonts.vazirmatn(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.green[50],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Colors.green),
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showErrorDialog(String error) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.red),
            const SizedBox(width: 10),
            Text(
              'خطا در تولید',
              style: GoogleFonts.vazirmatn(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        content: Text(
          _getFriendlyErrorMessage(error),
          style: GoogleFonts.vazirmatn(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('متوجه شدم', style: GoogleFonts.vazirmatn()),
          ),
          if (error.contains('API') || error.contains('اتصال'))
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _generateImage();
              },
              child: Text('تلاش مجدد', style: GoogleFonts.vazirmatn()),
            ),
        ],
      ),
    );
  }

  String _getFriendlyErrorMessage(String error) {
    if (error.contains('timeout') || error.contains('Timeout')) {
      return 'زمان اتصال به سرور به پایان رسید. لطفاً اتصال اینترنت را بررسی کنید.';
    } else if (error.contains('network') || error.contains('Network')) {
      return 'اتصال اینترنت برقرار نیست. لطفاً اتصال خود را بررسی کنید.';
    } else if (error.contains('API') || error.contains('key')) {
      return 'خطا در ارتباط با سرویس هوش مصنوعی. لطفاً بعداً تلاش کنید.';
    } else if (error.contains('quota') || error.contains('limit')) {
      return 'محدودیت استفاده از سرویس. لطفاً در زمان دیگری تلاش کنید.';
    } else {
      return 'خطا در تولید تصویر: ${error.length > 100 ? error.substring(0, 100) + '...' : error}';
    }
  }

  void _navigateToHistory(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const HistoryScreen()),
    );
  }

  void _navigateToAbout(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AboutScreen()),
    );
  }

  void _toggleTheme() {
  final currentTheme = ref.read(themeProvider);
  final newTheme = currentTheme == AppTheme.dark 
      ? AppTheme.light 
      : AppTheme.dark;
  
  ref.read(themeProvider.notifier).state = newTheme;
  
  _showSnackBar(newTheme == AppTheme.dark
      ? 'حالت شب فعال شد 🌙'
      : 'حالت روز فعال شد ☀️');
}

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.vazirmatn(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
