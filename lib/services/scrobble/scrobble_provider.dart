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

import 'package:sono/services/scrobble/models.dart';

/// What sweep needs from a linked account
///
/// Linking stays on the concrete provider: last.fm needs a browser round
/// trip, listenbrainz takes a pssted token. no shared shape
abstract class ScrobbleProvider {
  String get key;
  int get maxBatchSize;
  Future<void> updateNowPlaying(ScrobbleTrack track);
  Future<ScrobbleBatchResult> scrobble(List<ScrobbleTrack> tracks);
  void dispose();
}
