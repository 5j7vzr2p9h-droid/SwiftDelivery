import 'package:flutter/material.dart';

final class AppColors extends ThemeExtension<AppColors> {
  final Color? success,
    /// A soft tint of the primary color, behind the status chips and the order's total.
    highlightContainer,
    onHighlightContainer,
    /// Behind the secondary buttons and the icons' boxes.
    mutedContainer,
    subtitle;

  const AppColors({
    required this.success,
    required this.highlightContainer,
    required this.onHighlightContainer,
    required this.mutedContainer,
    required this.subtitle
  });

  @override
  AppColors copyWith({
    Color? success,
    Color? highlightContainer,
    Color? onHighlightContainer,
    Color? mutedContainer,
    Color? subtitle
  })
  => AppColors(
    success: success ?? this.success,
    highlightContainer: highlightContainer ?? this.highlightContainer,
    onHighlightContainer: onHighlightContainer ?? this.onHighlightContainer,
    mutedContainer: mutedContainer ?? this.mutedContainer,
    subtitle: subtitle ?? this.subtitle
  );

  @override
  AppColors lerp(AppColors? other, double t)
  => other is! AppColors ? this : AppColors(
    success: Color.lerp(success, other.success, t),
    highlightContainer: Color.lerp(highlightContainer, other.highlightContainer, t),
    onHighlightContainer: Color.lerp(onHighlightContainer, other.onHighlightContainer, t),
    mutedContainer: Color.lerp(mutedContainer, other.mutedContainer, t),
    subtitle: Color.lerp(subtitle, other.subtitle, t)
  );

  static AppColors of(BuildContext context)
  => Theme.of(context).extension<AppColors>()!;
}
