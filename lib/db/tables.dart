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

import 'package:drift/drift.dart';

class Artists extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();
  DateTimeColumn get favoritedAt => dateTime().nullable()();
}

class Albums extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get displayTitle => text().nullable()();
  IntColumn get artistId => integer().references(Artists, #id)();
  BlobColumn get cover => blob().nullable()();
  DateTimeColumn get favoritedAt => dateTime().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {title, artistId},
  ];
}

class Songs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get path => text().unique()();
  TextColumn get title => text()();
  IntColumn get duration => integer().nullable()();
  IntColumn get trackNumber => integer().nullable()();
  IntColumn get discNumber => integer().nullable()();
  TextColumn get genre => text().nullable()();
  DateTimeColumn get releaseDate => dateTime().nullable()();
  IntColumn get albumId => integer().nullable().references(
    Albums,
    #id,
    onDelete: KeyAction.setNull,
  )();
  IntColumn get artistId => integer().nullable().references(
    Artists,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get displayArtist => text().nullable()();
  DateTimeColumn get likedAt => dateTime().nullable()();

  /// file mtime in ms, paired with fileSize as scan fingerprint
  /// null until song is touched by a (sono_query) v0.7.0+ scan
  IntColumn get mtimeMs => integer().nullable()();
  IntColumn get fileSize => integer().nullable()();
}

class LyricsCache extends Table {
  IntColumn get songId =>
      integer().references(Songs, #id, onDelete: KeyAction.cascade)();
  TextColumn get versionsJson => text()();
  IntColumn get selectedIndex => integer().withDefault(const Constant(0))();
  DateTimeColumn get fetchedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {songId};
}

/// Covers already handed to discords media proxy
/// > keyed by image content, same art is one upload across every song
class DiscordCovers extends Table {
  TextColumn get contentKey => text()();
  TextColumn get proxyUrl => text()();
  DateTimeColumn get storedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {contentKey};
}

/// Key-value store for app settings (EQ, playback state, prefernces, etc.)
class Settings extends Table {
  TextColumn get settingKey => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {settingKey};
}

abstract class SongWithArtistView extends View {
  Songs get songs;
  Artists get artists;

  Expression<String> get artistName => artists.name;

  @override
  Query as() =>
      select([
        songs.id,
        songs.path,
        songs.title,
        songs.duration,
        songs.genre,
        songs.releaseDate,
        songs.albumId,
        songs.artistId,
        songs.displayArtist,
        songs.likedAt,
        artistName,
      ]).from(songs).join([
        leftOuterJoin(artists, artists.id.equalsExp(songs.artistId)),
      ]);
}

abstract class AlbumWithArtistView extends View {
  Albums get albums;
  Artists get artists;

  Expression<String> get artistName => artists.name;

  @override
  Query as() =>
      select([
        albums.id,
        albums.title,
        albums.artistId,
        albums.favoritedAt,
        artistName,
      ]).from(albums).join([
        leftOuterJoin(artists, artists.id.equalsExp(albums.artistId)),
      ]);
}

/// Local accounts
class Profiles extends Table {
  //singleton: always 1, enforces column as primary key
  IntColumn get id => integer().withDefault(const Constant(1))();
  TextColumn get username => text()();
  BlobColumn get avatar => blob().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Playlists
class Playlists extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  TextColumn get coverPath => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

class PlaylistSongs extends Table {
  IntColumn get playlistId =>
      integer().references(Playlists, #id, onDelete: KeyAction.cascade)();
  IntColumn get songId =>
      integer().references(Songs, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  DateTimeColumn get addedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {playlistId, songId};
}

/// Artists credited on a song (parsed order)
///
/// [position] is 0 for primary artist
class SongArtists extends Table {
  IntColumn get songId =>
      integer().references(Songs, #id, onDelete: KeyAction.cascade)();
  IntColumn get artistId =>
      integer().references(Artists, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();

  @override
  Set<Column> get primaryKey => {songId, artistId};
}

/// Listening history
/// > metadata copied in so it doesn't get deleted
/// > songID is a soft link, null once song gone
@TableIndex(name: 'plays_started_at', columns: {#startedAt})
@TableIndex(name: 'plays_song_id', columns: {#songId})
class Plays extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get songId => integer().nullable().references(
    Songs,
    #id,
    onDelete: KeyAction.setNull,
  )();

  TextColumn get title => text()();
  TextColumn get artist => text().nullable()();
  TextColumn get album => text().nullable()();

  /// as tagged when it played
  IntColumn get durationMs => integer().nullable()();

  /// also scrobble timestamp
  DateTimeColumn get startedAt => dateTime()();

  /// excludes pauses and rewound stretches
  IntColumn get playedMs => integer()();

  /// restored from a backup, may already sit on a scrobble account
  BoolColumn get imported => boolean().withDefault(const Constant(false))();
}

/// Plays a scrobble account is done with, sent or permanently refused
/// > no row means still pending. freshly link starts empty
/// > provider is account key. so instances stay apart
class Scrobbles extends Table {
  IntColumn get playId =>
      integer().references(Plays, #id, onDelete: KeyAction.cascade)();
  TextColumn get provider => text()();
  DateTimeColumn get settledAt => dateTime()();

  @override
  Set<Column> get primaryKey => {playId, provider};
}

/// Legacy settings from old Sono app
///
/// Stored until their matching feature ships
class LegacySettings extends Table {
  TextColumn get category => text()();
  TextColumn get settingKey => text()();
  TextColumn get value => text()();
  DateTimeColumn get importedAt => dateTime()();

  /// kept for one release after migration as a record
  DateTimeColumn get consumedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {category, settingKey};
}
