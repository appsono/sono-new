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

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:sono/pages/app_shell.dart';
//root pages
import 'package:sono/pages/home/home_page.dart';
import 'package:sono/pages/library/library_page.dart';
import 'package:sono/pages/search/search_page.dart';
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
import 'package:sono/pages/settings/settings_search.dart';
import 'package:sono/pages/settings/subpages/settings_about_page.dart';
import 'package:sono/pages/settings/subpages/settings_appearance_page.dart';
import 'package:sono/pages/settings/subpages/settings_backup_page.dart';
import 'package:sono/pages/settings/subpages/settings_contributors_page.dart';
import 'package:sono/pages/settings/subpages/settings_discord_page.dart';
import 'package:sono/pages/settings/subpages/settings_equalizer_page.dart';
import 'package:sono/pages/settings/subpages/settings_language_page.dart';
import 'package:sono/pages/settings/subpages/settings_library_page.dart';
import 'package:sono/pages/settings/subpages/settings_normalisation_page.dart';
import 'package:sono/pages/settings/subpages/settings_playback_page.dart';
import 'package:sono/pages/settings/subpages/settings_profile_page.dart';
import 'package:sono/pages/settings/subpages/settings_scrobbling_page.dart';
import 'package:sono/pages/settings/subpages/settings_shots_page.dart';
//other stuff
import 'package:sono/providers/core_providers.dart';
import 'package:sono/router/routes.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: SonoRoutes.home,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) =>
            AppShell(db: ref.read(databaseProvider), shell: shell),
        branches: [
          _tab(
            ref,
            SonoRoutes.home,
            (context) => HomePage(
              db: ref.read(databaseProvider),
              scanVersion: ref.read(libraryScannerProvider).version,
              onOpenSettings: () => context.push(SonoRoutes.settings),
            ),
          ),
          _tab(
            ref,
            SonoRoutes.search,
            (context) => SearchPage(
              db: ref.read(databaseProvider),
              scanVersion: ref.read(libraryScannerProvider).version,
              onOpenSettings: () => context.push(SonoRoutes.settings),
            ),
          ),
          _tab(
            ref,
            SonoRoutes.library,
            (context) => LibraryPage(
              db: ref.read(databaseProvider),
              onOpenSettings: () => context.push(SonoRoutes.settings),
            ),
          ),
        ],
      ),
      for (final d in SettingsDestination.values)
        GoRoute(
          path: SonoRoutes.settingsSection(d),
          builder: (_, _) => _settingsPage(ref, d),
        ),
      GoRoute(
        path: SonoRoutes.settingsContributors,
        builder: (_, _) =>
            SettingsContributorsPage(db: ref.read(databaseProvider)),
      ),
      GoRoute(
        path: SonoRoutes.settingsShots,
        builder: (_, _) => SettingsShotsPage(db: ref.read(databaseProvider)),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

Widget _settingsPage(Ref ref, SettingsDestination d) {
  final db = ref.read(databaseProvider);
  final scanner = ref.read(libraryScannerProvider);
  Future<void> rescan() => scanner.scan(force: true);

  return switch (d) {
    SettingsDestination.root => SettingsPage(db: db),
    SettingsDestination.profile => SettingsProfilePage(db: db),
    SettingsDestination.appearance => SettingsAppearancePage(db: db),
    SettingsDestination.language => SettingsLanguagePage(db: db),
    SettingsDestination.playback => SettingsPlaybackPage(db: db),
    SettingsDestination.normalisation => SettingsNormalisationPage(db: db),
    SettingsDestination.equalizer => SettingsEqualizerPage(db: db),
    SettingsDestination.library => SettingsLibraryPage(
      db: db,
      onRescan: rescan,
      scanProgress: scanner.progress,
    ),
    SettingsDestination.discord => SettingsDiscordPage(db: db),
    SettingsDestination.scrobbling => SettingsScrobblingPage(db: db),
    SettingsDestination.backup => SettingsBackupPage(db: db, onRescan: rescan),
    SettingsDestination.about => SettingsAboutPage(db: db),
  };
}

StatefulShellBranch _tab(
  Ref ref,
  String path,
  Widget Function(BuildContext context) root,
) {
  return StatefulShellBranch(
    routes: [
      GoRoute(
        path: path,
        builder: (context, _) => root(context),
        routes: _tabRoutes(ref),
      ),
    ],
  );
}

//one copy per tab, pages stay in their tab
List<RouteBase> _tabRoutes(Ref ref) => [
  GoRoute(
    path: 'songs',
    builder: (_, _) => SongsPage(db: ref.read(databaseProvider)),
  ),
  GoRoute(
    path: 'songs/recent',
    builder: (_, _) => SongsPage(
      db: ref.read(databaseProvider),
      source: SongListSource.recentlyAdded,
    ),
  ),
  GoRoute(
    path: 'songs/liked',
    builder: (_, _) => LikedSongsPage(db: ref.read(databaseProvider)),
  ),
  GoRoute(
    path: 'albums',
    builder: (_, _) => AlbumsPage(db: ref.read(databaseProvider)),
  ),
  GoRoute(
    path: 'albums/favorites',
    builder: (_, _) => FavoriteAlbumsPage(db: ref.read(databaseProvider)),
  ),
  GoRoute(
    path: 'artists',
    builder: (_, _) => ArtistsPage(db: ref.read(databaseProvider)),
  ),
  GoRoute(
    path: 'artists/favorites',
    builder: (_, _) => FavoriteArtistsPage(db: ref.read(databaseProvider)),
  ),
  GoRoute(
    path: 'playlists',
    builder: (_, _) => PlaylistsPage(db: ref.read(databaseProvider)),
  ),
  GoRoute(
    path: 'genres',
    builder: (_, _) => GenresPage(db: ref.read(databaseProvider)),
  ),
  GoRoute(
    path: 'album/:id',
    builder: (_, state) => AlbumDetailPage(
      db: ref.read(databaseProvider),
      albumId: int.parse(state.pathParameters['id']!),
    ),
  ),
  GoRoute(
    path: 'artist/:id',
    builder: (_, state) => ArtistDetailPage(
      db: ref.read(databaseProvider),
      artistId: int.parse(state.pathParameters['id']!),
    ),
  ),
  GoRoute(
    path: 'artist/:id/discography',
    builder: (_, state) => ArtistDiscographyPage(
      db: ref.read(databaseProvider),
      artistId: int.parse(state.pathParameters['id']!),
    ),
  ),
  GoRoute(
    path: 'playlist/:id',
    builder: (_, state) => PlaylistDetailPage(
      db: ref.read(databaseProvider),
      playlistId: int.parse(state.pathParameters['id']!),
    ),
  ),
  GoRoute(
    path: 'genre/:name',
    builder: (_, state) => GenreDetailPage(
      db: ref.read(databaseProvider),
      genre: state.pathParameters['name']!,
    ),
  ),
];
