import 'package:flutter/material.dart';
import 'package:staffly_v1/config/theme.dart';

/// Base Button Component
///
/// Usage:
/// ```dart
/// SButton.primary(
///   onPressed: () {},
///   label: 'Submit',
/// )
/// ```
class SButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String label;
  final SButtonType type;
  final SButtonSize size;
  final IconData? icon;
  final bool isLoading;
  final bool isFullWidth;
  final bool isDisabled;

  const SButton.primary({
    super.key,
    required this.onPressed,
    required this.label,
    this.size = SButtonSize.medium,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = false,
    this.isDisabled = false,
  }) : type = SButtonType.primary;

  const SButton.secondary({
    super.key,
    required this.onPressed,
    required this.label,
    this.size = SButtonSize.medium,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = false,
    this.isDisabled = false,
  }) : type = SButtonType.secondary;

  const SButton.outline({
    super.key,
    required this.onPressed,
    required this.label,
    this.size = SButtonSize.medium,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = false,
    this.isDisabled = false,
  }) : type = SButtonType.outline;

  const SButton.ghost({
    super.key,
    required this.onPressed,
    required this.label,
    this.size = SButtonSize.medium,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = false,
    this.isDisabled = false,
  }) : type = SButtonType.ghost;

  const SButton.danger({
    super.key,
    required this.onPressed,
    required this.label,
    this.size = SButtonSize.medium,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = false,
    this.isDisabled = false,
  }) : type = SButtonType.danger;

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = (isLoading || isDisabled) ? null : onPressed;

    Widget button;

    switch (type) {
      case SButtonType.primary:
        button = _buildElevatedButton(
          effectiveOnPressed,
          AppColors.primary,
          AppColors.textInverse,
        );
        break;
      case SButtonType.secondary:
        button = _buildElevatedButton(
          effectiveOnPressed,
          AppColors.secondaryDark,
          AppColors.textPrimary,
        );
        break;
      case SButtonType.outline:
        button = _buildOutlinedButton(effectiveOnPressed);
        break;
      case SButtonType.ghost:
        button = _buildTextButton(effectiveOnPressed);
        break;
      case SButtonType.danger:
        button = _buildElevatedButton(
          effectiveOnPressed,
          AppColors.danger,
          AppColors.textInverse,
        );
        break;
    }

    if (isFullWidth) {
      return SizedBox(width: double.infinity, child: button);
    }

    return button;
  }

  Widget _buildElevatedButton(
    VoidCallback? onPressed,
    Color backgroundColor,
    Color foregroundColor,
  ) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: foregroundColor,
        padding: _getPadding(),
        minimumSize: _getMinimumSize(),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppBorderRadius.button),
        ),
      ),
      child: _buildChild(foregroundColor),
    );
  }

  Widget _buildOutlinedButton(VoidCallback? onPressed) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: const BorderSide(color: AppColors.primary),
        padding: _getPadding(),
        minimumSize: _getMinimumSize(),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppBorderRadius.button),
        ),
      ),
      child: _buildChild(AppColors.primary),
    );
  }

  Widget _buildTextButton(VoidCallback? onPressed) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        padding: _getPadding(),
        minimumSize: _getMinimumSize(),
      ),
      child: _buildChild(AppColors.primary),
    );
  }

  Widget _buildChild(Color contentColor) {
    if (isLoading) {
      return SizedBox(
        height: _getTextSize(),
        width: _getTextSize(),
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(contentColor),
        ),
      );
    }

    if (icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: _getIconSize()),
          const SizedBox(width: AppSpacing.sm),
          Text(
            label,
            style: AppTypography.button.copyWith(
              fontSize: _getTextSize(),
              color: contentColor,
            ),
          ),
        ],
      );
    }

    return Text(
      label,
      style: AppTypography.button.copyWith(
        fontSize: _getTextSize(),
        color: contentColor,
      ),
    );
  }

  EdgeInsets _getPadding() {
    switch (size) {
      case SButtonSize.small:
        return const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        );
      case SButtonSize.medium:
        return const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        );
      case SButtonSize.large:
        return const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.md + 4,
        );
    }
  }

  Size _getMinimumSize() {
    switch (size) {
      case SButtonSize.small:
        return const Size(0, 32);
      case SButtonSize.medium:
        return const Size(0, 44);
      case SButtonSize.large:
        return const Size(0, 52);
    }
  }

  double _getTextSize() {
    switch (size) {
      case SButtonSize.small:
        return 12;
      case SButtonSize.medium:
        return 14;
      case SButtonSize.large:
        return 16;
    }
  }

  double _getIconSize() {
    switch (size) {
      case SButtonSize.small:
        return 16;
      case SButtonSize.medium:
        return 18;
      case SButtonSize.large:
        return 20;
    }
  }
}

enum SButtonType { primary, secondary, outline, ghost, danger }

enum SButtonSize { small, medium, large }
