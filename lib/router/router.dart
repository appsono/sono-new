// Copyright (C) 2026 mathiiiiiis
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

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:sono/pages/app_shell.dart';
//library pages
import 'package:sono/pages/library/subpages/album_detail_page.dart';
import 'package:sono/pages/library/subpages/albums_page.dart';
import 'package:sono/pages/library/subpages/artist_detail_page.dart';
import 'package:sono/pages/library/subpages/artist_discography_page.dart';
import 'package:sono/pages/library/subpages/artists_page.dart';
import 'package:sono/pages/library/subpages/favorite_albums_page.dart';
import 'package:sono/pages/library/subpages/favorite_artists_page.dart';
import 'package:sono/pages/library/subpages/genre_detail_page.dart';
import 'package:sono/pages/library/subpages/genres_page.dart';
import 'package:sono/pages/library/subpages/liked_songs_page.dart';
import 'package:sono/pages/library/subpages/playlist_detail_page.dart';
import 'package:sono/pages/library/subpages/playlists_page.dart';
import 'package:sono/pages/library/subpages/songs_page.dart';
//settings pages
import 'package:sono/pages/settings/settings_page.dart';
//other stuff
import 'package:sono/providers/core_providers.dart';
import 'package:sono/router/routes.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => AppShell(db: ref.read(databaseProvider)),
      ),
      GoRoute(
        path: SonoRoutes.settings,
        builder: (_, _) {
          final scanner = ref.read(libraryScannerProvider);
          return SettingsPage(
            db: ref.read(databaseProvider),
            onRescan: () => scanner.scan(force: true),
            scanProgress: scanner.progress,
          );
        },
      ),
      GoRoute(
        path: SonoRoutes.songs,
        builder: (_, _) => SongsPage(db: ref.read(databaseProvider)),
      ),
      GoRoute(
        path: SonoRoutes.recentlyAdded,
        builder: (_, _) => SongsPage(
          db: ref.read(databaseProvider),
          source: SongListSource.recentlyAdded,
        ),
      ),
      GoRoute(
        path: SonoRoutes.likedSongs,
        builder: (_, _) => LikedSongsPage(db: ref.read(databaseProvider)),
      ),
      GoRoute(
        path: SonoRoutes.albums,
        builder: (_, _) => AlbumsPage(db: ref.read(databaseProvider)),
      ),
      GoRoute(
        path: SonoRoutes.favoriteAlbums,
        builder: (_, _) => FavoriteAlbumsPage(db: ref.read(databaseProvider)),
      ),
      GoRoute(
        path: SonoRoutes.artists,
        builder: (_, _) => ArtistsPage(db: ref.read(databaseProvider)),
      ),
      GoRoute(
        path: SonoRoutes.favoriteArtists,
        builder: (_, _) => FavoriteArtistsPage(db: ref.read(databaseProvider)),
      ),
      GoRoute(
        path: SonoRoutes.playlists,
        builder: (_, _) => PlaylistsPage(db: ref.read(databaseProvider)),
      ),
      GoRoute(
        path: SonoRoutes.genres,
        builder: (_, _) => GenresPage(db: ref.read(databaseProvider)),
      ),
      GoRoute(
        path: '/album/:id',
        builder: (_, state) => AlbumDetailPage(
          db: ref.read(databaseProvider),
          albumId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/artist/:id',
        builder: (_, state) => ArtistDetailPage(
          db: ref.read(databaseProvider),
          artistId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/artist/:id/discography',
        builder: (_, state) => ArtistDiscographyPage(
          db: ref.read(databaseProvider),
          artistId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/playlist/:id',
        builder: (_, state) => PlaylistDetailPage(
          db: ref.read(databaseProvider),
          playlistId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/genre/:name',
        builder: (_, state) => GenreDetailPage(
          db: ref.read(databaseProvider),
          genre: state.pathParameters['name']!,
        ),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
