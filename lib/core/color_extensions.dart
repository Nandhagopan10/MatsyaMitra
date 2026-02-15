import 'package:flutter/painting.dart';

extension ColorExtensions on Color {
  /// Compatibility shim for `.withValues(alpha: double)` used across the
  /// codebase. Returns the color with the requested opacity.
  Color withValues({double? alpha}) {
    if (alpha == null) return this;
    return withOpacity(alpha.clamp(0.0, 1.0));
  }
}
