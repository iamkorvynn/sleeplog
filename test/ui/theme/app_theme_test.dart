import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sleeplog/ui/theme/app_colors.dart';
import 'package:sleeplog/ui/theme/app_theme.dart';

void main() {
  group('AppTheme Tests', () {
    test('darkTheme uses Stitch night navy palette and 20dp rounded cards', () {
      final theme = AppTheme.darkTheme;
      expect(theme.brightness, Brightness.dark);
      expect(theme.scaffoldBackgroundColor, AppColors.darkBackground);
      expect(theme.colorScheme.primary, AppColors.accentAmber);
      expect(theme.colorScheme.secondary, AppColors.secondary);
      expect(theme.colorScheme.error, AppColors.danger);
      expect(theme.cardTheme.color, AppColors.darkCard);
      final shape = theme.cardTheme.shape as RoundedRectangleBorder;
      expect(shape.borderRadius, BorderRadius.circular(20));
    });

    test('lightTheme enforces dark-only theme', () {
      final light = AppTheme.lightTheme;
      expect(light.brightness, Brightness.dark);
      expect(light.scaffoldBackgroundColor, AppColors.darkBackground);
    });
  });
}
