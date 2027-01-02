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

import 'dart:convert';
import 'dart:io';

import 'package:package_info_plus/package_info_plus.dart';

import 'package:sono/db/database.dart';

/// Exports portable use state to a JSON backup
/// Everything resolves by path or name (no db id)
class BackupExportService {
  BackupExportService(this.db);
  final SonoDatabase db;

  static const formatVersion = 3;

  //fx.* is safe as effects, other prefixes mix settings with state
  static const exportableSettingPrefixes = ['fx.'];
  static const exportableSettingKeys = {
    'app.locale',
    'theme.mode',
    'appearance.homeTint',
    'appearance.colorFromArt',
    'appearance.sectionSeeAllStyle',
    'library.albumGrouping',
    'scan.excludedPaths',
    'scan.additionalPaths',
    'scan.minDurationMs',
    'scan.additionalDelimiters',
    'scan.excludedArtists',
    'scan.artistParserOn',
    'playback.gapless',
    'playback.pause_on_disconnect',
    'playback.fade_on_pause',
    'playback.volume',
    'playback.sleep_fade_seconds',
    'discord.show_art',
    'discord.show_elapsed',
    'discord.show_button',
    'discord.only_while_playing',
  };

  Future<String> exportToJson() async {
    final map = await exportToMap();
    return const JsonEncoder.withIndent('  ').convert(map);
  }

  Future<Map<String, dynamic>> exportToMap() async {
    final info = await PackageInfo.fromPlatform();

    return {
      'formatVersion': formatVersion,
      'app': 'wtf.sono',
      'appVersion': '${info.version}+${info.buildNumber}',
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'settings': await _exportSettings(),
      'profile': await _exportProfile(),
      'likedSongs': await _exportLikedSongs(),
      'favoriteAlbums': await _exportFavoriteAlbums(),
      'favoriteArtists': await _exportFavoriteArtists(),
      'playlists': await _exportPlaylists(),
      'legacySettings': await _exportLegacySettings(),
      'plays': await _exportPlays(),
    };
  }

  Future<Map<String, String>> _exportSettings() async {
    final all = await db.getAllSettings();
    return {
      for (final e in all.entries)
        if (_isExportableSetting(e.key)) e.key: e.value,
    };
  }

  //excludes queue, scan.lastCompletedAt, update.*, discord acccount,
  //and tokens
  bool _isExportableSetting(String key) {
    if (exportableSettingKeys.contains(key)) return true;
    return exportableSettingPrefixes.any(key.startsWith);
  }

  Future<Map<String, dynamic>?> _exportProfile() async {
    final p = await db.getProfile();
    if (p == null) return null;
    return {
      'username': p.username,
      'avatarB64': p.avatar != null ? base64Encode(p.avatar!) : null,
    };
  }

  Future<List<Map<String, dynamic>>> _exportLikedSongs() async {
    final songs = await db.getLikedSongs();
    return [
      for (final s in songs)
        {
          'path': s.path,
          'likedAt': s.likedAt?.toUtc().toIso8601String(),
          'mtimeMs': s.mtimeMs,
          'fileSize': s.fileSize,
          'duration': s.duration,
        },
    ];
  }

  Future<List<Map<String, dynamic>>> _exportFavoriteAlbums() async {
    final favs = await db.snapshotFavoritedAlbums();
    return [
      for (final f in favs)
        {
          'songPath': f.songPath,
          'favoritedAt': f.favoritedAt.toUtc().toIso8601String(),
        },
    ];
  }

  Future<List<Map<String, dynamic>>> _exportFavoriteArtists() async {
    final artists = await db.getFavoritedArtists();
    return [
      for (final a in artists)
        {
          'name': a.name,
          'favoritedAt': a.favoritedAt?.toUtc().toIso8601String(),
        },
    ];
  }

  Future<List<Map<String, dynamic>>> _exportPlaylists() async {
    final playlists = await db.getAllPlaylists();
    final out = <Map<String, dynamic>>[];
    for (final p in playlists) {
      final members = await db.getPlaylistSongDetails(p.id);
      out.add({
        'name': p.name,
        'description': p.description,
        'createdAt': p.createdAt.toUtc().toIso8601String(),
        'coverB64': await _readAsBase64(p.coverPath),
        'songs': [
          for (final m in members)
            {
              'path': m.path,
              'position': m.position,
              'addedAt': m.addedAt.toUtc().toIso8601String(),
            },
        ],
      });
    }
    return out;
  }

  /// Legacy settings not yet migrated
  ///
  /// Consumed rows are excluded
  Future<List<Map<String, dynamic>>> _exportLegacySettings() async {
    final rows = await db.getUnconsumedLegacySettings();
    return [
      for (final r in rows)
        {'category': r.category, 'key': r.settingKey, 'value': r.value},
    ];
  }

  /// Listening history, path lets an import relink to local songs
  Future<List<Map<String, dynamic>>> _exportPlays() async {
    final rows = await db.getPlaysForBackup();
    return [
      for (final r in rows)
        {
          'path': r.path,
          'title': r.title,
          'artist': r.artist,
          'album': r.album,
          'durationMs': r.durationMs,
          'startedAt': r.startedAt.toUtc().toIso8601String(),
          'playedMs': r.playedMs,
        },
    ];
  }

  /// File as base64, or null if missing
  /// Never fail export because of a cover
  Future<String?> _readAsBase64(String? path) async {
    if (path == null || path.isEmpty) return null;
    try {
      final file = File(path);
      if (!await file.exists()) return null;
      return base64Encode(await file.readAsBytes());
    } catch (_) {
      return null;
    }
  }
}
