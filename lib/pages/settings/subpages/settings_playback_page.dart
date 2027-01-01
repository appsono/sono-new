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

import 'package:flutter/material.dart';

import 'package:sono/l10n/localizations.dart';

import 'package:sono/db/database.dart';
import 'package:sono/services/audio/audio_service.dart' as sono;
import 'package:sono/services/audio/sleep_timer_service.dart';
import 'package:sono/services/audio/audio_effects_service.dart';
import 'package:sono/theme/icons.dart';
import 'package:sono/theme/theme.dart';

import 'package:sono/pages/settings/eq_labels.dart';
import 'package:sono/pages/settings/widgets/settings_group.dart';
import 'package:sono/pages/settings/widgets/settings_row.dart';
import 'package:sono/pages/settings/widgets/settings_scaffold.dart';
import 'package:sono/pages/settings/widgets/settings_sleep_timer_sheet.dart';

import 'package:sono/pages/settings/subpages/settings_equalizer_page.dart';
import 'package:sono/pages/settings/subpages/settings_normalisation_page.dart';

/// Playback subpage
class SettingsPlaybackPage extends StatefulWidget {
  final SonoDatabase db;

  const SettingsPlaybackPage({required this.db, super.key});

  @override
  State<SettingsPlaybackPage> createState() => _SettingsPlaybackPageState();
}

class _SettingsPlaybackPageState extends State<SettingsPlaybackPage> {
  late bool _gapless;
  late bool _pauseOnDisconnect;
  late bool _fadeOnPause;
  late double _volume;

  @override
  void initState() {
    super.initState();
    final audio = sono.AudioService.instance;
    _gapless = audio.gapless;
    _pauseOnDisconnect = audio.pauseOnDisconnect;
    _fadeOnPause = audio.fadeOnPause;
    _volume = audio.volume;
  }

  String _sleepValue(AppLocalizations l) {
    final sleep = SleepTimerService.instance;
    if (!sleep.isActive) return l.settingsValueOff;
    switch (sleep.mode) {
      case SleepMode.endOfSong:
        return l.sleepEndOfSong;
      case SleepMode.endOfQueue:
        return l.sleepEndOfQueue;
      case SleepMode.duration:
      case null:
        final left = sleep.remaining ?? Duration.zero;
        return left.inMinutes < 1
            ? l.sleepUnderMinute
            : l.sleepMinutes(left.inMinutes);
    }
  }

  String _normalisationValue(AppLocalizations l) =>
      switch (AudioEffectsService.instance.normalisation) {
        NormalisationMode.off => l.settingsEffectOff,
        NormalisationMode.track => l.settingsNormalisationTrack,
        NormalisationMode.album => l.settingsNormalisationAlbum,
      };

  @override
  Widget build(BuildContext context) {
    final c = context.sono;
    final l = AppLocalizations.of(context);

    return SettingsScaffold(
      db: widget.db,
      title: l.settingsPlayback,
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SettingsGroupLabel(text: l.settingsPlaybackSectionTransitions),
                SettingsGroup(
                  children: [
                    SettingsRow(
                      icon: IconsSheet.songOutlined,
                      accent: c.accentGreen,
                      label: l.settingsPlaybackGapless,
                      subtitle: l.settingsPlaybackGaplessSubtitle,
                      toggle: _gapless,
                      onToggle: (value) {
                        setState(() => _gapless = value);
                        sono.AudioService.instance.setGapless(value);
                      },
                    ),
                    SettingsRow(
                      icon: IconsSheet.crossfadeOutlined,
                      accent: c.accentBlue,
                      label: l.settingsPlaybackCrossfade,
                      planned: true,
                    ),
                    SettingsRow(
                      icon: IconsSheet.volumeLowOutlined,
                      accent: c.accentTeal,
                      label: l.settingsPlaybackFadeOnPause,
                      subtitle: l.settingsPlaybackFadeOnPauseSubtitle,
                      toggle: _fadeOnPause,
                      onToggle: (value) {
                        setState(() => _fadeOnPause = value);
                        sono.AudioService.instance.setFadeOnPause(value);
                      },
                    ),
                  ],
                ),

                SettingsGroupLabel(text: l.settingsPlaybackSectionSound),
                SettingsGroup(
                  children: [
                    SettingsRow(
                      icon: IconsSheet.equalizerOutlined,
                      accent: c.accentAmber,
                      label: l.settingsEqualizer,
                      value: eqSummary(l),
                      onTap: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                SettingsEqualizerPage(db: widget.db),
                          ),
                        );
                        if (mounted) setState(() {});
                      },
                    ),
                    SettingsRow(
                      icon: IconsSheet.volumeOutlined,
                      accent: c.accentPurple,
                      label: l.settingsPlaybackNormalisation,
                      value: _normalisationValue(l),
                      onTap: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                SettingsNormalisationPage(db: widget.db),
                          ),
                        );
                        if (mounted) setState(() {});
                      },
                    ),
                    SettingsSliderRow(
                      label: l.settingsPlaybackVolume,
                      value: l.settingsPlaybackVolumeValue(_volume.round()),
                      current: _volume,
                      min: 0,
                      max: 100,
                      onChanged: (value) {
                        setState(() => _volume = value);
                        sono.AudioService.instance.setVolume(value);
                      },
                    ),
                  ],
                ),

                SettingsGroupLabel(text: l.settingsPlaybackSectionBehaviour),
                SettingsGroup(
                  children: [
                    SettingsRow(
                      icon: IconsSheet.moonOutlined,
                      accent: c.accentLightBlue,
                      label: l.settingsPlaybackSleepTimer,
                      value: _sleepValue(l),
                      onTap: () async {
                        await SleepTimerSheet.show(context);
                        if (mounted) setState(() {});
                      },
                    ),
                    SettingsRow(
                      icon: IconsSheet.castOutlined,
                      accent: c.accentOrange,
                      label: l.settingsPlaybackResumeOnConnect,
                      planned: true,
                    ),
                    SettingsRow(
                      icon: IconsSheet.clockOutlined,
                      accent: c.accentRed,
                      label: l.settingsPlaybackPauseOnDisconnect,
                      toggle: _pauseOnDisconnect,
                      onToggle: (value) {
                        setState(() => _pauseOnDisconnect = value);
                        sono.AudioService.instance.setPauseOnDisconnect(value);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
