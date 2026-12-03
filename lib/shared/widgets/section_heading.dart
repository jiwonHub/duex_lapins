import 'package:deux_lapins/core/theme/app_theme.dart';
import 'package:deux_lapins/core/theme/app_typography.dart';
import 'package:flutter/material.dart';

class SectionHeading extends StatelessWidget {
  const SectionHeading({
    super.key,
    required this.title,
    this.trailing,
    this.index,
  });

  final String title;
  final Widget? trailing;
  final String? index;

  @override
  Widget build(BuildContext context) {
    final mobile = MediaQuery.sizeOf(context).width < 720;

    if (!mobile) {
      return Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (index != null) ...[
                Text(
                  index!,
                  style: AppTypography.label(
                    fontSize: 9,
                    letterSpacing: 1.45,
                    color: AppTheme.muted,
                  ),
                ),
                const SizedBox(width: 14),
              ],
              Text(
                title,
                style: AppTypography.serif(
                  fontSize: 26,
                  height: 1,
                  letterSpacing: 0.55,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 20),
              const Expanded(
                child: Divider(height: 1),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 14),
                trailing!,
              ],
            ],
          ),
        ],
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 420;

        final heading = Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (index != null) ...[
              Text(
                index!,
                style: AppTypography.label(
                  fontSize: 9,
                  letterSpacing: 1.45,
                  color: AppTheme.muted,
                ),
              ),
              SizedBox(width: compact ? 10 : 14),
            ],
            Flexible(
              child: Text(
                title,
                style: AppTypography.serif(
                  fontSize: compact ? 24 : 26,
                  height: 1.1,
                  letterSpacing: 0.55,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        );

        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              heading,
              if (trailing != null)
                Align(
                  alignment: Alignment.centerRight,
                  child: trailing!,
                ),
              const SizedBox(height: 10),
              const Divider(height: 1),
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Flexible(
              flex: 4,
              child: heading,
            ),
            const SizedBox(width: 20),
            const Expanded(
              child: Divider(height: 1),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 14),
              Flexible(
                flex: 2,
                child: trailing!,
              ),
            ],
          ],
        );
      },
    );
  }
}
