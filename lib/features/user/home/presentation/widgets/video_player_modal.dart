import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/router/app_routes.dart';
import '../../../../../core/theme/app_colors.dart';

class VideoChapter {
  final int startSeconds;
  final String title;
  final String timestamp;

  const VideoChapter({
    required this.startSeconds,
    required this.title,
    required this.timestamp,
  });
}

class VideoItem {
  final String title;
  final String subtitle;
  final String durationStr;
  final int totalSeconds;
  final String thumbnailAsset;
  final String tag;
  final List<VideoChapter> chapters;

  const VideoItem({
    required this.title,
    required this.subtitle,
    required this.durationStr,
    required this.totalSeconds,
    required this.thumbnailAsset,
    required this.tag,
    required this.chapters,
  });
}

class VideoPlayerModal extends StatefulWidget {
  final VideoItem video;

  const VideoPlayerModal({super.key, required this.video});

  static void show(BuildContext context, VideoItem video) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => VideoPlayerModal(video: video),
    );
  }

  @override
  State<VideoPlayerModal> createState() => _VideoPlayerModalState();
}

class _VideoPlayerModalState extends State<VideoPlayerModal> {
  late bool _isPlaying;
  late double _currentSeconds;
  bool _isMuted = false;
  Timer? _playbackTimer;

  @override
  void initState() {
    super.initState();
    _isPlaying = true;
    _currentSeconds = 0.0;
    _startTimer();
  }

  void _startTimer() {
    _playbackTimer?.cancel();
    _playbackTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      if (_isPlaying) {
        setState(() {
          if (_currentSeconds + 0.5 >= widget.video.totalSeconds) {
            _currentSeconds = widget.video.totalSeconds.toDouble();
            _isPlaying = false;
          } else {
            _currentSeconds += 0.5;
          }
        });
      }
    });
  }

  void _togglePlayPause() {
    setState(() {
      _isPlaying = !_isPlaying;
      if (_isPlaying && _currentSeconds >= widget.video.totalSeconds) {
        _currentSeconds = 0;
      }
    });
  }

  void _seekTo(double seconds) {
    setState(() {
      _currentSeconds = seconds.clamp(0.0, widget.video.totalSeconds.toDouble());
    });
  }

  String _formatTime(double sec) {
    final s = sec.toInt();
    final m = s ~/ 60;
    final remS = s % 60;
    return '${m.toString().padLeft(2, '0')}:${remS.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _playbackTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Drag handle & close header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primaryOrange.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.primaryOrange.withValues(alpha: 0.4)),
                  ),
                  child: Text(
                    widget.video.tag,
                    style: const TextStyle(
                      color: AppColors.primaryOrange,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: Colors.white70),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          // Video Player Screen
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(
              children: [
                // Video Poster / Visual Frame
                Positioned.fill(
                  child: Image.asset(
                    widget.video.thumbnailAsset,
                    fit: BoxFit.cover,
                  ),
                ),

                // Dark vignette overlay
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.25),
                          Colors.black.withValues(alpha: 0.65),
                        ],
                      ),
                    ),
                  ),
                ),

                // Center Play / Pause Button
                Center(
                  child: GestureDetector(
                    onTap: _togglePlayPause,
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white38, width: 2),
                      ),
                      child: Icon(
                        _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 38,
                      ),
                    ),
                  ),
                ),

                // Live Equalizer Indicator when Playing
                if (_isPlaying)
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.graphic_eq_rounded, color: AppColors.primaryOrange, size: 16),
                          SizedBox(width: 4),
                          Text('Playing', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),

                // Bottom Controls Bar
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.9),
                          Colors.transparent,
                        ],
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Scrubber Slider
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            trackHeight: 3,
                            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                            overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
                            activeTrackColor: AppColors.primaryOrange,
                            inactiveTrackColor: Colors.white24,
                            thumbColor: AppColors.primaryOrange,
                          ),
                          child: Slider(
                            value: _currentSeconds.clamp(0.0, widget.video.totalSeconds.toDouble()),
                            min: 0.0,
                            max: widget.video.totalSeconds.toDouble(),
                            onChanged: _seekTo,
                          ),
                        ),

                        // Time and controls row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                GestureDetector(
                                  onTap: _togglePlayPause,
                                  child: Icon(
                                    _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                    color: Colors.white,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  '${_formatTime(_currentSeconds)} / ${widget.video.durationStr}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    fontFamily: 'monospace',
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                GestureDetector(
                                  onTap: () => setState(() => _isMuted = !_isMuted),
                                  child: Icon(
                                    _isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                                    color: Colors.white70,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                const Icon(Icons.fullscreen_rounded, color: Colors.white70, size: 22),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Video Info & Interactive Chapters
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    widget.video.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.video.subtitle,
                    style: const TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 12.5,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Chapters Section
                  const Row(
                    children: [
                      Icon(Icons.bookmarks_rounded, color: AppColors.primaryOrange, size: 16),
                      SizedBox(width: 6),
                      Text(
                        'Video Chapters',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  ...widget.video.chapters.map((ch) {
                    final isActive = _currentSeconds >= ch.startSeconds &&
                        (widget.video.chapters.indexOf(ch) == widget.video.chapters.length - 1 ||
                            _currentSeconds < widget.video.chapters[widget.video.chapters.indexOf(ch) + 1].startSeconds);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: isActive
                            ? AppColors.primaryOrange.withValues(alpha: 0.15)
                            : const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isActive
                              ? AppColors.primaryOrange.withValues(alpha: 0.5)
                              : const Color(0xFF334155),
                          width: 1.2,
                        ),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => _seekTo(ch.startSeconds.toDouble()),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: isActive
                                        ? AppColors.primaryOrange
                                        : const Color(0xFF0F172A),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    ch.timestamp,
                                    style: TextStyle(
                                      color: isActive ? Colors.white : const Color(0xFF94A3B8),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    ch.title,
                                    style: TextStyle(
                                      color: isActive ? Colors.white : const Color(0xFFE2E8F0),
                                      fontSize: 13,
                                      fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Icon(
                                  isActive ? Icons.play_circle_fill_rounded : Icons.play_circle_outline_rounded,
                                  color: isActive ? AppColors.primaryOrange : const Color(0xFF64748B),
                                  size: 20,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),

                  const SizedBox(height: 18),

                  // Bottom CTA: Explore Fleet
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      context.push(AppRoutes.userExplore);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryOrange,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Text(
                      'Explore Available Vehicles',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
