import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../../../core/theme/app_color.dart';

class LinkedInAuthSheet extends StatefulWidget {
  final String authUrl;
  final String redirectUri;

  const LinkedInAuthSheet({
    super.key,
    required this.authUrl,
    required this.redirectUri,
  });

  static Future<String?> show(
    BuildContext context, {
    required String authUrl,
    required String redirectUri,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (_) => LinkedInAuthSheet(
        authUrl: authUrl,
        redirectUri: redirectUri,
      ),
    );
  }

  @override
  State<LinkedInAuthSheet> createState() => _LinkedInAuthSheetState();
}

class _LinkedInAuthSheetState extends State<LinkedInAuthSheet> {
  late final WebViewController _controller;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initWebView();
  }

  void _initWebView() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setUserAgent(
        'Mozilla/5.0 (Linux; Android 10; Mobile) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36',
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            if (mounted) setState(() => _isLoading = true);
            _checkRedirect(url);
          },
          onPageFinished: (String url) {
            if (mounted) setState(() => _isLoading = false);
            _checkRedirect(url);
          },
          onUrlChange: (UrlChange change) {
            if (change.url != null) {
              _checkRedirect(change.url!);
            }
          },
          onNavigationRequest: (NavigationRequest request) {
            final intercepted = _checkRedirect(request.url);
            if (intercepted) {
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
          onWebResourceError: (WebResourceError error) {
            debugPrint(
              '⚠️ [LinkedInAuthSheet] onWebResourceError: isForMainFrame=${error.isForMainFrame}, url=${error.url}, description=${error.description}',
            );

            // 1. If error occurred on our callback URL, intercept the code!
            if (error.url != null && _checkRedirect(error.url!)) {
              return;
            }

            // 2. CRITICAL: Ignore all sub-resource errors (analytics, ad pixels, third-party trackers, etc.).
            // Chromium WebView fires net::ERR_NAME_NOT_RESOLVED for any blocked analytics/telemetry host,
            // which must never disrupt the main OAuth login page.
            if (error.isForMainFrame == false) {
              return;
            }

            final errUrl = error.url ?? '';
            // 3. If the main frame error happened on the redirect callback, intercept it
            if (errUrl.isNotEmpty &&
                (errUrl.contains('/auth/linkedin/callback') ||
                    errUrl.contains('code='))) {
              if (_checkRedirect(errUrl)) {
                return;
              }
            }

            // 4. If error occurred on widget.redirectUri, do not show error
            if (errUrl.isNotEmpty && errUrl.contains(widget.redirectUri)) {
              return;
            }

            if (mounted) {
              setState(() {
                _isLoading = false;
                _errorMessage = error.description;
              });
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.authUrl));
  }

  bool _checkRedirect(String url) {
    try {
      debugPrint('[LinkedInAuthSheet] Checking URL: $url');
      final uri = Uri.parse(url);
      final isCallback = url.startsWith(widget.redirectUri) ||
          url.contains('/auth/linkedin/callback') ||
          (uri.queryParameters.containsKey('code') &&
              (uri.queryParameters.containsKey('state') ||
                  url.toLowerCase().contains('linkedin') ||
                  url.toLowerCase().contains('peersglobal') ||
                  url.toLowerCase().contains('peersunity')));

      if (isCallback) {
        final code = uri.queryParameters['code'];
        if (code != null && code.trim().isNotEmpty) {
          debugPrint('🎯 [LinkedInAuthSheet] OAuth code intercepted: $code');
          if (mounted) {
            Navigator.of(context).pop(code.trim());
          }
          return true;
        }

        final error = uri.queryParameters['error_description'] ??
            uri.queryParameters['error'];
        if (error != null) {
          debugPrint('⚠️ [LinkedInAuthSheet] OAuth returned error: $error');
          if (mounted) {
            Navigator.of(context).pop(null);
          }
          return true;
        }
      }
    } catch (e) {
      debugPrint('[LinkedInAuthSheet] Error checking redirect: $e');
    }
    return false;
  }

  Future<void> _openInExternalBrowser() async {
    try {
      final uri = Uri.parse(widget.authUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint('[LinkedInAuthSheet] Error opening external browser: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColor.darkSurface : Colors.white;
    final headerBorder = isDark ? AppColor.darkBorder : const Color(0xFFE2E8F0);

    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        children: [
          // ── Header Bar ──
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: headerBorder, width: 0.8)),
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A66C2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Center(
                    child: FaIcon(
                      FontAwesomeIcons.linkedinIn,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Continue with LinkedIn',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: isDark ? Colors.white : const Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        'Peers Global',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: isDark ? AppColor.darkTextSecondary : const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(null),
                  icon: Icon(
                    Icons.close_rounded,
                    color: isDark ? Colors.white70 : const Color(0xFF64748B),
                  ),
                  tooltip: 'Cancel',
                ),
              ],
            ),
          ),

          // ── Progress Bar ──
          if (_isLoading)
            const LinearProgressIndicator(
              minHeight: 2.5,
              backgroundColor: Colors.transparent,
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF0A66C2)),
            ),

          // ── Body / Error ──
          Expanded(
            child: _errorMessage != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.wifi_off_rounded,
                            size: 48,
                            color: Colors.redAccent,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Unable to connect to LinkedIn',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 12.5, color: Colors.grey),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ElevatedButton.icon(
                                onPressed: () {
                                  setState(() {
                                    _errorMessage = null;
                                    _isLoading = true;
                                  });
                                  _controller.loadRequest(
                                    Uri.parse(widget.authUrl),
                                  );
                                },
                                icon: const Icon(
                                  Icons.refresh_rounded,
                                  size: 18,
                                ),
                                label: const Text('Try Again'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF0A66C2),
                                  foregroundColor: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 12),
                              OutlinedButton.icon(
                                onPressed: _openInExternalBrowser,
                                icon: const Icon(
                                  Icons.open_in_browser_rounded,
                                  size: 18,
                                ),
                                label: const Text('Open in Browser'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFF0A66C2),
                                  side: const BorderSide(
                                    color: Color(0xFF0A66C2),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )
                : WebViewWidget(controller: _controller),
          ),
        ],
      ),
    );
  }
}
