import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class BottomNavBar extends StatelessWidget {
  final VoidCallback onHomeTap;
  final VoidCallback onHistoryTap;
  final VoidCallback onThemeTap;
  final VoidCallback onAboutTap;

  const BottomNavBar({
    super.key,
    required this.onHomeTap,
    required this.onHistoryTap,
    required this.onThemeTap,
    required this.onAboutTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.all(16),
      height: 70,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(
          color: theme.colorScheme.outline.withOpacity(0.1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(
            theme,
            icon: Icons.home,
            label: 'خانه',
            isActive: true,
            onTap: onHomeTap,
          ),
          _buildNavItem(
            theme,
            icon: Icons.history,
            label: 'تاریخچه',
            isActive: false,
            onTap: onHistoryTap,
          ),
          const SizedBox(width: 60),
          _buildNavItem(
            theme,
            icon: Icons.palette,
            label: 'تم',
            isActive: false,
            onTap: onThemeTap,
          ),
          _buildNavItem(
            theme,
            icon: Icons.info,
            label: 'درباره',
            isActive: false,
            onTap: onAboutTap,
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(
    ThemeData theme, {
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? theme.colorScheme.primary.withOpacity(0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isActive
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurface.withOpacity(0.5),
              size: 22,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.vazirmatn(
                fontSize: 10,
                color: isActive
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurface.withOpacity(0.5),
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}