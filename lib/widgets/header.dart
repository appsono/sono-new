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

import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:sono/l10n/localizations.dart';
import 'package:sono/theme/sizing.dart';

import 'package:sono/theme/theme.dart';
import 'package:sono/theme/tokens.dart';
import 'package:sono/theme/icons.dart';
import 'package:sono/widgets/profile_circle.dart';

const double _elementHeight = 52;
const double _stickyHeight = 68;
const double _buttonSize = 36;

/// A single tappable icon in header action pill
class SonoHeaderAction {
  final String icon;
  final String tooltip;
  final VoidCallback onTap;
  final ValueListenable<bool>? badge;

  const SonoHeaderAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.badge,
  });
}

/// App wide top header
///
/// two states controlled by [isHomePage]
/// > true: avatar + time-based greeting + action pill
/// > false: " + page title + "
///
/// Avatar falls back to placeholder when [avatar] is null
/// the greeting falls back to a random phrase when [username] is null
/// action pill renders [actions] as icon buttons in a rounded pill
class SonoHeader extends StatelessWidget {
  final bool isHomePage;
  final bool backButton;
  final String? pageTitle;
  final Uint8List? avatar;
  final String? username;
  final List<SonoHeaderAction> actions;
  final VoidCallback? onProfileTap;
  final VoidCallback? onBackTap;
  final Color? foregroundOverride;

  const SonoHeader({
    required this.actions,
    this.isHomePage = false,
    this.backButton = false,
    this.pageTitle,
    this.avatar,
    this.username,
    this.onProfileTap,
    this.onBackTap,
    this.foregroundOverride,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final sizing = context.sizing;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        backButton
            ? _BackButton(onTap: onBackTap)
            : SonoProfileCircle(
                avatar: avatar,
                onTap: onProfileTap,
                size: _elementHeight * sizing.scale,
              ),
        SizedBox(width: sizing.space.s12),
        Expanded(
          child: isHomePage
              ? _TimeBasedGreeting(
                  username: username,
                  foreground: foregroundOverride,
                )
              : _PageTitle(
                  title: pageTitle ?? '',
                  foreground: foregroundOverride,
                ),
        ),
        if (actions.isNotEmpty) ...[
          SizedBox(width: sizing.space.s12),
          _ActionPill(actions: actions),
        ],
      ],
    );
  }
}

class _TimeBasedGreeting extends StatefulWidget {
  final String? username;
  final Color? foreground;
  const _TimeBasedGreeting({this.username, this.foreground});

  @override
  State<_TimeBasedGreeting> createState() => _TimeBasedGreetingState();
}

class _TimeBasedGreetingState extends State<_TimeBasedGreeting> {
  late final int _fallbackIndex;
  Timer? _timer;
  int _tick = 0; //only used to force rebuild when boundary crosses

  static const _fallbackCount = 10;

  @override
  void initState() {
    super.initState();
    _fallbackIndex = Random().nextInt(_fallbackCount);
    //recheck every minute in case phrase boundary is crossed
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() => _tick++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _greetingFor(AppLocalizations l, int hour) {
    if (hour >= 4 && hour < 6) return l.homeGreetingEarlyBird;
    if (hour >= 6 && hour < 11) return l.homeGreetingMorning;
    if (hour >= 11 && hour < 14) return l.homeGreetingMidday;
    if (hour >= 14 && hour < 17) return l.homeGreetingAfternoon;
    if (hour >= 17 && hour < 20) return l.homeGreetingEvening;
    if (hour >= 20 && hour < 24) return l.homeGreetingNight;
    return l.homeGreetingLate;
  }

  //fallback phrases shown when no username is set
  String _fallbackFor(AppLocalizations l, int index) {
    switch (index) {
      case 0:
        return l.homeFallbackPhrase1;
      case 1:
        return l.homeFallbackPhrase2;
      case 2:
        return l.homeFallbackPhrase3;
      case 3:
        return l.homeFallbackPhrase4;
      case 4:
        return l.homeFallbackPhrase5;
      case 5:
        return l.homeFallbackPhrase6;
      case 6:
        return l.homeFallbackPhrase7;
      case 7:
        return l.homeFallbackPhrase8;
      case 8:
        return l.homeFallbackPhrase9;
      default:
        return l.homeFallbackPhrase10;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.sono;
    final l = AppLocalizations.of(context);
    final greeting = _greetingFor(l, DateTime.now().hour);
    final sub = widget.username ?? _fallbackFor(l, _fallbackIndex);
    final fg = widget.foreground;
    final primary = fg ?? colors.textPrimary;
    final secondary = fg != null
        ? fg.withValues(alpha: 0.75)
        : colors.textSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$greeting,',
          style: context.text.bodySmall!.copyWith(color: secondary),
        ),
        Text(
          sub,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.titleLarge!.copyWith(
            fontWeight: FontWeight.w700,
            color: primary,
          ),
        ),
      ],
    );
  }
}

// ==== page title ====

