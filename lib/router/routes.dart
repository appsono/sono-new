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

import 'package:sono/pages/settings/settings_search.dart';

abstract final class SonoRoutes {
  static const home = '/home';
  static const search = '/search';
  static const library = '/library';
  static const tabs = ['home', 'search', 'library'];

  static const settings = '/settings';
  static const settingsContributors = '/settings/contributors';
  static const settingsShots = '/settings/shots';

  static String settingsSection(SettingsDestination d) =>
      d == SettingsDestination.root ? settings : '$settings/${d.name}';

  static const songs = '/songs';
  static const recentlyAdded = '/songs/recent';
  static const likedSongs = '/songs/liked';
  static const albums = '/albums';
  static const favoriteAlbums = '/albums/favorites';
  static const artists = '/artists';
  static const favoriteArtists = '/artists/favorites';
  static const playlists = '/playlists';
  static const genres = '/genres';

  static String album(int id) => '/album/$id';
  static String artist(int id) => '/artist/$id';
  static String discography(int artistId) => '/artist/$artistId/discography';
  static String playlist(int id) => '/playlist/$id';
  static String genre(String name) => '/genre/${Uri.encodeComponent(name)}';
}
