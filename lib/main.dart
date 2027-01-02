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

import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:media_kit/media_kit.dart';
import 'package:audio_service/audio_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:image_picker_android/image_picker_android.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';

import 'package:sono/l10n/localizations.dart';
import 'package:sono/pages/startup_error_page.dart';
import 'package:sono/providers/core_providers.dart';
import 'package:sono/router/router.dart';

import 'package:sono/theme/theme.dart';
import 'package:sono/theme/breakpoints.dart';

import 'package:sono/db/database.dart';
import 'package:sono/services/audio/audio_handler.dart';
import 'package:sono/services/audio/audio_service.dart' as sono;
import 'package:sono/services/audio/audio_effects_service.dart';
import 'package:sono/services/audio/sleep_timer_service.dart';
import 'package:sono/services/covers/cover_memory_pressure.dart';
import 'package:sono/services/device_profile.dart';
import 'package:sono/services/locale_service.dart';
import 'package:sono/services/discord_rpc/discord_rpc_service.dart';
import 'package:sono/services/scrobble/audio_binder.dart';
import 'package:sono/services/scrobble/scrobble_service.dart';
import 'package:sono/services/smtc_service.dart';
import 'package:sono/services/update_service.dart';
import 'package:sono/services/theme_service.dart';
import 'package:sono/services/appearance_service.dart';

import 'package:sono/utils/status_bar_style.dart';

const kShots = bool.fromEnvironment('SONO_SHOTS');

const double kShotsTopInset = 30;
const double kShotsBottomInset = 18;

late AudioHandler audioHandler;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  //smoother scroll on Android devices where touch input rate doesnt match
  //display refresh rate
  GestureBinding.instance.resamplingEnabled = true;
  if (Platform.isAndroid) {
    SystemChrome.setEnabledSystemUIMode(
      kShots ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
    );
  }

  final SonoDatabase db;
  try {
    db = await _startup();
  } catch (error, stack) {
    FlutterError.reportError(
      FlutterErrorDetails(exception: error, stack: stack, library: 'startup'),
    );
    runApp(StartupErrorApp(error: error, stack: stack));
    return;
  }

  PaintingBinding.instance.imageCache
    ..maximumSize = DeviceProfile.imageCacheEntries
    ..maximumSizeBytes = DeviceProfile.imageCacheBytes;

  //android 13+ uses photo picker, older version need opt-in
  final picker = ImagePickerPlatform.instance;
  if (picker is ImagePickerAndroid) {
    picker.useAndroidPhotoPicker = true;
  }

  runApp(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: const SonoApp(),
    ),
  );

  //everything below does not affect first paint
  //keystore reads (discord) are slow on android
  //and must NOT block startup
  unawaited(AudioEffectsService.instance.loadSettings());
  unawaited(SleepTimerService.instance.loadSettings());

  DiscordRpcService.instance.attachDb(db);
  unawaited(DiscordRpcService.instance.loadState());

  SmtcService.instance.attachDb(db);
  unawaited(SmtcService.instance.init());

  ScrobbleService.instance.attachDb(db);
  unawaited(ScrobbleService.instance.loadState());
  ScrobbleAudioBinder.start(db);

  UpdateService.instance.attachDb(db);

  CoverMemoryPressure.instance.install();
  unawaited(
    SystemChannels.skia.invokeMethod(
      'Skia.setResourceCacheMaxBytes',
      DeviceProfile.skiaResourceCacheBytes,
    ),
  );

  if (Platform.isIOS) unawaited(_createIosReadme());
}

/// Everything that has to finish before first frame
Future<SonoDatabase> _startup() async {
  MediaKit.ensureInitialized();
  //DateFormat throws on a locale showse data was never loaded
  await initializeDateFormatting();
  await DeviceProfile.detect();

  final db = SonoDatabase();

  await sono.AudioService.instance.init();
  audioHandler = await AudioService.init(
    builder: () => SonoAudioHandler(db),
    config: AudioServiceConfig(
      androidNotificationChannelId: 'wtf.sono.audio',
      androidNotificationChannelName: Platform.isAndroid
          ? 'Now Playing'
          : 'Sono',
      androidStopForegroundOnPause: false,
      androidShowNotificationBadge: true,
      androidNotificationClickStartsActivity: true,
      androidResumeOnClick: true,
      androidNotificationIcon: 'drawable/ic_notification',
      artDownscaleWidth: 512,
      artDownscaleHeight: 512,
    ),
  );

  sono.AudioService.instance.attachDb(db);
  AudioEffectsService.instance.attachDb(db);
  LocaleService.instance.attachDb(db);
  ThemeService.instance.attachDb(db);
  AppearanceService.instance.attachDb(db);
  SleepTimerService.instance.attach(sono.AudioService.instance);
  SleepTimerService.instance.attachDb(db);

  //only locale, theme and appearance gate first frame
  await Future.wait([
    LocaleService.instance.loadSaved(),
    ThemeService.instance.loadSaved(),
    AppearanceService.instance.loadSaved(),
  ]);

  return db;
}

class SonoApp extends ConsumerStatefulWidget {
  const SonoApp({super.key});

  static final messengerKey = GlobalKey<ScaffoldMessengerState>();

  @override
  ConsumerState<SonoApp> createState() => _SonoAppState();
}

class _SonoAppState extends ConsumerState<SonoApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  //fires when device flips light/dark, inclding on whatever
  //schedule user set in system settings
  @override
  void didChangePlatformBrightness() {
    ThemeService.instance.resolve();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: ThemeService.colorsNotifier,
      builder: (_, colors, _) {
        return ValueListenableBuilder<Locale?>(
          valueListenable: LocaleService.notifier,
          builder: (_, locale, _) {
            return MaterialApp.router(
              routerConfig: ref.watch(routerProvider),
              scaffoldMessengerKey: SonoApp.messengerKey,
              debugShowCheckedModeBanner: !kShots,
              theme: buildSonoTheme(colors),
              locale: locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: LocaleService.supportedLocales,
              builder: (context, child) {
                Widget wrapped = SonoStatusBarStyle(
                  child: SonoWindowScope(child: child!),
                );
                if (kShots) {
                  const pad = EdgeInsets.only(
                    top: kShotsTopInset,
                    bottom: kShotsBottomInset,
                  );
                  wrapped = MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      padding: pad,
                      viewPadding: pad,
                      viewInsets: EdgeInsets.zero,
                    ),
                    child: wrapped,
                  );
                }
                return wrapped;
              },
            );
          },
        );
      },
    );
  }
}

Future<void> _createIosReadme() async {
  final docs = await getApplicationDocumentsDirectory();
  final readme = File('${docs.path}/Put your music here.txt');
  if (!await readme.exists()) {
    await readme.writeAsString(
      'Put your music files (mp3, flac, m4a, ogg, wav, opus) into this folder. \n'
      'Sono will pick them automatically on the next scan.',
    );
  }
}