class _PageTitle extends StatelessWidget {
  final String title;
  final Color? foreground;
  const _PageTitle({required this.title, this.foreground});

  @override
  Widget build(BuildContext context) {
    final colors = context.sono;
    return Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: context.text.headlineLarge!.copyWith(
        fontWeight: FontWeight.w700,
        color: foreground ?? colors.textPrimary,
      ),
    );
  }
}

// ==== back button ====

class _BackButton extends StatelessWidget {
  final VoidCallback? onTap;

  const _BackButton({this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.sono;
    final sizing = context.sizing;
    final size = _elementHeight * sizing.scale;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: onTap,
      child: SizedBox(
        width: size,
        height: size,
        child: Center(
          child: IconsSheet.svg(
            IconsSheet.backFilled,
            size: sizing.icon.i24,
            color: c.textPrimary,
          ),
        ),
      ),
    );
  }
}

// ==== action pills ====

class _ActionPill extends StatelessWidget {
  final List<SonoHeaderAction> actions;
  const _ActionPill({required this.actions});

  @override
  Widget build(BuildContext context) {
    if (actions.isEmpty) return const SizedBox.shrink();
    final colors = context.sono;
    final sizing = context.sizing;
    final buttonSize = _buttonSize * sizing.scale;

    return Container(
      height: _elementHeight * sizing.scale,
      decoration: BoxDecoration(
        color: colors.bgContainer,
        borderRadius: BorderRadius.circular(sizing.navBarRadius),
        border: Border.all(color: colors.borderLight10, width: 2),
      ),
      padding: EdgeInsets.all(sizing.space.s4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: actions.map((action) {
          final icon = IconsSheet.svg(
            action.icon,
            size: sizing.icon.i24,
            color: colors.textSecondary,
          );
          return Tooltip(
            message: action.tooltip,
            child: IconButton(
              icon: action.badge == null
                  ? icon
                  : _ActionBadge(listenable: action.badge!, child: icon),
              onPressed: action.onTap,
              padding: EdgeInsets.zero,
              constraints: BoxConstraints(
                minWidth: buttonSize,
                minHeight: buttonSize,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// dot drawn on a header action when something needs attention
class _ActionBadge extends StatelessWidget {
  final ValueListenable<bool> listenable;
  final Widget child;
  static const double _dot = 9;

  const _ActionBadge({required this.listenable, required this.child});

  @override
  Widget build(BuildContext context) {
    final colors = context.sono;
    final sizing = context.sizing;
    final dot = _dot * sizing.scale;
    return ValueListenableBuilder<bool>(
      valueListenable: listenable,
      builder: (context, on, _) => Stack(
        clipBehavior: Clip.none,
        children: [
          child,
          Positioned(
            top: -1,
            right: -1,
            child: AnimatedScale(
              scale: on ? 1 : 0,
              duration: SonoDurations.fast,
              curve: Curves.easeOutBack,
              child: Container(
                width: dot,
                height: dot,
                decoration: BoxDecoration(
                  color: colors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: colors.bgContainer,
                    width: sizing.borderWidth,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// ==== sticky header wrapper ====

/// Pinned sliver header. Gains background and rouded bottom corners
/// once contend scrolls beneath it
class SonoStickyHeader extends StatelessWidget {
  final Widget child;

  const SonoStickyHeader({required this.child, super.key});

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final colors = context.sono;
    final sizing = context.sizing;

    return SliverPersistentHeader(
      pinned: true,
      delegate: _StickyHeaderDelegate(
        child: child,
        totalHeight: _stickyHeight * sizing.scale + topInset,
        topInset: topInset,
        background: context.sono.bgContainer,
        borderColor: colors.borderLight10,
      ),
    );
  }
}

class _StickyHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  final double totalHeight;
  final double topInset;
  final Color background;
  final Color borderColor;

  const _StickyHeaderDelegate({
    required this.child,
    required this.totalHeight,
    required this.topInset,
    required this.background,
    required this.borderColor,
  });

  @override
  double get minExtent => totalHeight;

  @override
  double get maxExtent => totalHeight;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final sizing = context.sizing;
    final scrolled = shrinkOffset > 0 || overlapsContent;
    final t = scrolled ? 1.0 : 0.0;

    return AnimatedContainer(
      height: totalHeight,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: background.withValues(alpha: t),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(sizing.radius.r16 * t),
          bottomRight: Radius.circular(sizing.radius.r16 * t),
        ),
        border: Border.all(
          color: borderColor.withValues(alpha: borderColor.a * t),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        sizing.space.s16,
        sizing.space.s4 + topInset,
        sizing.space.s16,
        sizing.space.s4,
      ),
      child: child,
    );
  }

  @override
  bool shouldRebuild(covariant _StickyHeaderDelegate old) =>
      old.child != child ||
      old.totalHeight != totalHeight ||
      old.totalHeight != topInset ||
      old.background != background ||
      old.borderColor != borderColor;
}
