# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- Added a switch to turn off the cover colours in the fullscreen player

### Changed

- Removed the subtitles under the equalizer toggle, the help translate row,
  the support row and the note on the Discord presence page

### Fixed

- Fixed the buttons in the fullscreen player blending into the background in
  light mode

## [0.13.3+19] - 2026-12-19

### Fixed

- Fixed the blurred cover behind the mini player leaving empty edges on wide
  screens
- Fixed the fullscreen player getting cramped or cut off on short screens
- Fixed taps getting lost and the navigation bar flickering on phones with
  three-button navigation

## [0.13.2+18] - 2026-12-07

### Changed

- Updated the privacy policy for scrobbling, play history, the contributors
  page and how Discord presence handles album art and sign-in

### Fixed

- Fixed artist names being split inside words, e.g. "Brandy" into "Br" and "y"
- Fixed the privacy policy claiming the Discord token never leaves the device,
  when it is sent to Discord to set the presence

### Internal

- Merged duplicate translation strings and removed unused ones, existing
  translations were kept
- Switched audio_metadata_reader from a fork back to upstream 1.8.1

## [0.13.1+17] - 2026-10-02

### Added

- If Sono fails to start, it now shows what went wrong instead of a black
  screen, so the error can be copied into an issue

### Fixed

- Updating from 0.12.x no longer leaves Sono stuck on a black screen. Installs
  that already ran into this start normally again after updating
