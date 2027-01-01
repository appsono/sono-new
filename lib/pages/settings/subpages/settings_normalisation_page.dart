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

import 'package:sono/db/database.dart';
import 'package:sono/l10n/localizations.dart';

import 'package:sono/services/audio/audio_effects_service.dart';

import 'package:sono/theme/icons.dart';
import 'package:sono/theme/theme.dart';

import 'package:sono/widgets/header.dart';

import 'package:sono/pages/settings/widgets/settings_group.dart';
import 'package:sono/pages/settings/widgets/settings_row.dart';
import 'package:sono/pages/settings/widgets/settings_scaffold.dart';

class SettingsNormalisationPage extends StatefulWidget {
  final SonoDatabase db;

  const SettingsNormalisationPage({required this.db, super.key});

  @override
  State<SettingsNormalisationPage> createState() =>
      _SettingsNormalisationPageState();
}

class _SettingsNormalisationPageState extends State<SettingsNormalisationPage> {
  final _fx = AudioEffectsService.instance;

  late NormalisationMode _mode;
  late double _preamp;
  late bool _preventClipping;

  @override
  void initState() {
    super.initState();
    _mode = _fx.normalisation;
    _preamp = _fx.normalisationPreamp;
    _preventClipping = _fx.preventClipping;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.sono;
    final l = AppLocalizations.of(context);

    return SettingsScaffold(
      db: widget.db,
      title: l.settingsPlaybackNormalisation,
      actions: [
        SonoHeaderAction(
          icon: IconsSheet.updateOutlined,
          tooltip: l.settingsNormalisationResetTooltip,
          onTap: _reset,
        ),
      ],
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SettingsGroupLabel(text: l.settingsNormalisationSectionMode),
                SettingsGroup(
                  dividerInset: 0,
                  children: [
                    SettingsCheckRow(
                      label: l.settingsEffectOff,
                      selected: _mode == NormalisationMode.off,
                      onTap: () => _setMode(NormalisationMode.off),
                    ),
                    SettingsCheckRow(
                      label: l.settingsNormalisationTrack,
                      subtitle: l.settingsNormalisationTrackSubtitle,
                      selected: _mode == NormalisationMode.track,
                      onTap: () => _setMode(NormalisationMode.track),
                    ),
                    SettingsCheckRow(
                      label: l.settingsNormalisationAlbum,
                      subtitle: l.settingsNormalisationAlbumSubtitle,
                      selected: _mode == NormalisationMode.album,
                      onTap: () => _setMode(NormalisationMode.album),
                    ),
                  ],
                ),

                SettingsGroupLabel(text: l.settingsNormalisationSectionTuning),
                SettingsGroup(
                  children: [
                    SettingsSliderRow(
                      label: l.settingsNormalisationPreamp,
                      value: l.settingsNormalisationPreampValue(
                        _preamp.toStringAsFixed(1),
                      ),
                      current: _preamp,
                      min: -15,
                      max: 15,
                      divisions: 60,
                      onChanged: (value) {
                        setState(() => _preamp = value);
                        _fx.setNormalisationPreamp(value);
                      },
                    ),
                    SettingsRow(
                      icon: IconsSheet.volumeHighOutlined,
                      accent: c.accentPurple,
                      label: l.settingsNormalisationPreventClipping,
                      subtitle: l.settingsNormalisationPreventClippingSubtitle,
                      toggle: _preventClipping,
                      onToggle: (value) {
                        setState(() => _preventClipping = value);
                        _fx.setPreventClipping(value);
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

  void _setMode(NormalisationMode mode) {
    setState(() => _mode = mode);
    _fx.setNormalisation(mode);
  }

  Future<void> _reset() async {
    await _fx.resetNormalisation();
    if (!mounted) return;
    setState(() {
      _mode = _fx.normalisation;
      _preamp = _fx.normalisationPreamp;
      _preventClipping = _fx.preventClipping;
    });
  }
}
