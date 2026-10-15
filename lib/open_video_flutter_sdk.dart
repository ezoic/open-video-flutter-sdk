import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'src/open_video_platform.dart';

export 'src/open_video_platform.dart'
    show openVideoMethodChannelName, openVideoViewType;

/// Loads the publisher site, then allows a player to be shown.
class OpenVideo {
  OpenVideo._();

  static final ValueNotifier<bool> configured = ValueNotifier<bool>(false);

  static int _latestCall = 0;

  static Future<void> configure(String domain) async {
    // A new domain must not show players set up for the previous one.
    final call = ++_latestCall;
    configured.value = false;
    await configureOpenVideo(domain);
    // Only the most recent call may show players.
    if (call == _latestCall) configured.value = true;
  }
}

/// Hosts the shipped native player. Stays black until [OpenVideo.configure] finishes.
class OpenVideoPlayer extends StatefulWidget {
  const OpenVideoPlayer({
    super.key,
    this.videoId,
    this.playlistId,
    this.onContentStarted,
    this.onFailed,
    this.onPreviewLimit,
  });

  final String? videoId;
  final String? playlistId;
  final VoidCallback? onContentStarted;
  final void Function(Object error)? onFailed;
  final void Function(Uri watchUrl)? onPreviewLimit;

  @override
  State<OpenVideoPlayer> createState() => _OpenVideoPlayerState();
}

class _OpenVideoPlayerState extends State<OpenVideoPlayer> {
  StreamSubscription<dynamic>? _events;

  bool get _hasOneId {
    final hasVideo = widget.videoId != null && widget.videoId!.isNotEmpty;
    final hasPlaylist =
        widget.playlistId != null && widget.playlistId!.isNotEmpty;
    return hasVideo != hasPlaylist;
  }

  @override
  void dispose() {
    _events?.cancel();
    super.dispose();
  }

  void _listen(int viewId) {
    _events?.cancel();
    _events = EventChannel(openVideoEventChannelName(viewId))
        .receiveBroadcastStream()
        .listen(_onEvent);
  }

  void _onEvent(dynamic event) {
    if (event is! Map) return;
    switch (event['event']) {
      case 'contentStarted':
        widget.onContentStarted?.call();
      case 'failed':
        widget.onFailed?.call(event['message'] ?? 'failed');
      case 'previewLimit':
        final url = event['url'];
        if (url is String) widget.onPreviewLimit?.call(Uri.parse(url));
    }
  }

  Map<String, String> get _creationParams => {
    if (widget.videoId != null && widget.videoId!.isNotEmpty)
      'videoId': widget.videoId!,
    if (widget.playlistId != null && widget.playlistId!.isNotEmpty)
      'playlistId': widget.playlistId!,
  };

  Widget _platformView() {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return AndroidView(
        viewType: openVideoViewType,
        layoutDirection: TextDirection.ltr,
        creationParams: _creationParams,
        creationParamsCodec: const StandardMessageCodec(),
        onPlatformViewCreated: _listen,
      );
    }
    return UiKitView(
      viewType: openVideoViewType,
      creationParams: _creationParams,
      creationParamsCodec: const StandardMessageCodec(),
      onPlatformViewCreated: _listen,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: OpenVideo.configured,
      // Built once and reused, so rebuilds do not recreate the native view.
      child: _hasOneId ? _platformView() : null,
      builder: (context, ready, child) {
        if (!ready || child == null) {
          return const ColoredBox(color: Color(0xFF000000));
        }
        return child;
      },
    );
  }
}
