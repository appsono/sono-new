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

import 'package:sono/db/database.dart';
import 'package:sono/theme/tokens.dart';
import 'package:sono/widgets/header.dart';
import 'package:sono/widgets/list_row.dart';
import 'package:sono/widgets/mini_player.dart';
import 'package:sono/pages/library/library_sheets.dart';
import 'package:sono/pages/library/subpages/album_detail_page.dart';

enum AlbumListSource { all, search }

class AlbumsPage extends StatefulWidget {
  final SonoDatabase db;
  final AlbumListSource source;
  final String? query;
  final String? title;

  const AlbumsPage({
    required this.db,
    this.source = AlbumListSource.all,
    this.query,
    this.title,
    super.key,
  });

  @override
  State<AlbumsPage> createState() => _AlbumsPageState();
}

class _AlbumsPageState extends State<AlbumsPage> {
  List<AlbumWithArtistViewData>? _albums;
  Map<int, String>? _coverPaths;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final albums = switch (widget.source) {
      AlbumListSource.all => await widget.db.getAllAlbumsWithArtists(),
      AlbumListSource.search => await widget.db.searchAlbums(
        widget.query ?? '',
      ),
    };
    albums.sort(
      (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
    );

    //first-song path per album for cover extraction
    final coverPaths = <int, String>{};
    for (final a in albums) {
      final songs = await widget.db.getSongsByAlbum(a.id);
      if (songs.isNotEmpty) coverPaths[a.id] = songs.first.path;
    }

    if (!mounted) return;
    setState(() {
      _albums = albums;
      _coverPaths = coverPaths;
    });
  }

  String _title(AppLocalizations l) {
    if (widget.title != null) widget.title!;
    return switch (widget.source) {
      AlbumListSource.all => l.commonAlbums,
      AlbumListSource.search => widget.query ?? l.commonAlbums,
    };
  }

  Future<void> _openSheet(AlbumWithArtistViewData album) =>
      LibrarySheets.openForAlbum(context: context, db: widget.db, album: album);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final albums = _albums;

    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // ==== header ====
              SonoStickyHeader(
                child: SonoHeader(
                  backButton: true,
                  pageTitle: _title(l),
                  onBackTap: () => Navigator.of(context).pop(),
                  actions: const [],
                ),
              ),

              // ==== body ====
              if (albums == null)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (albums.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: Text(l.libraryEmptyAlbums)),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  sliver: SliverList.separated(
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemCount: albums.length,
                    itemBuilder: (context, i) {
                      final a = albums[i];
                      return SonoListRow(
                        coverPath: _coverPaths?[a.id] ?? '',
                        title: a.title,
                        subtitle: a.artistName ?? l.commonUnknownArtist,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                AlbumDetailPage(db: widget.db, albumId: a.id),
                          ),
                        ),
                        onLongPress: () => _openSheet(a),
                        onMore: () => _openSheet(a),
                      );
                    },
                  ),
                ),
              // ==== bottom clearance ====
              SliverToBoxAdapter(
                child: SizedBox(height: SonoSizes.listBottomInset(context)),
              ),
            ],
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: SonoSizes.floatingBarBottom(context),
            child: SonoMiniPlayer(db: widget.db, navBarVisible: false),
          ),
        ],
      ),
    );
  }
}