- Fixed an error in the french translation
  ([#63](https://github.com/appsono/sono-new/pull/63))

### Internal

- Test for upgrading the database from 0.12.x

## [0.13.0+16] - 2026-10-01

### Added

- Sleep timer, reachable from playback settings. Fades out and pauses after a
  set time, at the end of current song, or at the end of the queue, with
  presets, a custom length and an adjustable fade
- Fade on pause, off by default. Eases the volume out when pausing and back in
  when resuming, instead of cutting
- Volume normalisation using ReplayGain tags, with per song and per album
  modes, a preamp and a clipping guard
- Listening stats on the profile page, showing this week's listening time,
  plays, top song and artist, and a time bar per day
- Recently Played on the home page
- Artist pages now show your top songs, how long you have listened, releases
  they appear on, artists they often record with, and playlists holding them
- Full discography page behind the artist album row, split into albums,
  singles and EPs, and features, with filter chips
- Add an `Add to Playlist` action for albums, allowing full albums to be
  added directly to playlists
- Added Scrobbling support for Last.fm, Libre.fm and self-hosted AudioScrobbler
  instances. Multi-account support, own API Key option, and offline queue
  until the service is reachable again
  ([#43](https://github.com/appsono/sono-new/issues/43))

### Changed

- Library scans now show a compact progress pill below the status bar instead of
  a full width bar behind it
- Available updates are now indicated by a dot on the news and updates bell,
  replacing the banner that covered the home header
- Album art is now downscaled before the media notification decodes it,
  which lowers memory use during playback
- Volume slider now uses a squared scale instead of mpv's cubic one, so the
  lower half of the range is actually usable
- Discord presence no longer re-uploads album art for every songs and uploads
  nothing at all when cover art is off
  ([#59](https://github.com/appsono/sono-new/issues/59))

### Fixed

- Fixed a media button receiver pointing at a library that is not bundled
  with the app, which could fail when headset buttons were pressed
- Discord presence sent album art as a raw uploader link, so covers stopped
  showing once the upload expired
  ([#59](https://github.com/appsono/sono-new/issues/59))
- Artists who only ever appear as a feature are no longer removed at the end
  of a scan
- Album sheets now list every artist on the record instead of only the one it
  is filed under
- Albums like "Watch The Throne" are now recognised as collaborations
- Fixed the media controls occasionally showing the previous song's title,
  artist and cover while the duration was already correct
- Closing Sono from the recent apps list and reopening it no longer crashes on
  the first launch (only happened on some devices)
- Swiping the media no longer clears the queue on OneUI
  ([#55](https://github.com/appsono/sono-new/issues/55))
- A failed check for and old Sono install no longer breaks the Play build's
  migration prompt

### Removed

- Update banner

### Internal

- Update state moved from `AppShell` to notifiers on `UpdateService`, so any
  header can watch it without plumbing
- Enabled `android:enableOnBackInvokedCallback`
- Bumped file_picker to 11.0.3, which drops its Apache Tika dependency and
  makes Android build noticeably smaller
- Bumped Android Gradle Plugin to 8.13.2 and enabled optimised resource
  shrinking
- Removed Jetifier flag and proguard keeps for ExoPlayer and
  Media3, none of which the app uses
- Added `VolumeRamp`, a standalone gain ramp that fades can drive. Ramps
  linearly because mpv already applies a cubic curve. Instantiable so
  crossfade can later run two at once
- `AudioService` now splits the volume the user picked from a transient fade
  gain and multiplies them before touching the backend, so a fade cannot drag
  the slider down or get persisted as the restored volume
- Added `SleepTimerService`, which fades out and pauses after a set time,
  at the end of the current song, or at the end of the queue
- Pinned media_kit to an upstream commit through `dependency_overrides` while
  waiting for the fix to land in a published release
- Added a `plays` table and `PlayTracker`. Audible time comes from position
  deltas, and rows are written as the play runs rather than when it ends
- Play rows copy title, artist and album in, so history survives a rescan
- `PlayRules` decides whether a play counts at query time, mirroring last.fm
- Backup format version is now 3
- Added a `song_artists` table linking every credited artist, so top artist
  counts features. Migration flags a rescan to fill it
- Added an addAlbumToPlaylist() db query
- `onTaskRemoved`, `onNotificationDeleted` and `stop` share one release path
- Flutter is now pinned in `pubspec.yaml`, workflows read it
- Added `scrobbles` table keyed by play and account, so the play table
  doubles as the offline queue
- Plays restored from a backup are flagged `imported` and never sent
- `AudioScrobblerClient` covers last.fm, libre.fm and gnu fm instances, with
  endpoints injected per account
- `ScrobbleSweeper` settles nothing on a transient failure, `ScrobblerRunner`
  backs off per account and clears a rejected session
- Session keys live in `FlutterSecureStorage`, scrobble settings stay out of
  backups
- Added a `discord_covers` table replacing an in memory cache, verified
  against the media proxy once per launch

### Translation

- [Sasha Glazko](https://hosted.weblate.org/user/lenify/) translated Sono into
  Belarusian (100%) and Belarusian (be_TARASK) (100%)
- [Priit Jõerüüt](https://hosted.weblate.org/user/jrthwlate/) translated Sono
  into Estonian (100%)
- [mathis](https://hosted.weblate.org/user/mathiiiiiis/) translated Sono into
  German (100%)
- [JVVAV](https://hosted.weblate.org/user/JVVAV/) started translating Sono into
  Portuguese (93%)
- [Dan](https://hosted.weblate.org/user/kefir2105/) translated Sono into
  Ukrainian (100%)

## [0.12.1+15] - 2026-09-30

### Fixed

- Fixed songs not playing on Android 10

## [0.12.0+14] - 2026-08-09

### Added

- Redesigned home page: gradient behind header taken from playing
  song, Recently Added rail that badges songs added since page was
  last opened, four-album bento grid randomised on each launch, and artists rail
  carried over from the old page
- Added long press sheets to home page using LibrarySheets, for songs, albums,
  and artists
- Added home tint toggle to appearance settings
- Added see all button style picker to appearance settings, offering
  filled button, plain text, or text with an arrow

### Changed

- Changed status bar icons to follow colour behind them instead
  of app theme

### Fixed

- Fixed songs excluded in settings staying in library until app restart,
  because forced rescans skipped a step that removed "deleted" songs
- Fixed search page keeping stale genres after rescan
- Fixed an error on startup when playback was started from media
  notification with app closed, which also caused the library scan to be skipped
- Fixed mini player and nav bar sometimes sitting mid screen after opening the
  app or returning from background
- Fixed the queue view briefly flashing into view when returning to the app
- Fixed long translations of the create playlist label overflowing its button,
  shuffle now drops to its icon when both labels no longer fit
- Fixed the licences page and other built in Material screens showing on a
  grey wash in light mode
- Fixed player and home tint colours pulled from album art being inaccurate
- Fixed the player falling back to dark colours in light theme when a cover
  has no usable colour to extract
- Fixed a flash of fallback colours when opening the fullscreen player
- Fixed Belarusian (Taraškievica) showing standard Belarusian text and
  reverting to the system language after a restart
- Fixed the tag editor corrupting FLAC files, which then failed to open in
  other apps
- Fixed the song length in the lyrics view sometimes showing the previous
  song's value until the app was restarted
- Fixed the lyrics view progress bar freezing after dragging the slider
- Fixed a thin line at the fade edge of scrolling song titles
- Fixed the tag editor resetting release dates to January 1st when saving
- Fixed the release year missing on FLAC, OGG, Opus and APE files
- Fixed the library scan failing when it overlapped with a tag edit

### Internal

- Added a getRandomAlbumsWithArtists() db query with limit
- Added a getRecentlyAddedSongs() db query with limit
- Added SonoStatusBarStyle, which resolves system overlay style from a
  backdrop colour, applied per page and app wide as a fallback
- Added an AppearanceService owning appearance settings that are not part of
  theme palette, mirroring ThemeService
- Added appearance.homeTint and appearance.sectionSeeAllStyle to backup
  allowlist
- Split SonoSectionHeader and SonoSeeAll out of SonoSection
- Moved PlayerColorsTween out of player_page into player_colors, shared by
  fullscreen player and home tint
- Added onLongPress callback to SonoMediaCard and foregroundOverride to
  SonoHeader
- Mapped colorScheme surface, canvasColor and cardColor to opaque background
  tokens, bgSurface is now only an overlay fill again
- Rewrote PlayerColors extraction: filters near black, near white, and the
  red I line before scoring, snaps neutral art to true grey instead of the
  achromatic hue, and biases base tones toward the artworks own lightness
- Moved cover decoding to ui.Codec with a target size instead of the image
  package, and quantization to one reusable isolate instead of a fresh
  compute isolate per songs
- Added PlayerColors.clearCache(), called from CoverMemoryPressure
- PlayerColors.fallback now resolves from ThemeService instead of a fixed
  dark palette, with PlayerColors.fromTheme(SonoColors) doing the mapping
- Added CoverThumbs.peek() and PlayerColors.peek() for synchronous cache
  reads before first build
- Replaced the language tag parser in LocaleService with a case insensitive
  whole tag match against supportedLocales
- Added locale_service_test pinning that every supported locale resolves to its
  own AppLocalizations class and survives a save and restore round trip
- Added a manual APK workflow with flavor, build mode and signing inputs
- Added a PlayerBackend abstraction between AudioService and media_kit, with
  MediaKitPlayerBackend holding the mpv setup
- Added an audio state test harness with a fake backend, covering queue edits,
  shuffle, gapless advance and restore
- AudioService.init() now holds its stream subscriptions and cancels them in
  dispose(), and the unused player getter is gone
- Scans and rescans no longer run concurrently
- Song updates write mtime and size, fixing the fingerprint skip
- Force rescans reuse stored release dates instead of re-reading tags

### Translation

- [mathis](https://hosted.weblate.org/user/mathiiiiiis/) translated Sono into
  German (100%)
- [Sasha Glazko](https://hosted.weblate.org/user/lenify/) translated Sono into
  Belarusian (100%) and Belarusian (be_TARASK) (100%)
- [Zartiny](https://hosted.weblate.org/user/Zartiny/) translated Sono into
  French (100%)
- [Dan](https://hosted.weblate.org/user/kefir2105/) translated Sono into
  Ukrainian (100%)

## [0.11.1+13] - 2026-08-06

### Fixed

- Fixed the song length in the lyrics view sometimes showing the previous
  song's value until the app was restarted
- Fixed the lyrics view progress bar freezing after dragging the slider
- Fixed a thin line at the fade edge of scrolling song titles

### Translation

- [Sasha Glazko](https://hosted.weblate.org/user/lenify/) translated Sono into
  Belarusian (100%) and Belarusian (be_TARASK) (100%)

## [0.11.0+12] - 2026-08-04

### Added

- Added a new system theme mode that follows the device brightness, allowing
  system light/dark schedules to apply to Sono. Fresh installs default to it,
  existing installs keep their saved light or dark choice
- Added EQ presets and configurable playback behaviour (gapless-playback, stop
  on disconnected, in-app volume)
- Added configurable Discord presence settings for album art, elapsed time, link
  button, and clearing presence on pause (all enabled by default)
- Added Discord username and avatar persistence during login instead of the
  settings page
- Added a redesigned settings page, splitting one long scroll into a root index
  with nine subpages: profile, appearance, language, playback, equalizer,
  library, Discord, backup and about. Settings that are on the roadmap but not
  built yet carry a "Planned" badge with a sheet explaining where to follow
  development
- Added a manual update check in settings, showing the result and release notes
  in a sheet, with an option to skip a release
- Added a contributors page with an avatar grid, replacing the old bottom sheet
- Added a licence list covering every dependency, not just Sono's own licence
- Added tracking for when the last library scan finished and when a backup was
  last exported
- Added migration from the previous Sono, offered once after the first scan,
  covering import of its backups and a legacy settings table that holds old
  settings until their features ship
- Added a switch theme to the app theme and changed sliderTheme to use M3
  Expressive, replacing Material defaults

### Changed

- Updated the privacy policy with contact details, retention periods, data
  protection rights, and clearer notes on what the Discord and lyrics features
  send
- Improved backup safety by excluding settings that mix preferences with machine
  state or account identity, dropping scan.lastCompletedAt so scan state can no
  longer be restored from another device
- Changed UpdateService to report why a check found nothing, distinguishing up
  to date, available, dismissed, cooling down and failed, and to persist that
  state between launches, so the settings row shows whether Sono is up to date
  instead of the installed version
- Changed avatar picking to use image_picker, so Android 13 and above opens the
  system photo picker instead of the file browser, and capped picked avatars at
  512px instead of storing them at full resolution

### Fixed

- Fixed backup settings export by replacing the prefix allowlist with an
  explicit list of exportable keys, now shared by import, so album grouping,
  theme mode, playback settings (gapless playback, pause on disconnect, in-app
  volume) and Discord display settings are no longer dropped
- Fixed a black flash when opening subpages in light mode, caused by the page
  transition scrim using a translucent overlay colour
- Restored playlist covers are written to a usable path again
- Fixed the privacy policy claiming that Play Store builds check GitHub for
  updates, which they do not
- Fixed multi-line changelog entries being cut off in the changelog sheet,
  where wrapped lines were dropped instead of joined to the entry above
- Fixed the queue coming back in a different order after a restart when
  shuffle was on, including the song that was playing
- Fixed playback not being restored after closing the app from recents

### Removed

- Removed the contributors bottom sheet, replaced by the contributors page
- Removed the standalone Ko-fi button, replaced by a row on the about page

### Internal

- Added new appearance, backup, folder, globus, info, moon, open link, update,
  and storage icons
- Added a new SonoBrands class with Discord and Ko-fi brand icons
- Added new countSongs(), countAlbums(), countArtists() db queries
- Added a `SonoSizes.borderWidth` token for the 1.5px border used across cards
  and chips
- Added `github` and `codeContributor` fields to translators.json and the
  Weblate account to the contributor filter, so translators whose Weblate
  account is linked to GitHub are no longer listed as code contributors
- Promoted ProfileCircle, SearchField and \_FilterChip to global widgets:
  SonoProfileCircle, SonoSearchField with an optional custom hint text, and
  SonoChip with an optional height attribute
- Moved theme state management from SonoApp into ThemeService, mirroring
  LocaleService
- Changed Discord avatar storage to save usernames without the leading `@`
- Added changelog parser tests covering wrapped entries, release selection,
  and the shipped CHANGELOG.md
- Added backup tests covering the settings allowlist, import guards, and
  restore of liked songs, playlists, and favorite artists
- Added update service tests covering the check status machine, cooldown,
  dismissal, and version comparison
- Added filter chain tests covering eq and bass boost surviving speed and
  pitch changes, and the mpv sample format used for eq
- Added playback.shuffle_order and playback.current_id, both excluded from
  backups

### Translation

- [Sasha Glazko](https://hosted.weblate.org/user/lenify/) translated Sono into
  Belarusian (88%)
- [Zartiny](https://hosted.weblate.org/user/Zartiny/) and
  [Novex](https://hosted.weblate.org/user/novex_/) translated Sono into French (100%)
- [mathis](https://hosted.weblate.org/user/mathiiiiiis/) translated Sono into
  German (100%)
- [Dan](https://hosted.weblate.org/user/kefir2105/) translated Sono into
  Ukrainian (100%)

## [0.10.1+11] - 2026-07-20

### Fixed

- Fixed EQ and bass boost having no effect on some songs, and being dropped when
  speed or pitch changed

## [0.10.0+10] - 2026-07-19

- Added backup export, saving liked, favorites, playlists, profile, and settings
  in one json file
- Added backup import, merging a backup file into the library after a rescan.
  Entries whose files are missing are skipped

## [0.9.1+9] - 2026-07-18

### Added

- Added new now playing icon
- Added "Play next" and "Add to queue" actions to song, album, artist sheets.
  Queueing onto an empty queue now starts playback

### Fixed

- Fixed favorite albums being lost after a forced rescan or a change of grouping
  mode
- Fixed the album sheet's shuffle button doing nothing
- Fixed "Skip to previous" playing the same song with loop-all enabled

### Translation

- [mathis](https://hosted.weblate.org/user/mathiiiiiis/) translated Sono into
  German (100%)
- [Sasha Glazko](https://hosted.weblate.org/user/lenify/) translated Sono into
  Belarusian (100%) and Belarusian (be_TARASK) (100%)
- [Priit Jõerüüt](https://hosted.weblate.org/user/jrthwlate/) translated Sono
  into Estonian (100%)
- [Dan](https://hosted.weblate.org/user/kefir2105/) translated Sono into
  Ukrainian (100%)

## [0.9.0+8] - 2026-06-26

### Added

- Added a search page for songs, albums, artists, playlists, and genres, with
  recent searches and browse-by-genre when empty
- Added new clock icon

### Changed

- Settings now opens from the header gear instead of the navigation bar

### Fixed

- Fixed a startup crash on Windows caused by a flutter_rust_bridge version
  mismatch (pinned to 2.11.1)
- Fixed Sono failing to launch on Linux because bundled plugin libraries weren't
  found at runtime. `$ORIGIN/lib` rpath is now baked into plugin `.so` files at
  build time
- Fixed crashes and other platform issues on desktop by updating sono_query to
  0.8.3
- Fixed text overflowing on home action buttons, library cards, and lyrics
  progress bar when system font scaling is increased
- Fixed "Go to album" button in queue view doing nothing

### Translation

- [mathis](https://hosted.weblate.org/user/mathiiiiiis/) translated Sono into
  German (100%)
- [Sasha Glazko](https://hosted.weblate.org/user/lenify/) translated Sono into
  Belarusian (96%) and Belarusian (be_TARASK) (96%)
- [Priit Jõerüüt](https://hosted.weblate.org/user/jrthwlate/) translated Sono
  into Estonian (99%)
- [Dan](https://hosted.weblate.org/user/kefir2105/) translated Sono into
  Ukrainian (97%)

## [0.8.1+7] - 2026-06-15

### Fixed

- Fixed player's lyrics and queue views not respecting bottom safe area on
  devices with gesture navigation
- Fixed player sub-views (lyrics, queue) rendering outside safe area and a brief
  header flash when opening them
- Hid system 3-dot overflow navigation bar
- Fixed locale picker losing script subtag (e.g. for languages with multiple
  scripts) when persisting a selection

### Translation

- [Sasha Glazko](https://hosted.weblate.org/user/lenify/) translated Sono into
  Belarusian (100%) and Belarusian (be_TARASK) (100%)
- [mathis](https://hosted.weblate.org/user/mathiiiiiis/) translated Sono into
  German (100%)
- [Priit Jõerüüt](https://hosted.weblate.org/user/jrthwlate/) translated Sono
  into Estonian (100%)
- [Ado Listener](https://hosted.weblate.org/user/Ado_Listener/) translated Sono
  into Kazakh (7%)

## [0.8.0+6] - 2026-06-13

### Added

- Added a changelog viewer: the news button on the home and library headers now
  opens the latest release notes in a bottom sheet

### Changed

- Capped the Skia GPU resource cache by device memory tier (32 MB on low-RAM
  devices, 64 MB otherwise)
- Reformatted the changelog to the Keep a Changelog format
- Backfilled changelog entries for every release back to 0.1.9
- Playlists can now have their description edited alongside their name (the
  rename action is now a full edit action)

### Fixed

- Fixed Discord RPC showing as disconnected when reopening settings before the
  saved login finished loading
- Fixed "go to artist" doing nothing on the queue, player, and playlist song
  sheets for songs played from a playlist

## [0.7.2+5] - 2026-06-12

### Fixed

- Fixed severe memory growth when scrolling large libraries: cover tiles kept
  full-resolution art pinned in memory long after it was evicted from Sono's own
  caches, which could reach over 1GB on a few thousand songs. Cover tiles now
  hold only their small decoded image, and the system image cache is freed when
  the app goes to the background

## [0.7.1+5] - 2026-06-12

### Changed

- Sono now detects low-RAM devices and scales itself down: smaller cover caches,
  smaller audio buffers, lower thumbnail resolution, and a tighter player
  carousel on weak hardware
- Cover caches shrink automatically while the app is in the background and
  release memory when the system asks for it, making background playback much
  less likely to be killed on low-end devices
- Player colors are now extracted from cover thumbnails instead of full
  resolution art, cutting peak memory during song changes from up to ~40MB to
  ~1MB
- Cover scanning, thumbnail decoding, and tag-edit file copies no longer run on
  the Android main thread (sono_query 0.8.0), removing stutters during scrolling
  and song changes
- Cover thumbnails now work on devices without MediaStore thumbnails (Android 9
  and below, filesystem-scanned libraries) via a memory-bounded native decode
- Good news: Sono now runs on a Samsung Galaxy Tab A6 from 2016 (slow on boot,
  but it gets there :D)
- On Windows, media overlay artwork goes through the thumbnail cache and
  timeline updates are pushed far less often

### Fixed

- Fixed a crash when the playback notification appeared on Android 12 and below

### Translation

- [Dan](https://hosted.weblate.org/user/kefir2105/) translated Sono into
  Ukrainian (100%)

## [0.7.0+5] - 2026-06-11

### Added

- Incremental rescans: files that haven't changed on disk are skipped using
  mtime+size fingerprints, so startup scans on an unchanged library finish in a
  fraction of the time
- Added a disc number field to tag editing

### Changed

- Tag edits made by other apps are now picked up on normal rescans instead of
  requiring a force rescan
- Unified all cover art loads behind a single byte-budgeted in-memory cache.
  Covers are read from disk once per song instead of up to five times per song
  change, and the cache can no longer balloon memory on libraries with large
  embedded art
- The notification, mini player background, and Discord RPC now use downscaled
  cover thumbnails instead of full resolution art
- Discord RPC remembers recently uploaded covers, so listening through an album
  no longer re-uploads the same image on every track
- Home page now loads with a fixed number of database queries instead of one per
  artist
- Library lists sort in SQL and use fixed-extent rendering for smoother
  scrolling on large libraries
- Cover tag parsing moved off the UI thread and concurrent loads are capped,
  fixing stutter while scrolling through long song and album lists
- Playback position updates are throttled to 4 per second across the UI, and the
  hidden lyrics view no longer does per-tick work behind the player
- The playback queue is only written to the database when it actually changes,
  and the resume position is persisted every 30 seconds instead of every 5
- The spinning cover and marquee pause when the app is in the background
- Non-critical services (Discord RPC, EQ restore, desktop media controls) now
  initialize after the first frame for a faster cold start
- Carousel and scan progress no longer trigger unnecessary rebuilds

### Fixed

- Fixed the startup scan freezing partway through when songs deleted from disk
  were still referenced by playlists or cached lyrics. Databases migrated up
  from older versions now get proper ON DELETE CASCADE on those tables
- Fixed songs not loading for some libraries
- Stopped the tag editor from writing empty genre fields

### Translation

- [Sasha Glazko](https://hosted.weblate.org/user/lenify/) translated Sono into
  Belarusian (100%) and Belarusian (be_TARASK) (100%)
- [Priit Jõerüüt](https://hosted.weblate.org/user/jrthwlate/) translated Sono
  into Estonian (100%)
- [Zartiny](https://hosted.weblate.org/user/Zartiny/) translated Sono into
  French (100%)
- [mathis](https://hosted.weblate.org/user/mathiiiiiis/) translated Sono into
  German (100%)

## [0.6.3+4] - 2026-06-08

### Added

- Added tag editing for songs from the info tab of the song sheet, supporting
  title, artist, album, track number, year, and genres. Edit button shows on the
  song sheet from the library, the player, and the queue
- On Android, the system prompts for permission per file before writing tags

### Changed

- Centralized album display-name choice in the database layer

### Translation

- [mathis](https://hosted.weblate.org/user/mathiiiiiis/) translated Sono into
  German (100%)
- [Priit Jõerüüt](https://hosted.weblate.org/user/jrthwlate/) translated Sono
  into Estonian (94%)
- [Ado Listener](https://hosted.weblate.org/user/Ado_Listener/) started
  translating Sono into Kazakh (1%)

## [0.6.2+4] - 2026-06-07

### Added

- Added album detail page and artist detail pages
- Added genre pages and linked genres from the library
- Added indicators on artist pages
- Added album type inference and labels for albums, EPs, singles, compilations,
  and collaborations
- Added stacked cover artwork for collection cards
- Wired Home page sections, artist rows, song sheets, queue sheets, and player
  sheets to the new detail pages
- Added Kazakh to the language list

### Removed

- Removed lyrics debug logging

### Fixed

- Fixed artist pages showing stale album favorite state after returning from an
  album page
- Fixed in-place regrouping so song rows are preserved when grouping settings
  change
- Fixed a library sheet key issue

### Translation

- [mathis](https://hosted.weblate.org/user/mathiiiiiis/) translated Sono into
  German (100%)

## [0.6.1+4] - 2026-06-06

### Fixed

- Fixed manual rescans (via the rescan button in settings) wiping song likes and
  emptying playlists. Songs now stay in the database during a regroup and only
  their album link is recalculated.
- Database now enforces its own relationships: deleting a song automatically
  cleans up playlist entries and cached lyrics. Dangling rows left by the
  previous bug are cleaned up on first launch.

### Translation

- [Priit Jõerüüt](https://hosted.weblate.org/user/jrthwlate/) translated Sono
  into Estonian (100%)

## [0.6.0+4] - 2026-06-06

### Added

- Added the Library tab with subpages for Songs, Albums, Artists, Liked Songs,
  Favorite Albums, and Favorite Artists
- Added Playlists: create, rename, delete, reorder songs, add to playlist from
  any song sheet, remove from playlist
- Added playlist detail page with full-width cover, scroll-driven header, and
  reorder mode
- Added playlist mosaic cover (2x2 from the first 4 songs) for playlists without
  a custom cover
- Added folder-based album grouping as a settings toggle
- Added desktop OS media controls (Linux MPRIS, Windows SMTC)
- Added text field rows, keyboard-aware padding, and destructive and prominent
  action styles to the bottom modal sheet

### Changed

- Sticky page header now only reveals its background when content scrolls
  underneath
- Reduced mini player height from 90 to 70 px

### Fixed

- Fixed lyrics search using the folder path instead of the album's display title
  when folder-based album grouping is enabled
- Fixed snackbars staying on screen forever instead of auto-dismissing
- Fixed long playlist names wrapping to two lines in the page header
- Fixed playlist 2x2 cover overflowing by a couple of pixels
- Fixed a race between the song sheet closing and the add-to-playlist picker
  opening that could trigger a willPop assertion
- Fixed Discord RPC and secure storage erroring out on Linux

### Translation

- [mathis](https://hosted.weblate.org/user/mathiiiiiis/) translated Sono into
  German (100%)
- [Priit Jõerüüt](https://hosted.weblate.org/user/jrthwlate/) translated Sono
  into Estonian (83%)
- [Dan](https://hosted.weblate.org/user/kefir2105/) translated Sono into
  Ukrainian (80%)

## [0.5.3+3] - 2026-05-26

### Added

- Added new playlist and genre icons

### Changed

- Re-designed favorite album icon pair

### Fixed

- Fixed audio stutter when the app was backgrounded with EQ enabled (the filter
  chain now skips bands at unity gain instead of running all 11 biquads every
  sample)
- Fixed "Go to album" action in the queue song sheet using the artist icon
- Fixed lyrics view not jumping to the current line when opening

### Translation

- [Sasha Glazko](https://hosted.weblate.org/user/lenify) translated Sono into
  Belarusian (be_TARASK) (100%)

## [0.5.2+3] - 2026-05-26

### Added

- Added new album, artist, favorite album (not filled), favorite artist, last
  played, and song icons

### Changed

- Updated pages to use the new icons
- All icons now use `currentColor` instead of a hard-coded black value

### Fixed

- Fixed lyrics view not resetting to the top when changing songs
- Fixed lyrics bottom right radius using the wrong border radius value

## [0.5.1+3] - 2026-05-25

### Added

- Lyrics lines are now tappable and seek to that part of the song

### Changed

- Lyrics auto-scroll only follows the active line when it's already in view
- Lyrics provider credit moved to the end of the scroll area instead of being
  pinned

### Fixed

- Fixed missing translation percentage for Belarusian (be_TARASK) in the
  language picker

### Translation

- [Sasha Glazko](https://hosted.weblate.org/user/lenify) translated Sono into
  Belarusian (100%) and Belarusian (be_TARASK) (84%)
- [Priit Jõerüüt](https://hosted.weblate.org/user/jrthwlate/) translated Sono
  into Estonian (100%)
- [mathis](https://hosted.weblate.org/user/mathiiiiiis/) translated Sono into
  German (100%)
- [Dan](https://hosted.weblate.org/user/kefir2105/) translated Sono into
  Ukrainian (100%)

## [0.5.0+3] - 2026-05-24

### Added

- Added Song Sheet widget
- Added song sharing support
- Added new common/shared localization strings

### Changed

- Replaced three dots with proper ellipses
- Updated contribution documentation with new folder structure
- Added communities section and updated Discord link

### Fixed

- Fixed liked state not syncing across lyrics and queue views
- Fixed spinning cover jumping when looping
- Fixed bottom navigation label clipping with long translations
- Fixed icon alignment issues (home_outlined and home_filled)

### Translation

- [Sasha Glazko](https://hosted.weblate.org/user/lenify) translated Sono into
  Belarusian (78%) and Belarusian (be_TARASK) (78%)
- [Priit Jõerüüt](https://hosted.weblate.org/user/jrthwlate/) translated Sono
  into Estonian (78%)
- [Zartiny](https://hosted.weblate.org/user/Zartiny/) translated Sono into
  French (78%)
- [mathis](https://hosted.weblate.org/user/mathiiiiiis/) translated Sono into
  German (78%)
- [Dan](https://hosted.weblate.org/user/kefir2105/) translated Sono into
  Ukrainian (78%)

## [0.4.91+2] - 2026-05-22

### Translation

- [Sasha Glazko](https://hosted.weblate.org/user/lenify/) translated Sono into
  Belarusian (100%) and Belarusian (be_TARASK) (100%)
- [mathis](https://hosted.weblate.org/user/mathiiiiiis/) translated Sono into
  German (100%)
- [Dan](https://hosted.weblate.org/user/kefir2105/) translated Sono into
  Ukrainian (100%)

## [0.4.9+2] - 2026-05-22

### Added

- Added 4 new languages (Belarusian, Belarusian (be_TARASK), French, Polish)
- Added two buttons at the bottom of Settings (Contributors, Support Me)
- Added Contributors modal (code commits from GitHub, translations maintained
  manually)
- Added a translation progress indicator to the language picker

### Changed

- Removed unnecessary string interpolation in offset formatting
- Moved the language picker under its label so both have full width

### Translation

- [Sasha Glazko](https://hosted.weblate.org/user/lenify/) translated Sono into
  Belarusian (89%) and Belarusian (be_TARASK) (89%)
- [Zartiny](https://hosted.weblate.org/user/Zartiny/) translated Sono into
  French (89%)
- [mathis](https://hosted.weblate.org/user/mathiiiiiis/) translated Sono into
  German (89%)
- [prlz](https://hosted.weblate.org/user/prlz/) translated Sono into Polish
  (89%)

## [0.4.8+2] - 2026-05-20

### Added

- Multi-language support: the app now provides full UI localization in English
  and German
- Language selector: new language preference option in Settings to choose your
  preferred language or follow the system default

### Changed

- Updated dependencies to support localization infrastructure

### Fixed

- Inverted the lyrics sync offset sign

## [0.4.7+2] - 2026-05-18

### Added

- Discord cover uploads now use uguu (primary) with a litterbox fallback instead
  of tmpfiles

### Changed

- Dropped the Discord cover cache TTL to 1 hour
- Updated the privacy policy for lyrics and the new upload hosts

### Fixed

- Fixed the lyrics view toggling repeat-all instead of repeat-one

## [0.4.6+2] - 2026-05-18

### Added

- Added bottom controls to the lyrics view
- Added a global bottom modal sheet

## [0.4.5+2] - 2026-05-17

### Added

- Added an idle progress bar to the lyrics view

### Changed

- Improved the lyrics idle state behavior

### Fixed

- Animate the idle bar transition and absorb blank LRC gaps
- Fixed lyrics not preloading correctly
- Bumped the lyrics service timeout

## [0.4.5+1] - 2026-05-17

### Added

- Added the lyrics view with synced lines, a page header, and a version switcher
- Added lyrics preloading and caching (new LyricsCache table, schema v9)
- Added a lyrics service backed by lrclib
- Added a queue button row (skip, loop, playlist, pause/play) and a
  scroll-to-current button
- Made BouncyTap and the header card global widgets, with an optional border
  radius on widgets

### Changed

- Queue auto-scrolls to the new song

### Fixed

- Fixed wrong lyrics showing for a song
- The currently playing song can no longer be moved in the queue
- The queue now closes when dragged from the top
- Marquee text re-animates whenever it overflows

## [0.4.4+1] - 2026-05-15

### Added

- Added a work-in-progress queue view
- Added a global cover cache (CoverCache)
- Added a drag handle icon

### Changed

- Cover art performance improvements and smoother scrolling

## [0.4.3+1] - 2026-05-14

### Added

- Added queue reordering
- Added secondary player controls
- Added tooltips for accessibility

### Fixed

- Fixed "All Song" label typo to "All Songs"

## [0.4.2+1] - 2026-05-13

### Added

- Added player controls with bouncy animations
- Added a progress bar to the player
- Added a player title row (title, artist, like button)
- Added a liked column to the songs table
- Extracted marquee text into a standalone widget

### Changed

- Mini player now uses the shared marquee text widget

## [0.4.1+1] - 2026-05-12

### Added

- Added a cover carousel and top bar to the fullscreen player
- Added queue origin for the fullscreen player

### Changed

- Cover art now supports external bytes and optional async loading

### Fixed

- Fixed a queue issue

## [0.4.0+1] - 2026-05-11

### Added

- Added an optional thin border on media card covers

### Changed

- Header overlays the avatar border when an image is set

### Fixed

- Use the correct setting key for theme and a light border in both themes

## [0.3.93+1] - 2026-05-11

### Added

- Persist theme mode in the database

## [0.3.91+1] - 2026-05-10

### Added

- Added a profile section in Settings for username and avatar

### Changed

- Home watches profile changes via a Drift stream

### Fixed

- Added bottom clearance so the player no longer overlaps content

## [0.3.9+1] - 2026-05-10

### Added

- Added a playback section in Settings
- Added a privacy policy

## [0.3.8+3] - 2026-05-07

### Changed

- Release workflow adjustments

## [0.3.8+2] - 2026-05-06

### Added

- Added dev and prod build flavors on Android
- Cache extracted color palettes

### Changed

- Moved color extraction off the main isolate

### Fixed

- Reset the palette to fallback when a song has no cover
- Dedupe in-flight color extractions
- Handle rapid song changes during color extraction

## [0.3.7+1] - 2026-05-04

### Added

- Added color extraction from song covers
- Added a work-in-progress fullscreen player that shows extracted cover colors

### Fixed

- CI now only uploads artifacts when a release is actually created

## [0.3.6+1] - 2026-05-02

### Added

- Added CONTRIBUTING.md, issue templates, and a PR template
- Added FUNDING.yml

### Changed

- Battery and memory optimizations

## [0.3.5+1] - 2026-04-30

### Added

- Added gapless playback

## [0.3.4+1] - 2026-04-28

### Added

- Save and restore the last playing queue and position on restart

### Fixed

- The recently added section now plays in the correct order

## [0.3.3+1] - 2026-04-26

### Added

- Added a work-in-progress home page

### Fixed

- Fixed track number always being NULL

## [0.3.2+2] - 2026-04-25

### Changed

- Switched the cover cache to a 3-slot LRU and capped the external image cache
  with LRU eviction
- Settings writes now use transactions

### Fixed

- Persist the discord.enabled setting
- Fixed the Discord token never refreshing and storage inconsistencies
- Fixed audio not playing on Windows
- Fixed the player luminance formula
- Moved the database out of the cache directory
- Fixed overlapping greeting hours
- Fixed a stale interruption flag causing unwanted resume

## [0.3.2+1] - 2026-04-24

### Added

- Added 18 new icons

### Changed

- Icons now use `currentColor` instead of black
- Aligned the header profile icon and updated fallback phrases

## [0.3.1+1] - 2026-04-22

### Added

- Added IconsSheet with all custom SVG icons (bell, heart, pause, play, profile,
  queue, repeat, settings, shuffle, skip)
- Added SonoHeader with a time-based greeting, profile circle, and action pill
- Added a local account table

### Changed

- Migrated icons to IconsSheet and reorganized audio and scanner services into
  subdirectories

## [0.3.0+2] - 2026-04-21

### Added

- Added an iOS folder notice in Settings

### Fixed

- Hide the additional paths section on non-desktop devices

## [0.3.0+1] - 2026-04-21

### Added

- Added an update checker

## [0.2.9+1] - 2026-04-20

### Changed

- Migrated Discord tokens from the database to secure storage

### Fixed

- Sync buffering state and seek position to the media notification
- Discord now deletes all data before a fresh login
- Force-rescan clears songs explicitly
- Clean up stale temp cover art
- Let the media session resolve the new URI before the old file is deleted
- Fixed a missing comma in the EQ filter string

## [0.2.8+3] - 2026-04-17

### Added

- Added an iOS build to the release workflow with background audio mode and file
  sharing for music import

### Fixed

- Removed the iOS permission check and created the readme in the documents
  directory

## [0.2.8+2] - 2026-04-16

### Fixed

- Custom icons are no longer deleted during builds

## [0.2.8+1] - 2026-04-16

### Added

- Added a README with logo and project details

### Changed

- Linux build uses find_library for mimalloc instead of pkg-config

### Fixed

- Discord fully cleans up state on disconnect
- Discord shows a disabled state instead of "not connected" when toggled off
- Added the INTERNET permission to the Android manifest

## [0.2.7+1] - 2026-04-09

### Added

- Added Discord Rich Presence integration
- Added shuffle and repeat controls to the notification

### Changed

- Throttle notification position updates to every 5 seconds

### Fixed

- Show featured artists for songs
- Reload the song list on rescan

## [0.2.6+1] - 2026-04-07

### Added

- Added a settings page
- Added scan config loading with a progress bar during scans
- Added a ScanSettings service for persisting scan config
- Added main-artist detection from parsed artists

### Fixed

- Preserve cover rotation angle across pause and resume
- Force a rescan on change

## [0.2.5+1] - 2026-04-03

### Fixed

- Fixed a marquee loop seam caused by TextPainter width underestimation
- Fixed the mini player inner clip radius
- Reduced box shadow intensity in light mode
- Fixed the overlay being too dark in light mode
- Section arrow button colors now swap based on theme brightness

## [0.2.2+1] - 2026-03-31

### Added

- Added light mode support
- Added an early mini player
- Added bottom navigation and an app shell to control navigation
- Added nav icons with variants

## [0.2.1+1] - 2026-03-29

### Added

- Added widgets for cover art, media cards, and sections
- Added Poppins as the primary font and a primary color

### Fixed

- Fixed playAt ignoring shuffle order
- Fixed the notification showing stale song info when removing songs quickly
- Fixed queue add/remove re-shuffling the entire upcoming order

## [0.2.0+2] - 2026-03-27

### Added

- Added ProGuard keep rules for media_kit and audio_service

### Fixed

- Fixed the notification showing the previous song's cover art on song change
- Fixed a release-build crash on song switch and a stripped notification icon
- Fixed the wrong song playing when starting playback with shuffle enabled
- Fixed RepeatMode not persisting across restarts

## [0.1.9+3] - 2026-03-16

### Added

- First tracked build with a playback queue, metadata sheet, and playback
  controls
- Persist shuffle and repeat mode across restarts
- Persist audio effects (EQ) settings via a key-value settings table
- Chunked scan insertion for the music library

### Changed

- Reworked background audio handling and audio focus

### Fixed

- Clean up orphaned artists and albums after a scan
- Cap mpv memory and throttle position updates
- Re-enable the audio cache with a 10s buffer to prevent playback dropouts
- Prevent double-advance on track completion with repeat-all
- Clean up the previous cover temp file on song change

[unreleased]: https://github.com/appsono/sono-new/compare/v0.13.3+19...HEAD
[0.13.3+19]: https://github.com/appsono/sono-new/compare/v0.13.2+18...v0.13.3+19
[0.13.2+18]: https://github.com/appsono/sono-new/compare/v0.13.1+17...v0.13.2+18
[0.13.1+17]: https://github.com/appsono/sono-new/compare/v0.13.0+16...v0.13.1+17
[0.13.0+16]: https://github.com/appsono/sono-new/compare/v0.12.1+15...v0.13.0+16
[0.12.1+15]: https://github.com/appsono/sono-new/compare/v0.12.0+14...v0.12.1+15
[0.12.0+14]: https://github.com/appsono/sono-new/compare/v0.11.1+13...v0.12.0+14
[0.11.1+13]: https://github.com/appsono/sono-new/compare/v0.11.0+12...v0.11.1+13
[0.11.0+12]: https://github.com/appsono/sono-new/compare/v0.10.1+11...v0.11.0+12
[0.10.1+11]: https://github.com/appsono/sono-new/compare/v0.10.0+10...v0.10.1+11
[0.10.0+10]: https://github.com/appsono/sono-new/compare/v0.9.1+9...v0.10.0+10
[0.9.1+9]: https://github.com/appsono/sono-new/compare/v0.9.0+8...v0.9.1+9
[0.9.0+8]: https://github.com/appsono/sono-new/compare/v0.8.1+7...v0.9.0+8
[0.8.1+7]: https://github.com/appsono/sono-new/compare/v0.8.0+6...v0.8.1+7
[0.8.0+6]: https://github.com/appsono/sono-new/compare/v0.7.2+5...v0.8.0+6
[0.7.2+5]: https://github.com/appsono/sono-new/compare/v0.7.1+5...v0.7.2+5
[0.7.1+5]: https://github.com/appsono/sono-new/compare/v0.7.0+5...v0.7.1+5
[0.7.0+5]: https://github.com/appsono/sono-new/compare/v0.6.3+4...v0.7.0+5
[0.6.3+4]: https://github.com/appsono/sono-new/compare/v0.6.2+4...v0.6.3+4
[0.6.2+4]: https://github.com/appsono/sono-new/compare/v0.6.1+4...v0.6.2+4
[0.6.1+4]: https://github.com/appsono/sono-new/compare/v0.6.0+4...v0.6.1+4
[0.6.0+4]: https://github.com/appsono/sono-new/compare/v0.5.3+3...v0.6.0+4
[0.5.3+3]: https://github.com/appsono/sono-new/compare/v0.5.2+2...v0.5.3+3
[0.5.2+3]: https://github.com/appsono/sono-new/compare/v0.5.1+2...v0.5.2+3
[0.5.1+3]: https://github.com/appsono/sono-new/compare/v0.5.0+2...v0.5.1+3
[0.5.0+3]: https://github.com/appsono/sono-new/compare/v0.4.91+2...v0.5.0+3
[0.4.91+2]: https://github.com/appsono/sono-new/compare/v0.4.9+2...v0.4.91+2
[0.4.9+2]: https://github.com/appsono/sono-new/compare/v0.4.8+2...v0.4.9+2
[0.4.8+2]: https://github.com/appsono/sono-new/compare/v0.4.7+2...v0.4.8+2
[0.4.7+2]: https://github.com/appsono/sono-new/compare/v0.4.6+2...v0.4.7+2
[0.4.6+2]: https://github.com/appsono/sono-new/compare/v0.4.5+2...v0.4.6+2
[0.4.5+2]: https://github.com/appsono/sono-new/compare/v0.4.5+1...v0.4.5+2
[0.4.5+1]: https://github.com/appsono/sono-new/compare/v0.4.4+1...v0.4.5+1
[0.4.4+1]: https://github.com/appsono/sono-new/compare/v0.4.3+1...v0.4.4+1
[0.4.3+1]: https://github.com/appsono/sono-new/compare/v0.4.2+1...v0.4.3+1
[0.4.2+1]: https://github.com/appsono/sono-new/compare/v0.4.1+1...v0.4.2+1
[0.4.1+1]: https://github.com/appsono/sono-new/compare/v0.4.0+1...v0.4.1+1
[0.4.0+1]: https://github.com/appsono/sono-new/compare/v0.3.93+1...v0.4.0+1
[0.3.93+1]: https://github.com/appsono/sono-new/compare/v0.3.91+1...v0.3.93+1
[0.3.91+1]: https://github.com/appsono/sono-new/compare/v0.3.9+1...v0.3.91+1
[0.3.9+1]: https://github.com/appsono/sono-new/compare/v0.3.8+3...v0.3.9+1
[0.3.8+3]: https://github.com/appsono/sono-new/compare/v0.3.8+2...v0.3.8+3
[0.3.8+2]: https://github.com/appsono/sono-new/compare/v0.3.7+1...v0.3.8+2
[0.3.7+1]: https://github.com/appsono/sono-new/compare/v0.3.6+1...v0.3.7+1
[0.3.6+1]: https://github.com/appsono/sono-new/compare/v0.3.5+1...v0.3.6+1
[0.3.5+1]: https://github.com/appsono/sono-new/compare/v0.3.4+1...v0.3.5+1
[0.3.4+1]: https://github.com/appsono/sono-new/compare/v0.3.3+1...v0.3.4+1
[0.3.3+1]: https://github.com/appsono/sono-new/compare/v0.3.2+2...v0.3.3+1
[0.3.2+2]: https://github.com/appsono/sono-new/compare/v0.3.2+1...v0.3.2+2
[0.3.2+1]: https://github.com/appsono/sono-new/compare/v0.3.1+1...v0.3.2+1
[0.3.1+1]: https://github.com/appsono/sono-new/compare/v0.3.0+2...v0.3.1+1
[0.3.0+2]: https://github.com/appsono/sono-new/compare/v0.3.0+1...v0.3.0+2
[0.3.0+1]: https://github.com/appsono/sono-new/compare/v0.2.9+1...v0.3.0+1
[0.2.9+1]: https://github.com/appsono/sono-new/compare/v0.2.8+3...v0.2.9+1
[0.2.8+3]: https://github.com/appsono/sono-new/compare/v0.2.8+2...v0.2.8+3
[0.2.8+2]: https://github.com/appsono/sono-new/compare/v0.2.8+1...v0.2.8+2
[0.2.8+1]: https://github.com/appsono/sono-new/compare/v0.2.7+1...v0.2.8+1
[0.2.7+1]: https://github.com/appsono/sono-new/compare/v0.2.6+1...v0.2.7+1
[0.2.6+1]: https://github.com/appsono/sono-new/compare/v0.2.5+1...v0.2.6+1
[0.2.5+1]: https://github.com/appsono/sono-new/compare/v0.2.2+1...v0.2.5+1
[0.2.2+1]: https://github.com/appsono/sono-new/compare/v0.2.1+1...v0.2.2+1
[0.2.1+1]: https://github.com/appsono/sono-new/compare/v0.2.0+2...v0.2.1+1
[0.2.0+2]: https://github.com/appsono/sono-new/compare/v0.1.9+3...v0.2.0+2
[0.1.9+3]: https://github.com/appsono/sono-new/releases/tag/v0.1.9+3
