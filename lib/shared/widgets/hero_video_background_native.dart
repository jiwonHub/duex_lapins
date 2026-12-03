import 'dart:async';
import 'dart:io';

import 'package:deux_lapins/core/theme/app_theme.dart';
import 'package:deux_lapins/shared/widgets/app_image.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class HeroVideoBackground extends StatefulWidget {
  const HeroVideoBackground({
    super.key,
    required this.url,
    required this.fallbackImageUrl,
  });

  final String url;
  final String fallbackImageUrl;

  @override
  State<HeroVideoBackground> createState() => _HeroVideoBackgroundState();
}

class _HeroVideoBackgroundState extends State<HeroVideoBackground> {
  VideoPlayerController? _controller;
  Directory? _temporaryDirectory;

  int _loadVersion = 0;

  @override
  void initState() {
    super.initState();

    unawaited(_initializeVideo());
  }

  @override
  void didUpdateWidget(covariant HeroVideoBackground oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.url != widget.url) {
      unawaited(_initializeVideo());
    }
  }

  bool _isCurrent(int version) {
    return mounted && version == _loadVersion;
  }

  Future<void> _initializeVideo() async {
    final version = ++_loadVersion;
    final source = widget.url.trim();

    final oldController = _controller;
    final oldDirectory = _temporaryDirectory;

    _controller = null;
    _temporaryDirectory = null;

    await _release(oldController, oldDirectory);

    if (!_isCurrent(version)) return;
    if (source.isEmpty) return;

    VideoPlayerController? controller;
    Directory? directory;

    try {
      final uri = Uri.parse(source);

      if (uri.scheme == 'data') {
        final data = uri.data;

        if (data == null) {
          throw const FormatException('유효하지 않은 동영상 데이터입니다.');
        }

        final extension = switch (data.mimeType) {
          'video/mp4' => 'mp4',
          'video/webm' => 'webm',
          'video/quicktime' => 'mov',
          _ => throw const FormatException('지원하지 않는 동영상 형식입니다.'),
        };

        directory = await Directory.systemTemp.createTemp('deux_hero_');

        final file = File('${directory.path}/hero.$extension');

        await file.writeAsBytes(data.contentAsBytes());

        if (!_isCurrent(version)) {
          await _release(null, directory);
          return;
        }

        controller = VideoPlayerController.file(
          file,
          videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
        );
      } else if (uri.scheme == 'http' || uri.scheme == 'https') {
        controller = VideoPlayerController.networkUrl(
          uri,
          videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
        );
      } else {
        throw const FormatException('지원하지 않는 동영상 주소입니다.');
      }

      await controller.initialize();

      if (!_isCurrent(version)) {
        await _release(controller, directory);
        return;
      }

      await controller.setLooping(true);
      await controller.setVolume(0);

      if (!_isCurrent(version)) {
        await _release(controller, directory);
        return;
      }

      await controller.play();

      if (!_isCurrent(version)) {
        await _release(controller, directory);
        return;
      }

      setState(() {
        _controller = controller;
        _temporaryDirectory = directory;
      });

      debugPrint('[HERO VIDEO] 재생 초기화 성공');
    } catch (error) {
      debugPrint('[HERO VIDEO ERROR] $error');

      await _release(controller, directory);

      if (!_isCurrent(version)) return;

      setState(() {
        _controller = null;
        _temporaryDirectory = null;
      });
    }
  }

  Future<void> _release(
    VideoPlayerController? controller,
    Directory? directory,
  ) async {
    try {
      await controller?.dispose();
    } catch (error) {
      debugPrint('[HERO VIDEO DISPOSE] $error');
    }

    try {
      if (directory != null && await directory.exists()) {
        await directory.delete(recursive: true);
      }
    } catch (error) {
      debugPrint('[HERO VIDEO CLEANUP] $error');
    }
  }

  @override
  void dispose() {
    _loadVersion++;

    final controller = _controller;
    final directory = _temporaryDirectory;

    _controller = null;
    _temporaryDirectory = null;

    unawaited(_release(controller, directory));

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    return Stack(
      fit: StackFit.expand,
      children: [
        if (widget.fallbackImageUrl.trim().isNotEmpty)
          AppImage(url: widget.fallbackImageUrl)
        else
          const ColoredBox(color: AppTheme.soft),

        if (controller != null)
          ValueListenableBuilder<VideoPlayerValue>(
            valueListenable: controller,
            builder: (context, value, child) {
              if (!value.isInitialized ||
                  value.hasError ||
                  value.size.isEmpty) {
                return const SizedBox.shrink();
              }

              return ClipRect(
                child: FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: value.size.width,
                    height: value.size.height,
                    child: VideoPlayer(controller),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
