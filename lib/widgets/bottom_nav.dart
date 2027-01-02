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
import 'package:flutter_svg/flutter_svg.dart';

import 'package:sono/l10n/localizations.dart';
import 'package:sono/theme/sizing.dart';

import 'package:sono/theme/theme.dart';
import 'package:sono/theme/tokens.dart';
import 'package:sono/theme/icons.dart';

class SonoNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final bool miniPlayerVisible;

  const SonoNavBar({
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.miniPlayerVisible = false,
    super.key,
  });

  static const _items = [
    _NavItem(icon: IconsSheet.homeOutlined, iconFilled: IconsSheet.homeFilled),
    _NavItem(
      icon: IconsSheet.searchOutlined,
      iconFilled: IconsSheet.searchFilled,
    ),
    _NavItem(
      icon: IconsSheet.libraryOutlined,
      iconFilled: IconsSheet.libraryFilled,
    ),
  ];

  String _labeFor(AppLocalizations l, int index) {
    switch (index) {
      case 0:
        return l.navHome;
      case 1:
        return l.navSearch;
      case 2:
        return l.commonLibrary;
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.sono;
    final sizing = context.sizing;
    final l = AppLocalizations.of(context);

    final inner = Radius.circular(sizing.radius.r8);
    final outer = Radius.circular(sizing.navBarRadius);
    final radius = miniPlayerVisible
        ? BorderRadius.only(
            topLeft: inner,
            topRight: inner,
            bottomLeft: outer,
            bottomRight: outer,
          )
        : BorderRadius.all(outer);

    return Container(
      decoration: BoxDecoration(
        color: colors.bgNav,
        borderRadius: radius,
        border: Border.all(color: colors.borderLight10, width: 2),
        boxShadow: SonoShadows.navBar(Theme.of(context).brightness),
      ),
      padding: EdgeInsets.symmetric(vertical: sizing.space.s12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(_items.length, (i) {
          final item = _items[i];
          final selected = i == selectedIndex;

          return _NavBarItem(
            icon: item.icon,
            iconFilled: item.iconFilled,
            label: _labeFor(l, i),
            selected: selected,
            onTap: () => onDestinationSelected(i),
          );
        }),
      ),
    );
  }
}

class _NavItem {
  final String icon;
  final String iconFilled;
  const _NavItem({required this.icon, required this.iconFilled});
}

const double _labelMaxWidth = 120;

class _NavBarItem extends StatelessWidget {
  final String icon;
  final String iconFilled;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavBarItem({
    required this.icon,
    required this.iconFilled,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.sono;
    final sizing = context.sizing;
    final color = selected ? colors.textPrimary : colors.textSecondary;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: sizing.navItemWidth,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              selected ? iconFilled : icon,
              width: sizing.icon.i24,
              height: sizing.icon.i24,
              colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
            ),
            SizedBox(height: sizing.space.s4),
            SizedBox(
              height: sizing.space.s16,
              child: OverflowBox(
                maxWidth: _labelMaxWidth * sizing.scale,
                alignment: Alignment.center,
                child: Text(
                  label,
                  maxLines: 1,
                  softWrap: false,
                  textAlign: TextAlign.center,
                  style: context.text.labelMedium!.copyWith(
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: color,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
