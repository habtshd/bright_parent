import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:video_player/video_player.dart';
import '../core/theme/app_colors.dart';

/// Production-ready video player widget for clinical video modeling guides.
///
/// Features:
/// - Maintains video aspect ratio (defaults to 16:9 during buffering).
/// - Comprehensive controls: Play/Pause, Seek Bar, ±10s Skip, Duration Counter.
/// - Robust error handling with Retry capability when network stream drops.
/// - Gracefully cleans up and releases `VideoPlayerController` on disposal.
/// - Supports authorized media headers (e.g. JWT Bearer) to protect clinical assets.
class ClinicalVideoPlayer extends StatefulWidget {
  final String videoUrl;
  final Map<String, String>? httpHeaders;
  final VoidCallback? onVideoCompleted;

  const ClinicalVideoPlayer({
    super.key,
    required this.videoUrl,
    this.httpHeaders,
    this.onVideoCompleted,
  });

  @override
  State<ClinicalVideoPlayer> createState() => _ClinicalVideoPlayerState();
}

class _ClinicalVideoPlayerState extends State<ClinicalVideoPlayer> {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';
  bool _showControls = true;
  bool _isCompleted = false;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  @override
  void didUpdateWidget(covariant ClinicalVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoUrl != widget.videoUrl) {
      _controller?.dispose();
      _initializePlayer();
    }
  }

  Future<void> _initializePlayer() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
      _isInitialized = false;
      _isCompleted = false;
    });

    try {
      final uri = Uri.parse(widget.videoUrl);
      _controller = VideoPlayerController.networkUrl(
        uri,
        httpHeaders: widget.httpHeaders ?? {},
      );

      await _controller!.initialize();

      _controller!.addListener(_onControllerUpdate);

      if (mounted) {
        setState(() {
          _isInitialized = true;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('[ClinicalVideoPlayer] Initialization error: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
          _hasError = true;
          _errorMessage = 'Unable to stream video. Tap below to retry.';
        });
      }
    }
  }

  void _onControllerUpdate() {
    if (!mounted || _controller == null) return;

    final position = _controller!.value.position;
    final duration = _controller!.value.duration;

    if (duration > Duration.zero && position >= duration && !_isCompleted) {
      _isCompleted = true;
      widget.onVideoCompleted?.call();
    } else if (position < duration && _isCompleted) {
      _isCompleted = false;
    }

    setState(() {});
  }

  Future<void> _togglePlayPause() async {
    if (_controller == null || !_isInitialized) return;

    if (_controller!.value.isPlaying) {
      await _controller!.pause();
    } else {
      if (_isCompleted) {
        await _controller!.seekTo(Duration.zero);
        _isCompleted = false;
      }
      await _controller!.play();
    }
    setState(() {});
  }

  Future<void> _seekRelative(Duration offset) async {
    if (_controller == null || !_isInitialized) return;

    final current = _controller!.value.position;
    final target = current + offset;
    final max = _controller!.value.duration;

    if (target < Duration.zero) {
      await _controller!.seekTo(Duration.zero);
    } else if (target > max) {
      await _controller!.seekTo(max);
    } else {
      await _controller!.seekTo(target);
    }
  }

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  void dispose() {
    _controller?.removeListener(_onControllerUpdate);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentCol = isDark ? AppColors.accent : AppColors.lightAccent;
    final accentInkCol = isDark ? AppColors.accentInk : AppColors.lightAccentInk;

    final aspectRatio = (_controller != null && _isInitialized && _controller!.value.aspectRatio > 0)
        ? _controller!.value.aspectRatio
        : (16 / 9);

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Container(
        color: const Color(0xFF0F1419),
        child: AspectRatio(
          aspectRatio: aspectRatio,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // 1. Native Video Surface
              if (_isInitialized && _controller != null)
                GestureDetector(
                  onTap: () => setState(() => _showControls = !_showControls),
                  child: VideoPlayer(_controller!),
                ),

              // 2. Loading / Buffering Spinner
              if (_isLoading)
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 32,
                      height: 32,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation<Color>(accentCol),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Loading clinical video...',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),

              // 3. Error Fallback Overlay
              if (_hasError)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.videocam_off_outlined, size: 36, color: accentCol),
                      const SizedBox(height: 10),
                      Text(
                        _errorMessage,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: _initializePlayer,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accentCol,
                          foregroundColor: accentInkCol,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        ),
                        icon: const Icon(Icons.refresh_rounded, size: 16),
                        label: Text(
                          'Retry',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // 4. Interactive Overlay Controls
              if (_isInitialized && _controller != null && _showControls && !_hasError)
                GestureDetector(
                  onTap: () => setState(() => _showControls = !_showControls),
                  child: Container(
                    color: Colors.black.withValues(alpha: 0.4),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Top row: Replay indicator
                        Align(
                          alignment: Alignment.topRight,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.6),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Brightside Clinical Modeling',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: accentCol,
                              ),
                            ),
                          ),
                        ),

                        // Center Controls: Skip -10s, Play/Pause, Skip +10s
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              onPressed: () => _seekRelative(const Duration(seconds: -10)),
                              icon: const Icon(Icons.replay_10_rounded, color: Colors.white, size: 28),
                            ),
                            const SizedBox(width: 16),
                            InkWell(
                              onTap: _togglePlayPause,
                              borderRadius: BorderRadius.circular(28),
                              child: Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.4),
                                      blurRadius: 10,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                alignment: Alignment.center,
                                child: Icon(
                                  _controller!.value.isPlaying
                                      ? Icons.pause_rounded
                                      : (_isCompleted ? Icons.replay_rounded : Icons.play_arrow_rounded),
                                  size: 32,
                                  color: const Color(0xFF111418),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            IconButton(
                              onPressed: () => _seekRelative(const Duration(seconds: 10)),
                              icon: const Icon(Icons.forward_10_rounded, color: Colors.white, size: 28),
                            ),
                          ],
                        ),

                        // Bottom Scrubber Bar & Timestamps
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _formatDuration(_controller!.value.position),
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  _formatDuration(_controller!.value.duration),
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: VideoProgressIndicator(
                                _controller!,
                                allowScrubbing: true,
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                colors: VideoProgressColors(
                                  playedColor: accentCol,
                                  bufferedColor: Colors.white.withValues(alpha: 0.3),
                                  backgroundColor: Colors.white.withValues(alpha: 0.15),
                                ),
                              ),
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
      ),
    );
  }
}

