import 'package:flutter/material.dart';

class AppHelpers {
  // نمایش SnackBar
  static void showSnackBar(BuildContext context, String message,
      {Color? backgroundColor, IconData? icon}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            if (icon != null) Icon(icon, color: Colors.white, size: 20),
            if (icon != null) const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: backgroundColor ?? Theme.of(context).colorScheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }
  
  // فرمت تاریخ فارسی
  static String formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inMinutes < 1) return 'همین الان';
    if (difference.inHours < 1) return '${difference.inMinutes} دقیقه پیش';
    if (difference.inDays < 1) return '${difference.inHours} ساعت پیش';
    if (difference.inDays < 7) return '${difference.inDays} روز پیش';
    
    return '${date.year}/${date.month}/${date.day}';
  }
  
  // درخواست دسترسی
  static Future<bool> requestPermission() async {
    // در اینجا می‌توانید از permission_handler استفاده کنید
    return true;
  }
  
  // کپی متن به کلیپ‌بورد
  static Future<void> copyToClipboard(BuildContext context, String text) async {
    // await Clipboard.setData(ClipboardData(text: text));
    showSnackBar(context, 'متن کپی شد 📋');
  }
}