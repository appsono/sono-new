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

import 'package:sono/l10n/localizations.dart';

import 'package:sono/services/audio/audio_effects_service.dart';
import 'package:sono/services/audio/eq_presets.dart';

/// Localized name of [preset]
///
/// Falls back t raw id if missing
String eqPresetName(AppLocalizations l, EqPreset preset) {
  return switch (preset.id) {
    'flat' => l.settingsEqualizerPresetFlat,
    'bass' => l.settingsEqualizerPresetBass,
    'treble' => l.settingsEqualizerPresetTreble,
    'vocal' => l.settingsEqualizerPresetVocal,
    'rock' => l.settingsEqualizerPresetRock,
    'electronic' => l.settingsEqualizerPresetElectronic,
    'brain_fryer' => l.settingsEqualizerPresetBrainFryer,
    'fryer_ultimate' => l.settingsEqualizerPresetFryerUltimate,
    _ => preset.id,
  };
}

/// EQ row value
///
/// Shows Off, preset name, or Custom
String eqSummary(AppLocalizations l) {
  final fx = AudioEffectsService.instance;
  if (!fx.eqEnabled) return l.settingsEffectOff;

  final preset = fx.currentPreset;
  return preset == null
      ? l.settingsEqualizerPresetCustom
      : eqPresetName(l, preset);
}
