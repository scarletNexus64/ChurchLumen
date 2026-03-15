import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:just_audio/just_audio.dart';
import 'package:video_player/video_player.dart';

import '../../../data/models/content_model.dart';
import '../controllers/home_controller.dart';

class StoryViewerScreen extends StatefulWidget {
  const StoryViewerScreen({
    super.key,
    required this.stories,
    required this.controller,
  });

  final List<ContentModel> stories;
  final HomeController controller;

  @override
  State<StoryViewerScreen> createState() => StoryViewerScreenState();
}

class StoryViewerScreenState extends State<StoryViewerScreen> {
  static const int _defaultDurationPerStory = 5000;

  late final PageController _pageController;
  late final List<double> _progressValues;
  Timer? _timer;
  VideoPlayerController? _videoController;
  AudioPlayer? _audioPlayer;
  int _currentIndex = 0;
  int _currentTimerTicks = 0;
  bool _isVideoLoading = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _progressValues = List<double>.filled(widget.stories.length, 0.0);
    _initializeCurrentStory();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    _disposeVideoController();
    _disposeAudioPlayer();
    super.dispose();
  }

  Future<void> _initializeCurrentStory() async {
    _recordView();
    final story = widget.stories[_currentIndex];
    final mediaUrl = story.mediaUrls.isNotEmpty ? story.mediaUrls.first : null;

    if (mediaUrl != null && _isVideo(mediaUrl)) {
      await _playVideo(mediaUrl);
      return;
    }

    if (mediaUrl != null && _isAudio(mediaUrl)) {
      await _playAudio(mediaUrl);
      return;
    }

    _disposeVideoController();
    _disposeAudioPlayer();
    _startTimer();
  }

  void _recordView() {
    if (_currentIndex < widget.stories.length) {
      widget.controller.viewStoryBackend(widget.stories[_currentIndex].id);
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _currentTimerTicks = 0;
    _timer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _currentTimerTicks += 50;
        final progress = _currentTimerTicks / _defaultDurationPerStory;
        if (progress >= 1.0) {
          _progressValues[_currentIndex] = 1.0;
          _nextStory();
        } else {
          _progressValues[_currentIndex] = progress;
        }
      });
    });
  }

  Future<void> _playVideo(String mediaUrl) async {
    _timer?.cancel();
    _disposeVideoController();
    _disposeAudioPlayer();
    setState(() => _isVideoLoading = true);

    try {
      final controller = mediaUrl.startsWith('http')
          ? VideoPlayerController.networkUrl(Uri.parse(mediaUrl))
          : VideoPlayerController.file(File(mediaUrl));
      await controller.initialize();
      controller.play();
      controller.setLooping(false);
      controller.addListener(_handleVideoProgress);
      _videoController = controller;
    } catch (_) {
      _startTimer();
    } finally {
      if (mounted) {
        setState(() => _isVideoLoading = false);
      }
    }
  }

  void _handleVideoProgress() {
    final controller = _videoController;
    if (!mounted || controller == null || !controller.value.isInitialized) {
      return;
    }

    final duration = controller.value.duration;
    final position = controller.value.position;
    if (duration.inMilliseconds <= 0) return;

    setState(() {
      _progressValues[_currentIndex] =
          position.inMilliseconds / duration.inMilliseconds;
    });

    if (position >= duration && !controller.value.isPlaying) {
      _progressValues[_currentIndex] = 1.0;
      _nextStory();
    }
  }

  void _disposeVideoController() {
    _videoController?.removeListener(_handleVideoProgress);
    _videoController?.dispose();
    _videoController = null;
  }

  Future<void> _playAudio(String mediaUrl) async {
    _timer?.cancel();
    _disposeVideoController();
    _disposeAudioPlayer();

    final player = AudioPlayer();
    _audioPlayer = player;

    try {
      await player.setUrl(mediaUrl);
      await player.play();
      player.positionStream.listen((position) {
        final duration = player.duration;
        if (!mounted || duration == null || duration.inMilliseconds <= 0) {
          return;
        }
        setState(() {
          _progressValues[_currentIndex] =
              position.inMilliseconds / duration.inMilliseconds;
        });
      });
      player.playerStateStream.listen((state) {
        if (!mounted) return;
        if (state.processingState == ProcessingState.completed) {
          _progressValues[_currentIndex] = 1.0;
          _nextStory();
        }
      });
    } catch (_) {
      _startTimer();
    }
  }

  void _disposeAudioPlayer() {
    _audioPlayer?.dispose();
    _audioPlayer = null;
  }

  void _nextStory() {
    if (_currentIndex < widget.stories.length - 1) {
      setState(() {
        _currentIndex++;
      });
      _pageController.animateToPage(
        _currentIndex,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
      );
      _initializeCurrentStory();
    } else {
      Get.back();
    }
  }

  void _previousStory() {
    if (_currentIndex > 0) {
      setState(() {
        _progressValues[_currentIndex] = 0.0;
        for (int i = _currentIndex; i < widget.stories.length; i++) {
          _progressValues[i] = 0.0;
        }
        _currentIndex--;
      });
      _pageController.animateToPage(
        _currentIndex,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
      );
      _initializeCurrentStory();
    } else {
      setState(() => _progressValues[_currentIndex] = 0.0);
      _initializeCurrentStory();
    }
  }

  void _pauseCurrentStory() {
    _timer?.cancel();
    _videoController?.pause();
    _audioPlayer?.pause();
  }

  void _resumeCurrentStory() {
    final controller = _videoController;
    if (controller != null && controller.value.isInitialized) {
      controller.play();
      return;
    }
    if (_audioPlayer != null) {
      _audioPlayer!.play();
      return;
    }
    _startTimer();
  }

  @override
  Widget build(BuildContext context) {
    final story = widget.stories[_currentIndex];
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: GestureDetector(
          onTapDown: (details) {
            final screenWidth = MediaQuery.of(context).size.width;
            if (details.globalPosition.dx < screenWidth / 3) {
              _previousStory();
            } else {
              _progressValues[_currentIndex] = 1.0;
              _nextStory();
            }
          },
          onLongPressStart: (_) => _pauseCurrentStory(),
          onLongPressEnd: (_) => _resumeCurrentStory(),
          child: Stack(
            fit: StackFit.expand,
            children: [
              PageView.builder(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: widget.stories.length,
                itemBuilder: (context, index) {
                  final item = widget.stories[index];
                  return _buildStoryItem(item, index == _currentIndex);
                },
              ),
              Positioned(
                top: 10,
                left: 10,
                right: 10,
                child: Row(
                  children: List.generate(
                    widget.stories.length,
                    (index) => Expanded(child: _buildProgressBar(index)),
                  ),
                ),
              ),
              Positioned(
                top: 30,
                left: 10,
                right: 10,
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: Colors.grey[800],
                      backgroundImage: story.author.avatarUrl.isNotEmpty
                          ? NetworkImage(story.author.avatarUrl)
                          : null,
                      child: story.author.avatarUrl.isEmpty
                          ? const Icon(Icons.person, color: Colors.white)
                          : null,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            story.author.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            _getTimeAgo(story.createdAt),
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.8),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: Get.back,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStoryItem(ContentModel story, bool isCurrent) {
    final mediaUrl = story.mediaUrls.isNotEmpty ? story.mediaUrls.first : null;

    if (mediaUrl != null && _isVideo(mediaUrl)) {
      if (isCurrent &&
          _videoController != null &&
          _videoController!.value.isInitialized) {
        return Center(
          child: AspectRatio(
            aspectRatio: _videoController!.value.aspectRatio,
            child: VideoPlayer(_videoController!),
          ),
        );
      }

      if (_isVideoLoading && isCurrent) {
        return const Center(
          child: CircularProgressIndicator(color: Colors.white),
        );
      }

      return _buildMediaFallback(story);
    }

    if (mediaUrl != null && _isAudio(mediaUrl)) {
      return Stack(
        fit: StackFit.expand,
        children: [
          _buildMediaFallback(story),
          Align(
            alignment: Alignment.center,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.audiotrack, color: Colors.white),
                  SizedBox(width: 10),
                  Text(
                    'Lecture audio...',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    if (mediaUrl != null && mediaUrl.trim().isNotEmpty) {
      return Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            mediaUrl,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return const Center(
                child: CircularProgressIndicator(color: Colors.white),
              );
            },
            errorBuilder: (context, error, stackTrace) =>
                _buildMediaFallback(story),
          ),
          Container(color: Colors.black.withValues(alpha: 0.08)),
          if (story.description.isNotEmpty)
            Align(
              alignment: Alignment.bottomLeft,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 50),
                child: Text(
                  story.description,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      );
    }

    return _buildMediaFallback(story);
  }

  Widget _buildMediaFallback(ContentModel story) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF111827), Color(0xFF312E81)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 80),
      child: Center(
        child: Text(
          story.description.isNotEmpty ? story.description : story.title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildProgressBar(int index) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Stack(
        children: [
          Container(
            height: 3,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(1.5),
            ),
          ),
          FractionallySizedBox(
            widthFactor: _progressValues[index].clamp(0.0, 1.0),
            child: Container(
              height: 3,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _isVideo(String mediaUrl) {
    final value = _normalizedMediaPath(mediaUrl);
    return value.endsWith('.mp4') ||
        value.endsWith('.mov') ||
        value.endsWith('.m4v') ||
        value.endsWith('.webm') ||
        value.endsWith('.avi');
  }

  bool _isAudio(String mediaUrl) {
    final value = _normalizedMediaPath(mediaUrl);
    return value.endsWith('.mp3') ||
        value.endsWith('.wav') ||
        value.endsWith('.aac') ||
        value.endsWith('.m4a') ||
        value.endsWith('.ogg');
  }

  String _normalizedMediaPath(String mediaUrl) {
    final uri = Uri.tryParse(mediaUrl);
    if (uri != null && uri.path.isNotEmpty) {
      return uri.path.toLowerCase();
    }
    return mediaUrl.toLowerCase();
  }

  String _getTimeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 60) return '${diff.inMinutes} min';
    if (diff.inHours < 24) return '${diff.inHours} h';
    return '${diff.inDays} j';
  }
}
