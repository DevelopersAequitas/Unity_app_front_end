import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../theme/app_color.dart';

/// Interactive Instagram Reel Embed Player widget using official embed URL.
///
/// Supports either a full URL (e.g. `https://www.instagram.com/reel/C8xxx/`)
/// or a direct Reel ID (e.g. `C8xxx`).
class InstaReelEmbedView extends StatefulWidget {
  /// The full Reel URL or Reel ID.
  final String reelUrlOrId;

  /// Aspect ratio for the Reel container. Defaults to vertical 9:16.
  final double aspectRatio;

  /// Whether to include Instagram's captioned details below the video.
  final bool showCaption;

  /// Optional border radius for rounded player corners.
  final BorderRadius? borderRadius;

  const InstaReelEmbedView({
    super.key,
    required this.reelUrlOrId,
    this.aspectRatio = 9 / 16,
    this.showCaption = false,
    this.borderRadius,
  });

  /// Extracts the reel or post shortcode/ID from any Instagram URL.
  static String? extractReelId(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return null;

    // Direct ID without slashes
    if (!trimmed.contains('/') && !trimmed.contains('.')) {
      return trimmed;
    }

    final regExp = RegExp(r'(?:reel|p|tv)\/([A-Za-z0-9_-]+)');
    final match = regExp.firstMatch(trimmed);
    if (match != null && match.groupCount >= 1) {
      return match.group(1);
    }

    // Handle trailing paths
    final segments = Uri.tryParse(trimmed)?.pathSegments ?? [];
    for (int i = 0; i < segments.length - 1; i++) {
      if (segments[i] == 'reel' || segments[i] == 'p' || segments[i] == 'tv') {
        return segments[i + 1];
      }
    }

    return trimmed;
  }

  /// Displays the Instagram Reel inside a clean, modern bottom sheet modal.
  static Future<void> show(
    BuildContext context,
    String reelUrlOrId, {
    bool showCaption = false,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final height = MediaQuery.of(ctx).size.height * 0.88;
        return Container(
          height: height,
          decoration: const BoxDecoration(
            color: Color(0xFF121212),
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Top drag bar & header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(width: 32),
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white30,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: Colors.white),
                      onPressed: () => Navigator.of(ctx).pop(),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ),

              // The Reel Player
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 16, left: 16, right: 16),
                  child: Center(
                    child: InstaReelEmbedView(
                      reelUrlOrId: reelUrlOrId,
                      aspectRatio: 9 / 16,
                      showCaption: showCaption,
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  State<InstaReelEmbedView> createState() => _InstaReelEmbedViewState();
}

class _InstaReelEmbedViewState extends State<InstaReelEmbedView> {
  late final WebViewController _controller;
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initWebView();
  }

  @override
  void didUpdateWidget(covariant InstaReelEmbedView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reelUrlOrId != widget.reelUrlOrId) {
      _loadReel();
    }
  }

  void _initWebView() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (mounted) setState(() => _isLoading = true);
          },
          onPageFinished: (_) {
            if (mounted) setState(() => _isLoading = false);
          },
          onWebResourceError: (error) {
            debugPrint('[InstaReelEmbedView] WebView error: ${error.description}');
            if (mounted) {
              setState(() {
                _hasError = true;
                _isLoading = false;
              });
            }
          },
        ),
      );

    _loadReel();
  }

  void _loadReel() {
    final reelId = InstaReelEmbedView.extractReelId(widget.reelUrlOrId);
    if (reelId == null || reelId.isEmpty) {
      setState(() {
        _hasError = true;
        _isLoading = false;
      });
      return;
    }

    final embedSuffix = widget.showCaption ? 'captioned/' : '';
    final embedUrl = 'https://www.instagram.com/reel/$reelId/embed/$embedSuffix';

    _controller.loadRequest(Uri.parse(embedUrl));
  }

  @override
  Widget build(BuildContext context) {
    final radius = widget.borderRadius ?? BorderRadius.circular(12);

    Widget content = Stack(
      children: [
        Positioned.fill(
          child: WebViewWidget(controller: _controller),
        ),
        if (_isLoading)
          Positioned.fill(
            child: Container(
              color: Colors.black,
              child: const Center(
                child: SizedBox(
                  width: 32,
                  height: 32,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppColor.primaryBlue,
                  ),
                ),
              ),
            ),
          ),
        if (_hasError)
          Positioned.fill(
            child: Container(
              color: Colors.black87,
              padding: const EdgeInsets.all(16),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.play_disabled_rounded,
                      color: Colors.white70,
                      size: 40,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Unable to load Instagram Reel',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _hasError = false;
                          _isLoading = true;
                        });
                        _loadReel();
                      },
                      icon: const Icon(Icons.refresh_rounded, size: 16, color: Colors.white),
                      label: const Text('Retry', style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );

    return ClipRRect(
      borderRadius: radius,
      child: AspectRatio(
        aspectRatio: widget.aspectRatio,
        child: content,
      ),
    );
  }
}
