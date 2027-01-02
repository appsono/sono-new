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

import 'package:sono/l10n/localizations.dart';

import 'package:flutter/material.dart';
import 'package:sono/db/database.dart';
import 'package:sono/pages/library/library_cards.dart';
import 'package:sono/router/routes.dart';
import 'package:sono/router/tab_navigation.dart';
import 'package:sono/theme/icons.dart';
import 'package:sono/theme/tokens.dart';
import 'package:sono/theme/theme.dart';
import 'package:sono/services/update_service.dart';
import 'package:sono/widgets/header.dart';
import 'package:sono/widgets/changelog_sheet.dart';

class _CardData {
  final String title;
  final String icon;
  final Color iconColor;
  final VoidCallback onTap;
  const _CardData(this.title, this.icon, this.iconColor, this.onTap);
}

typedef _Row = ({_CardData short, _CardData long, bool shortFirst});

class LibraryPage extends StatefulWidget {
  final SonoDatabase db;
  final VoidCallback? onOpenSettings;
  const LibraryPage({required this.db, this.onOpenSettings, super.key});

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  List<_Row> _cardRows(AppLocalizations l) {
    final c = context.sono;

    return [
      (
        short: _CardData(
          l.libraryCardPlaylists,
          IconsSheet.playlistFilled,
          c.accentBlue,
          () => context.pushInTab(SonoRoutes.playlists),
        ),
        long: _CardData(
          l.libraryCardLikedSongs,
          IconsSheet.heartFilled,
          c.primary,
          () => context.pushInTab(SonoRoutes.likedSongs),
        ),
        shortFirst: true,
      ),
      (
        short: _CardData(
          l.commonAlbums,
          IconsSheet.albumFilled,
          c.accentOrange,
          () => context.pushInTab(SonoRoutes.albums),
        ),
        long: _CardData(
          l.libraryCardFavoriteAlbums,
          IconsSheet.favoriteAlbumFilled,
          c.accentPurple,
          () => context.pushInTab(SonoRoutes.favoriteAlbums),
        ),
        shortFirst: false,
      ),
      (
        short: _CardData(
          l.commonArtists,
          IconsSheet.artistFilled,
          c.accentTeal,
          () => context.pushInTab(SonoRoutes.artists),
        ),
        long: _CardData(
          l.libraryCardFavoriteArtists,
          IconsSheet.favoriteArtistFilled,
          c.accentRed,
          () => context.pushInTab(SonoRoutes.favoriteArtists),
        ),
        shortFirst: true,
      ),
      (
        short: _CardData(
          l.libraryCardGenres,
          IconsSheet.genreFilled,
          c.accentAmber,
          () => context.pushInTab(SonoRoutes.genres),
        ),
        long: _CardData(
          l.libraryCardSongs,
          IconsSheet.songFilled,
          c.accentGreen,
          () => context.pushInTab(SonoRoutes.songs),
        ),
        shortFirst: false,
      ),
    ];
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final rows = _cardRows(l);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ==== header ====
          StreamBuilder<Profile?>(
            stream: widget.db.watchProfile(),
            builder: (context, snap) {
              final profile = snap.data;
              return SonoStickyHeader(
                child: SonoHeader(
                  pageTitle: l.commonLibrary,
                  avatar: profile?.avatar,
                  onProfileTap: () {
                    //will open sidebar later
                  },
                  actions: [
                    SonoHeaderAction(
                      icon: IconsSheet.bellOutlined,
                      tooltip: l.homeHeaderNewsAndUpdates,
                      badge: UpdateService.hasPending,
                      onTap: () => ChangelogSheet.show(context),
                    ),
                    SonoHeaderAction(
                      icon: IconsSheet.settingsOutlined,
                      tooltip: l.commonSettings,
                      onTap: () => widget.onOpenSettings?.call(),
                    ),
                  ],
                ),
              );
            },
          ),

          // ==== cards ====
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList.separated(
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemCount: rows.length,
              itemBuilder: (context, index) {
                final row = rows[index];

                final shortCard = SizedBox(
                  width: SonoLibraryCards.shortWidth,
                  child: SonoLibraryCards(
                    title: row.short.title,
                    icon: row.short.icon,
                    iconColor: row.short.iconColor,
                    onTap: row.short.onTap,
                  ),
                );

                final longCard = Expanded(
                  child: SonoLibraryCards(
                    title: row.long.title,
                    icon: row.long.icon,
                    iconColor: row.long.iconColor,
                    onTap: row.long.onTap,
                  ),
                );

                return Row(
                  children: row.shortFirst
                      ? [shortCard, const SizedBox(width: 12), longCard]
                      : [longCard, const SizedBox(width: 12), shortCard],
                );
              },
            ),
          ),

          // ==== bottom clearance ====
          SliverToBoxAdapter(
            child: SizedBox(
              height: SonoSizes.listBottomInset(context, bars: 2),
            ),
          ),
        ],
      ),
    );
  }
}
