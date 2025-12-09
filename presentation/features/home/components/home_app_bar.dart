import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeAppBar extends StatelessWidget {
  const HomeAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SliverAppBar(
      expandedHeight: 160, // ارتفاع زمانی که باز است
      collapsedHeight: 80,  // ارتفاع زمانی که جمع شده
      floating: true,
      pinned: true,
      backgroundColor: Colors.transparent,
      flexibleSpace: LayoutBuilder(
        builder: (context, constraints) {
          return FlexibleSpaceBar(
            collapseMode: CollapseMode.pin,
            background: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [const Color(0xFF1E1B4B), const Color(0xFF312E81)]
                      : [const Color(0xFF8B5CF6), const Color(0xFF7C3AED)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min, // مهم: از min استفاده کنیم
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // عنوان و توضیحات
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '✨ عکس‌ساز هوشمند',
                            style: GoogleFonts.vazirmatn(
                              fontSize: constraints.maxHeight > 100 ? 28 : 22,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'با هوش مصنوعی تصاویر خلق کن',
                            style: GoogleFonts.vazirmatn(
                              fontSize: constraints.maxHeight > 100 ? 14 : 12,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // کادر اطلاع‌رسانی
                      Flexible( // از Flexible استفاده کنید
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.white.withOpacity(0.2)),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.auto_awesome,
                                  color: Colors.yellow.shade300, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'ایده خود را بنویسید و تصویر خلق کنید',
                                  style: GoogleFonts.vazirmatn(
                                    fontSize: constraints.maxHeight > 100 ? 13 : 11,
                                    color: Colors.white.withOpacity(0.9),
                                    fontWeight: FontWeight.w500,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}