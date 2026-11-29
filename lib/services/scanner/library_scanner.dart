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

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sono_query/sono_query.dart' show ScanProgress;

import 'package:sono/db/database.dart';
import 'package:sono/services/scanner/scan_service.dart';
import 'package:sono/services/scanner/scan_settings.dart';

class LibraryScanner {
  LibraryScanner(this._db);

  final SonoDatabase _db;

  final progress = ValueNotifier<ScanProgress?>(null);
  final version = ValueNotifier<int>(0);

  final _completed = StreamController<void>.broadcast();
  Stream<void> get completed => _completed.stream;

  DateTime _lastProgressPush = DateTime.fromMillisecondsSinceEpoch(0);
  bool _permissionPending = false;

  void markLibraryChanged() => version.value++;

  bool takePendingScan() {
    final pending = _permissionPending;
    _permissionPending = false;
    return pending;
  }

  Future<void> scan({bool force = false}) async {
    if (Platform.isAndroid && !await _ensureMediaPermission()) return;
    final forced = force || await _db.takeForceRescan();
    final settings = ScanSettings(_db);
    final config = await settings.load();
    final grouping = await settings.loadAlbumGrouping();
    try {
      await ScanService(_db).scan(
        config: config,
        grouping: grouping,
        force: forced,
        onProgress: (p) {
          final now = DateTime.now();
          if (now.difference(_lastProgressPush).inMilliseconds < 120) return;
          _lastProgressPush = now;
          progress.value = p;
        },
      );
    } catch (e, st) {
      debugPrint('library scan failed: $e\n$st');
    } finally {
      progress.value = null;
    }
    markLibraryChanged();
    _completed.add(null);
  }

  //permission requests wait until an activity exists
  Future<bool> _ensureMediaPermission() async {
    try {
      if (await Permission.audio.isGranted ||
          await Permission.storage.isGranted) {
        return true;
      }
      final audio = await Permission.audio.request();
      final storage = await Permission.storage.request();
      return audio.isGranted || storage.isGranted;
    } on PlatformException catch (e) {
      debugPrint('permission request deferred, no activity yet: $e');
      _permissionPending = true;
      return false;
    }
  }

  void dispose() {
    _completed.close();
    progress.dispose();
    version.dispose();
  }
}
