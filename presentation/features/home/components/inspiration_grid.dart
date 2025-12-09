import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class InspirationGrid extends StatelessWidget {
  final ValueChanged<String> onSelectPrompt;

  const InspirationGrid({super.key, required this.onSelectPrompt});

  final List<Map<String, dynamic>> _inspirations = const [
    {
      'prompt': 'پرتره سینمایی زن ایرانی با نور طلایی',
      'emoji': '👑',
      'color': Color(0xFF8B5CF6),
      'gradient': [Color(0xFF8B5CF6), Color(0xFF7C3AED)],
    },
    {
      'prompt': 'شهر آینده‌نگر در غروب با رنگ‌های نئونی',
      'emoji': '🏙️',
      'color': Color(0xFF0EA5E9),
      'gradient': [Color(0xFF0EA5E9), Color(0xFF3B82F6)],
    },
    {
      'prompt': 'گربه ایرانی روی فرش دستباف',
      'emoji': '🐈',
      'color': Color(0xFFF59E0B),
      'gradient': [Color(0xFFF59E0B), Color(0xFFD97706)],
    },
    {
      'prompt': 'ربات باستانی در معبد آینده‌نگر',
      'emoji': '🤖',
      'color': Color(0xFF10B981),
      'gradient': [Color(0xFF10B981), Color(0xFF059669)],
    },
    {
      'prompt': 'منظره کوهستانی با ابرهای طلایی',
      'emoji': '⛰️',
      'color': Color(0xFFEF4444),
      'gradient': [Color(0xFFEF4444), Color(0xFFDC2626)],
    },
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '✨ ایده‌های الهام‌بخش',
                style: GoogleFonts.vazirmatn(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              Text(
                'برای شروع کلیک کنید',
                style: GoogleFonts.vazirmatn(
                  fontSize: 12,
                  color: theme.colorScheme.onSurface.withOpacity(0.5),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 180,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(left: 24, right: 24),
            itemCount: _inspirations.length,
            itemBuilder: (context, index) {
              final inspiration = _inspirations[index];
              final gradientColors =
                  (inspiration['gradient'] as List<Color>);

              return GestureDetector(
                onTap: () {
                  onSelectPrompt(inspiration['prompt'] as String);
                  _showSelectionSnackBar(context,
                      inspiration['prompt'] as String);
                },
                child: Container(
                  width: 280,
                  margin: EdgeInsets.only(
                    left: index == 0 ? 0 : 12,
                    right: index == _inspirations.length - 1 ? 24 : 0,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: LinearGradient(
                      colors: gradientColors,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: gradientColors.first.withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        right: 20,
                        top: 20,
                        child: Opacity(
                          opacity: 0.1,
                          child: Text(
                            inspiration['emoji'] as String,
                            style: const TextStyle(fontSize: 80),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              inspiration['emoji'] as String,
                              style: const TextStyle(fontSize: 40),
                            ),
                            const Spacer(),
                            Text(
                              inspiration['prompt'] as String,
                              style: GoogleFonts.vazirmatn(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                height: 1.4,
                              ),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.3),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.auto_awesome,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'استفاده از این ایده',
                                    style: GoogleFonts.vazirmatn(
                                      fontSize: 12,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _showSelectionSnackBar(BuildContext context, String prompt) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'ایده انتخاب شد! دکمه "ساختن تصویر" را بزنید 🎯',
          style: GoogleFonts.vazirmatn(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}