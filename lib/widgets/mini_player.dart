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

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'package:sono/pages/player/player_page.dart';
import 'package:sono/services/audio/audio_service.dart';
import 'package:sono/services/covers/cover_thumbs.dart';
import 'package:sono/db/database.dart';
import 'package:sono/theme/sizing.dart';
import 'package:sono/widgets/cover_art.dart';
import 'package:sono/widgets/marquee_text.dart';
import 'package:sono/theme/theme.dart';
import 'package:sono/theme/tokens.dart';
import 'package:sono/theme/icons.dart';

const double _height = 72;
const double _borderWidth = 2;
const double _coverSize = 54;
const double _buttonSize = 36;

class SonoMiniPlayer extends StatelessWidget {
  final SonoDatabase db;
  final bool navBarVisible;

  const SonoMiniPlayer({
    required this.db,
    this.navBarVisible = true,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final audio = AudioService.instance;

    return StreamBuilder<Song?>(
      stream: audio.currentSongStream,
      initialData: audio.currentSong,
      builder: (context, snap) {
        final song = snap.data ?? audio.currentSong;
        if (song == null) return const SizedBox.shrink();

        return GestureDetector(
          onTap: () => _openPlayer(context),
          child: _MiniPlayerContent(song: song, navBarVisible: navBarVisible),
        );
      },
    );
  }

  void _openPlayer(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierColor: Colors.transparent,
        pageBuilder: (_, _, _) => FullscreenPlayer(db: db),
        transitionsBuilder: (_, anim, _, child) {
          return SlideTransition(
            position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
                .animate(
                  CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
                ),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 380),
        reverseTransitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }
}

class _MiniPlayerContent extends StatefulWidget {
  final Song song;
  final bool navBarVisible;

  const _MiniPlayerContent({required this.song, required this.navBarVisible});

  @override
  State<_MiniPlayerContent> createState() => _MiniPlayerContentState();
}

class _MiniPlayerContentState extends State<_MiniPlayerContent> {
  Uint8List? _coverBytes;
  bool _coverLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadCover();
  }

  @override
  void didUpdateWidget(_MiniPlayerContent old) {
    super.didUpdateWidget(old);
    if (old.song.path != widget.song.path) {
      _coverBytes = null;
      _coverLoaded = false;
      _loadCover();
    }
  }

  Future<void> _loadCover() async {
    final bytes = await CoverThumbs.get(widget.song.path);
    if (mounted) {
      setState(() {
        _coverBytes = bytes;
        _coverLoaded = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.sono;
    final sizing = context.sizing;
    final audio = AudioService.instance;

    final outer = Radius.circular(sizing.navBarRadius);
    final inner = Radius.circular(sizing.radius.r8);
    final radius = widget.navBarVisible
        ? BorderRadius.only(
            topLeft: outer,
            topRight: outer,
            bottomLeft: inner,
            bottomRight: inner,
          )
        : BorderRadius.all(outer);

    final onCover = _coverLoaded && _coverBytes != null;

    return Container(
      height: _height * sizing.scale,
      decoration: BoxDecoration(
        color: colors.bgNav,
        borderRadius: radius,
        border: Border.all(color: colors.borderLight10, width: _borderWidth),
        boxShadow: SonoShadows.miniPlayer(Theme.of(context).brightness),
      ),
      child: ClipRRect(
        borderRadius: radius - BorderRadius.circular(_borderWidth),
        child: Container(
          height: 72,
          color: colors.bgNav,
          child: Stack(
            fit: StackFit.expand,
            children: [
              //blurred cover bg
              if (onCover) _BlurredCoverBg(coverBytes: _coverBytes!),

              //content row
              Padding(
                padding: EdgeInsets.symmetric(horizontal: sizing.space.s8),
                child: Center(
                  child: StreamBuilder<bool>(
                    stream: audio.playingStream,
                    builder: (_, playSnap) {
                      final playing = playSnap.data ?? audio.isPlaying;

                      return Row(
                        children: [
                          //cover art
                          SonoCoverArt(
                            key: ValueKey(widget.song.path),
                            path: widget.song.path,
                            coverBytes: _coverBytes,
                            size: _coverSize * sizing.scale,
                            shape: CoverShape.circle,
                            spinning: playing,
                          ),
                          SizedBox(width: sizing.space.s10),

                          //title + artist
                          Expanded(
                            child: StreamBuilder<String?>(
                              stream: audio.artistNameStream,
                              builder: (_, artistSnap) {
                                final artistName =
                                    artistSnap.data ??
                                    audio.currentArtistName ??
                                    'Unknown Artist';
                                return SonoMarqueeText(
                                  title: widget.song.title,
                                  titleStyle: context.text.titleSmall!.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: onCover
                                        ? Colors.white
                                        : colors.textPrimary,
                                  ),
                                  subtitle: artistName,
                                  subtitleStyle: context.text.labelLarge!
                                      .copyWith(
                                        color: onCover
                                            ? Colors.white.withValues(
                                                alpha: 0.6,
                                              )
                                            : colors.textSecondary,
                                      ),
                                );
                              },
                            ),
                          ),
                          SizedBox(width: sizing.space.s8),

                          //controls pill
                          _ControlsPill(),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ===========================
///  Blurred Cover Background
/// ===========================

class _BlurredCoverBg extends StatelessWidget {
  final Uint8List coverBytes;

  const _BlurredCoverBg({required this.coverBytes});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        //cover image
        ImageFiltered(
          imageFilter: ui.ImageFilter.blur(
            sigmaX: 25,
            sigmaY: 25,
            tileMode: TileMode.mirror,
          ),
          child: Image.memory(
            coverBytes,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        ),

        //adaptive overlay based on cover brightness
        _AdaptiveOverlay(coverBytes: coverBytes),
      ],
    );
  }
}

class _AdaptiveOverlay extends StatefulWidget {
  final Uint8List coverBytes;
  const _AdaptiveOverlay({required this.coverBytes});

  @override
  State<_AdaptiveOverlay> createState() => _AdaptiveOverlayState();
}

class _AdaptiveOverlayState extends State<_AdaptiveOverlay> {
  Color _overlay = Colors.transparent;

  @override
  void initState() {
    super.initState();
    _computeOverlay();
  }

  @override
  void didUpdateWidget(_AdaptiveOverlay old) {
    super.didUpdateWidget(old);
    if (old.coverBytes != widget.coverBytes) _computeOverlay();
  }

  Future<void> _computeOverlay() async {
    ui.Image? image;
    try {
      final codec = await ui.instantiateImageCodec(
        widget.coverBytes,
        targetHeight: 48,
        targetWidth: 48,
      );
      final frame = await codec.getNextFrame();
      image = frame.image;

      //sample a small version
      final byteData = await image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );
      if (byteData == null || !mounted) return;

      final pixels = byteData.buffer.asUint8List();
      double total = 0;
      int samples = 0;
      for (int i = 0; i < pixels.length; i += 4) {
        total +=
            (0.299 * pixels[i] +
                0.587 * pixels[i + 1] +
                0.114 * pixels[i + 2]) /
            255;
        samples++;
      }

      if (samples == 0 || !mounted) return;
      final brightness = total / samples; //0.0–1.0

      //dark cover > lighten, light cover > darken, middle > minimal
      final isDark = Theme.of(context).brightness == Brightness.dark;
      Color overlay;
      if (brightness > 0.8) {
        overlay = isDark
            ? const Color(0x73000000)
            : const Color(0x40000000); //darken
      } else {
        overlay = isDark
            ? const Color(0x33000000)
            : const Color(0x1A000000); //subtle darken
      }

      if (mounted) setState(() => _overlay = overlay);
    } catch (_) {
    } finally {
      image?.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(color: _overlay);
  }
}

/// ===========================
///       Controls Pills
/// ===========================

class _ControlsPill extends StatelessWidget {
  const _ControlsPill();

  @override
  Widget build(BuildContext context) {
    final colors = context.sono;
    final sizing = context.sizing;
    final audio = AudioService.instance;

    final iconSize = sizing.icon.i20;
    final buttonSize = _buttonSize * sizing.scale;
    final buttonBox = BoxConstraints(
      minWidth: buttonSize,
      minHeight: buttonSize,
    );

    return Container(
      decoration: BoxDecoration(
        color: colors.bgNav,
        borderRadius: BorderRadius.circular(sizing.navBarRadius * 0.6),
        border: Border.all(color: colors.borderLight10, width: _borderWidth),
      ),
      padding: EdgeInsets.symmetric(horizontal: sizing.space.s4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          //skip previous
          IconButton(
            icon: IconsSheet.svg(
              IconsSheet.skipPreviousFilled,
              size: iconSize,
              color: colors.textPrimary,
            ),
            onPressed: audio.skipPrevious,
            padding: EdgeInsets.zero,
            constraints: buttonBox,
          ),

          //play / pause
          StreamBuilder<bool>(
            stream: audio.playingStream,
            builder: (_, snap) {
              final playing = snap.data ?? audio.isPlaying;
              return IconButton(
                icon: IconsSheet.svg(
                  playing ? IconsSheet.pauseFilled : IconsSheet.playFilled,
                  size: iconSize,
                  color: colors.textPrimary,
                ),
                onPressed: audio.playOrPause,
                padding: EdgeInsets.zero,
                constraints: buttonBox,
              );
            },
          ),

          //skip next
          IconButton(
            icon: IconsSheet.svg(
              IconsSheet.skipNextFilled,
              size: iconSize,
              color: colors.textPrimary,
            ),
            onPressed: audio.skipNext,
            padding: EdgeInsets.zero,
            constraints: buttonBox,
          ),
        ],
      ),
    );
  }
}
