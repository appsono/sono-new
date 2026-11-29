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

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sono/l10n/localizations.dart';
import 'package:sono/main.dart';
import 'package:sono/providers/core_providers.dart';

import 'package:sono/widgets/legacy_migration_sheet.dart';

import 'package:sono/db/database.dart';

import 'package:sono/pages/home/home_page.dart';
import 'package:sono/pages/search/search_page.dart';
import 'package:sono/pages/library/library_page.dart';
import 'package:sono/pages/settings/settings_page.dart';

import 'package:sono/services/audio/audio_service.dart';
import 'package:sono/services/migration/legacy_migration_service.dart';
import 'package:sono/services/scanner/library_scanner.dart';
import 'package:sono/services/update_service.dart';

import 'package:sono/widgets/mini_player.dart';
import 'package:sono/widgets/bottom_nav.dart';
import 'package:sono/widgets/scan_pill.dart';

import 'package:sono/utils/toast.dart';

class AppShell extends ConsumerStatefulWidget {
  final SonoDatabase db;
  const AppShell({required this.db, super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell>
    with WidgetsBindingObserver {
  int _tab = 0;

  LibraryScanner get _scanner => ref.read(libraryScannerProvider);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    AudioService.instance.attachDb(widget.db);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AudioService.instance.loadState();
    });
    _deleteBrokenGenre();
    _scanAndOfferMigration();
    _checkForUpdates();
    if (Platform.isAndroid && !kShots) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _maybeHideAndroidNavBar(),
      );
    }
  }

  //hide androids three-button nav bar to keep it from covering ui
  void _maybeHideAndroidNavBar() {
    final view = WidgetsBinding.instance.platformDispatcher.views.first;
    final bottomDp = view.viewPadding.bottom / view.devicePixelRatio;
    if (bottomDp <= 40) return; //gesture nav: nothing to do

    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: [SystemUiOverlay.top], //keep status bar, hide nav bar
    );
    SystemChrome.setSystemUIChangeCallback((visible) async {
      if (!visible || !mounted) return;
      await Future.delayed(const Duration(seconds: 3));
      if (mounted) {
        SystemChrome.setEnabledSystemUIMode(
          SystemUiMode.manual,
          overlays: [SystemUiOverlay.top],
        );
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    SystemChrome.setSystemUIChangeCallback(null);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      AudioService.instance.flushState();
      return;
    }
    //activity available, permission dialog can show
    if (state == AppLifecycleState.resumed && _scanner.takePendingScan()) {
      _scanAndOfferMigration();
    }
  }

  Future<void> _deleteBrokenGenre() async {
    await (widget.db.update(widget.db.songs)..where((s) => s.genre.equals('')))
        .write(const SongsCompanion(genre: Value(null)));
  }

  Future<void> _checkForUpdates() async {
    await UpdateService.instance.checkForUpdates();
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SettingsPage(
          db: widget.db,
          onRescan: () => _scanAndOfferMigration(force: true),
          scanProgress: _scanner.progress,
        ),
      ),
    );
  }

  Future<void> _scanAndOfferMigration({bool force = false}) async {
    if (!await _scanner.scanIfPermitted(force: force)) return;
    await _offerLegacyMigration();
  }

  //runs after scan, album fallback needs populated library
  Future<void> _offerLegacyMigration() async {
    final service = LegacyMigrationService(db: widget.db);
    final dump = await service.discover();
    if (dump == null || !mounted) return;

    final choice = await LegacyMigrationSheet.show(context, dump);
    if (choice == LegacyMigrationChoice.later) return;
    if (choice == LegacyMigrationChoice.never) {
      await service.dismiss();
      return;
    }

    if (!mounted) return;
    final l = AppLocalizations.of(context);
    try {
      final result = await service.migrate(dump);
      if (!mounted) return;

      _scanner.markLibraryChanged();
      context.toast(
        result.likedSongs == 0 &&
                result.favoriteAlbums == 0 &&
                result.favoriteArtists == 0 &&
                result.playlists == 0
            ? l.migrationDoneNothing
            : l.migrationDone(
                result.likedSongs,
                result.favoriteAlbums,
                result.favoriteArtists,
                result.playlists,
              ),
        seconds: 5,
      );

      if (result.unresolvedSongs > 0) {
        await Future.delayed(const Duration(seconds: 5));
        if (!mounted) return;
        context.toast(
          l.migrationUnresolved(result.unresolvedSongs),
          seconds: 4,
        );
      }
    } catch (e) {
      if (!mounted) return;
      context.toast('${l.migrationFailed}: $e', seconds: 4);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          IndexedStack(
            index: _tab,
            children: [
              HomePage(
                db: widget.db,
                scanVersion: _scanner.version,
                onOpenSettings: _openSettings,
              ),
              SearchPage(
                db: widget.db,
                scanVersion: _scanner.version,
                onOpenSettings: _openSettings,
              ),
              LibraryPage(db: widget.db, onOpenSettings: _openSettings),
            ],
          ),
          Positioned(
            top: MediaQuery.paddingOf(context).top + 8,
            left: 0,
            right: 0,
            child: Center(child: SonoScanPill(progress: _scanner.progress)),
          ),
          Positioned(
            left: 12,
            right: 12,
            bottom: 22,
            child: StreamBuilder<Song?>(
              stream: AudioService.instance.currentSongStream,
              builder: (context, snap) {
                final hasSong =
                    snap.data != null ||
                    AudioService.instance.currentSong != null;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SonoMiniPlayer(db: widget.db, navBarVisible: true),
                    const SizedBox(height: 6),
                    SonoNavBar(
                      selectedIndex: _tab,
                      onDestinationSelected: (i) {
                        FocusManager.instance.primaryFocus?.unfocus();
                        setState(() => _tab = i);
                      },
                      miniPlayerVisible: hasSong,
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
