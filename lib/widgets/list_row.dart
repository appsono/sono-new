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

import 'package:sono/theme/sizing.dart';
import 'package:sono/theme/theme.dart';
import 'package:sono/widgets/bouncy_tap.dart';
import 'package:sono/widgets/cover_art.dart';
import 'package:sono/theme/icons.dart';

/// One-line library row: cover, title, optional subtitle, optional trailing
///
/// Please use this every time you have a list of songs (vertical) so
/// everything feels consistent. thanks
class SonoListRow extends StatelessWidget {
  final String coverPath;
  final CoverShape coverShape;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget? leading;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onMore;

  static const double _height = 74;
  static const double _coverSize = 56;

  static double heightOf(BuildContext context) =>
      _height * context.sizing.scale;
  static double coverSizeOf(BuildContext context) =>
      _coverSize * context.sizing.scale;

  const SonoListRow({
    required this.coverPath,
    required this.title,
    required this.onTap,
    this.coverShape = CoverShape.rounded,
    this.subtitle,
    this.trailing,
    this.leading,
    this.onLongPress,
    this.onMore,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.sono;
    final sizing = context.sizing;
    final space = sizing.space;

    final content = Container(
      height: heightOf(context),
      padding: EdgeInsets.fromLTRB(space.s8, space.s8, space.s12, space.s8),
      decoration: BoxDecoration(
        color: c.bgContainer,
        borderRadius: BorderRadius.circular(sizing.radius.r16),
        border: Border.all(color: c.borderLight10),
      ),
      child: Row(
        children: [
          leading ??
              SonoCoverArt(
                path: coverPath,
                size: coverSizeOf(context),
                shape: coverShape,
                bordered: true,
              ),
          SizedBox(width: space.s14),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleMedium!.copyWith(
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
                ),
                if (subtitle != null) ...[
                  SizedBox(height: space.s2),
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall!.copyWith(
                      color: c.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (onMore != null) ...[
            SizedBox(width: space.s4),
            SonoListRowMoreButton(onTap: onMore!),
          ] else if (trailing != null) ...[
            SizedBox(width: space.s8),
            trailing!,
          ],
        ],
      ),
    );

    final tappable = BouncyTap(onTap: onTap, child: content);

    if (onLongPress == null) return tappable;
    return GestureDetector(
      onLongPress: onLongPress,
      behavior: HitTestBehavior.opaque,
      child: tappable,
    );
  }
}

// ==== more button ====
class SonoListRowMoreButton extends StatelessWidget {
  final VoidCallback onTap;
  const SonoListRowMoreButton({required this.onTap, super.key});

  static const double _width = 40;
  static const double _circle = 32;

  @override
  Widget build(BuildContext context) {
    final c = context.sono;
    final sizing = context.sizing;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: _width * sizing.scale,
        height: SonoListRow.heightOf(context),
        child: Center(
          child: SizedBox.square(
            dimension: _circle * sizing.scale,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: c.bgSurfaceHover,
              ),
              child: Center(
                child: SizedBox.square(
                  dimension: sizing.icon.i20,
                  child: IconsSheet.svg(
                    IconsSheet.moreOptionsVeticalFilled,
                    color: c.textSecondary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
