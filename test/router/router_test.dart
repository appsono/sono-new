import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:sono/pages/settings/settings_search.dart';
import 'package:sono/router/router.dart';
import 'package:sono/router/routes.dart';

void main() {
  late ProviderContainer container;
  late GoRouter router;

  setUp(() {
    container = ProviderContainer();
    router = container.read(routerProvider);
  });
  tearDown(() => container.dispose());

  RouteBase? matched(String location) {
    final matches = router.configuration.findMatch(Uri.parse(location));
    return matches.isEmpty ? null : matches.last.route;
  }

  final tabRoutes = [
    SonoRoutes.songs,
    SonoRoutes.recentlyAdded,
    SonoRoutes.likedSongs,
    SonoRoutes.albums,
    SonoRoutes.favoriteAlbums,
    SonoRoutes.artists,
    SonoRoutes.favoriteArtists,
    SonoRoutes.playlists,
    SonoRoutes.genres,
    SonoRoutes.album(1),
    SonoRoutes.artist(1),
    SonoRoutes.discography(1),
    SonoRoutes.playlist(1),
    SonoRoutes.genre('Hip-Hop/Rap'),
  ];

  for (final tab in SonoRoutes.tabs) {
    test('tab $tab resolves', () => expect(matched('/$tab'), isNotNull));

    for (final route in tabRoutes) {
      test('$route resolves in $tab', () {
        final page = matched('/$tab$route');
        expect(page, isNotNull);
        expect(page, isNot(matched('/$tab')));
      });
    }
  }

  test('distinct pages for list and detail paths', () {
    final pages = {for (final r in tabRoutes) matched('${SonoRoutes.home}$r')};
    expect(pages.length, tabRoutes.length);
  });

  for (final d in SettingsDestination.values) {
    test('${d.name} settings resolves outside the tabs', () {
      expect(matched(SonoRoutes.settingsSection(d)), isNotNull);
    });
  }
}
