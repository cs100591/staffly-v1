import 'package:flutter/material.dart';
import 'package:staffly_v1/config/theme.dart';

/// Base Card Component
///
/// Usage:
/// ```dart
/// SCard(
///   child: Text('Content'),
/// )
/// ```
class SCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final EdgeInsets margin;
  final Color? backgroundColor;
  final double? width;
  final double? height;
  final VoidCallback? onTap;
  final bool hasShadow;
  final Border? border;
  final BorderRadius? borderRadius;
  final Widget? header;
  final Widget? footer;

  const SCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.cardPadding),
    this.margin = const EdgeInsets.all(0),
    this.backgroundColor,
    this.width,
    this.height,
    this.onTap,
    this.hasShadow = true,
    this.border,
    this.borderRadius,
    this.header,
    this.footer,
  });

  /// Compact card with less padding
  const SCard.compact({
    super.key,
    required this.child,
    this.margin = const EdgeInsets.all(0),
    this.backgroundColor,
    this.width,
    this.height,
    this.onTap,
    this.hasShadow = true,
    this.border,
    this.borderRadius,
    this.header,
    this.footer,
  }) : padding = const EdgeInsets.all(AppSpacing.md);

  @override
  Widget build(BuildContext context) {
    Widget cardContent = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (header != null) ...[
          header!,
          if (padding.vertical > 0) const SizedBox(height: AppSpacing.md),
        ],
        child,
        if (footer != null) ...[
          if (padding.vertical > 0) const SizedBox(height: AppSpacing.md),
          footer!,
        ],
      ],
    );

    Widget card = Container(
      width: width,
      height: height,
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.background,
        borderRadius:
            borderRadius ?? BorderRadius.circular(AppBorderRadius.card),
        border: border ?? Border.all(color: AppColors.border),
        boxShadow: hasShadow ? AppShadows.sm : null,
      ),
      child: cardContent,
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius:
            borderRadius ?? BorderRadius.circular(AppBorderRadius.card),
        child: card,
      );
    }

    return card;
  }
}

/// Card Header Component
class SCardHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final IconData? icon;

  const SCardHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, size: 20, color: AppColors.textSecondary),
          const SizedBox(width: AppSpacing.sm),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTypography.h4),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(subtitle!, style: AppTypography.bodySmall),
              ],
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

/// Stats Card Component
class SStatsCard extends StatelessWidget {
  final String title;
  final String value;
  final String? subtitle;
  final IconData icon;
  final Color? color;
  final VoidCallback? onTap;

  const SStatsCard({
    super.key,
    required this.title,
    required this.value,
    this.subtitle,
    required this.icon,
    this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final iconColor = color ?? AppColors.primary;

    return SCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppBorderRadius.md),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.bodySmall),
                const SizedBox(height: 2),
                Text(value, style: AppTypography.h3),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!, style: AppTypography.caption),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
