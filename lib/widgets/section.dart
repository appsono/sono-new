// Copyright (C) 2026-2027 mathiiiiiis
//
// This program is free software: you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation, either version 3 of the License, or
// (at your option) any later version.
//
// This program is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
// GNU General Public License for more details.

import 'package:flutter/material.dart';

import 'package:sono/l10n/localizations.dart';

import 'package:sono/theme/sizing.dart';
import 'package:sono/theme/theme.dart';
import 'package:sono/theme/icons.dart';
import 'package:sono/services/appearance_service.dart';

const double _seeAllSize = 45;

class SonoSection extends StatelessWidget {
  final String title;
  final TextStyle? titleStyle;
  final VoidCallback? onSeeAll;
  final double itemExtent;
  final double? spacing;
  final EdgeInsets? padding;
  final List<Widget> children;

  const SonoSection({
    required this.title,
    required this.itemExtent,
    required this.children,
    this.titleStyle,
    this.onSeeAll,
    this.spacing,
    this.padding,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final space = context.sizing.space;
    final padding = this.padding ?? EdgeInsets.symmetric(horizontal: space.s16);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SonoSectionHeader(
          title: title,
          titleStyle: titleStyle,
          onSeeAll: onSeeAll,
          padding: padding,
        ),
        SizedBox(height: space.s12),
        SizedBox(
          height: itemExtent,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.only(left: padding.left, right: padding.right),
            itemCount: children.length,
            separatorBuilder: (_, _) => SizedBox(width: spacing ?? space.s12),
            itemBuilder: (_, index) => children[index],
          ),
        ),
      ],
    );
  }
}

class SonoSectionHeader extends StatelessWidget {
  final String title;
  final TextStyle? titleStyle;
  final VoidCallback? onSeeAll;
  final EdgeInsets? padding;

  const SonoSectionHeader({
    required this.title,
    this.titleStyle,
    this.onSeeAll,
    this.padding,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          padding ?? EdgeInsets.symmetric(horizontal: context.sizing.space.s16),
      child: Row(
        children: [
          Text(title, style: context.text.displaySmall!.merge(titleStyle)),
          const Spacer(),
          if (onSeeAll != null) SonoSeeAll(onTap: onSeeAll!),
        ],
      ),
    );
  }
}

/// See all control for a section header
///
/// Pass [style] to override current appearance
class SonoSeeAll extends StatelessWidget {
  final VoidCallback onTap;
  final SeeAllStyle? style;

  const SonoSeeAll({required this.onTap, this.style, super.key});

  @override
  Widget build(BuildContext context) {
    final pinned = style;
    if (pinned != null) return _build(context, pinned);

    return ValueListenableBuilder<SeeAllStyle>(
      valueListenable: AppearanceService.seeAllStyleNotifier,
      builder: (context, current, _) => _build(context, current),
    );
  }

  Widget _build(BuildContext context, SeeAllStyle style) {
    final colors = context.sono;
    final sizing = context.sizing;
    final seeAllSize = _seeAllSize * sizing.scale;
    final l = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final labelStyle = context.text.bodyMedium!.copyWith(
      fontWeight: FontWeight.w600,
      color: colors.textSecondary,
    );

    return switch (style) {
      // ==== filled circle ====
      SeeAllStyle.button => GestureDetector(
        onTap: onTap,
        child: Container(
          width: seeAllSize,
          height: seeAllSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isDark ? colors.textLight : colors.textDark,
          ),
          child: Center(
            child: RotatedBox(
              quarterTurns: 2,
              child: IconsSheet.svg(
                IconsSheet.backOutlined,
                size: sizing.icon.i18,
                color: isDark ? colors.textDark : colors.textLight,
              ),
            ),
          ),
        ),
      ),

      // ==== plain label ====
      SeeAllStyle.text => GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        //keeps row height stable against 45px button
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: seeAllSize),
          child: Center(child: Text(l.commonSeeAll, style: labelStyle)),
        ),
      ),

      // ==== label + chevron ====
      SeeAllStyle.arrow => GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: seeAllSize),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(child: Text(l.commonSeeAll, style: labelStyle)),
              SizedBox(width: sizing.space.s4),
              RotatedBox(
                quarterTurns: 2,
                child: IconsSheet.svg(
                  IconsSheet.backOutlined,
                  size: sizing.icon.i18,
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    };
  }
}
