import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';

/// Turns true once the splash video has ended (or could not be played).
final splashDoneProvider = StateProvider<bool>((ref) => false);

/// Plays the launch video once. If the session is still loading when it ends,
/// the last frame (the logo) stays on screen.
class SessionSplash extends ConsumerStatefulWidget {
  const SessionSplash({super.key});

  @override
  ConsumerState<SessionSplash> createState() => _SessionSplashState();
}

class _SessionSplashState extends ConsumerState<SessionSplash> {
  static const _asset = 'assets/videos/splash.mp4';

  final _controller = VideoPlayerController.asset(
    _asset,
    // Don't pause music the user is already playing.
    videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
  );
  Timer? _failsafe;
  bool _ready = false;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    // A device that can't play the video must not get stuck here.
    _failsafe = Timer(const Duration(seconds: 6), _finish);
    _play();
  }

  Future<void> _play() async {
    try {
      await _controller.initialize();
      await _controller.setVolume(0);
      if (!mounted) return;
      _controller.addListener(_onVideoChanged);
      setState(() => _ready = true);
      await _controller.play();
    } catch (_) {
      _finish();
    }
  }

  void _onVideoChanged() {
    final value = _controller.value;
    if (value.hasError || value.isCompleted) _finish();
  }

  void _finish() {
    if (_finished || !mounted) return;
    _finished = true;
    _failsafe?.cancel();
    ref.read(splashDoneProvider.notifier).state = true;
  }

  @override
  void dispose() {
    _failsafe?.cancel();
    _controller.removeListener(_onVideoChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Matches the first frame, so the video starts without a flash.
      backgroundColor: const Color(0xFFF2F8FF),
      body: _ready
          ? SizedBox.expand(
              child: FittedBox(
                fit: BoxFit.cover,
                clipBehavior: Clip.hardEdge,
                child: SizedBox(
                  width: _controller.value.size.width,
                  height: _controller.value.size.height,
                  child: VideoPlayer(_controller),
                ),
              ),
            )
          : const SizedBox.expand(),
    );
  }
}
