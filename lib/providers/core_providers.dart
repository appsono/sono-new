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

import 'package:sono/db/database.dart';
import 'package:sono/services/audio/audio_service.dart';
import 'package:sono/services/scanner/library_scanner.dart';

final databaseProvider = Provider<SonoDatabase>(
  (ref) => throw UnimplementedError('databaseProvider must be overridden'),
);

final audioServiceProvider = Provider<AudioService>(
  (ref) => AudioService.instance,
);

final libraryScannerProvider = Provider<LibraryScanner>((ref) {
  final scanner = LibraryScanner(ref.watch(databaseProvider));
  ref.onDispose(scanner.dispose);
  return scanner;
});
