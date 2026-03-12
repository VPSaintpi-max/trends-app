import 'package:flutter/material.dart';

/// Shortcuts so screens don't hardcode dark colours.
extension AppColors on BuildContext {
  Color get appBg      => Theme.of(this).scaffoldBackgroundColor;
  Color get appSurface => Theme.of(this).colorScheme.surface;
  Color get appBorder  => Theme.of(this).brightness == Brightness.dark
      ? const Color(0xFF2A2A2A)
      : const Color(0xFFE5E0D8);
  Color get appText    => Theme.of(this).colorScheme.onSurface;
  Color get appSubtext => Theme.of(this).colorScheme.onSurface.withValues(alpha: 0.55);
  Color get appHint    => Theme.of(this).colorScheme.onSurface.withValues(alpha: 0.35);
  bool  get isDark     => Theme.of(this).brightness == Brightness.dark;
}
