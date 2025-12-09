import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppTheme { light, dark }

final themeProvider = StateProvider<AppTheme>((ref) => AppTheme.light);