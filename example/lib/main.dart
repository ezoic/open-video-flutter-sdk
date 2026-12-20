import 'package:ezoic_flutter_sdk/ezoic_flutter_sdk.dart';
import 'package:flutter/material.dart';
import 'package:open_video_flutter_sdk/open_video_flutter_sdk.dart';

const _domain = 'hackasaur.us';
const _play = String.fromEnvironment('PLAY', defaultValue: 'video');

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _ready = false;
  String _mode = _play == 'playlist' ? 'playlist' : 'video';
  Object? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _connect();
    });
  }

  // An Ads failure must not stop the video.
  Future<void> _setUpAds() async {
    try {
      await EzoicAds.initialize(
        const EzoicConfiguration(domain: _domain, autoPresentConsent: false),
      );
      if (!mounted) return;
      final consent = await EzoicAds.presentConsentIfRequired();
      if (consent is Failed) {
        debugPrint('Consent failed (${consent.code}): ${consent.message}');
      } else {
        debugPrint('consent $consent');
      }
    } catch (error) {
      debugPrint('Ads setup failed $error');
    }
  }

  Future<void> _connect() async {
    await _setUpAds();
    if (!mounted) return;
    try {
      await OpenVideo.configure(_domain);
      if (!mounted) return;
      setState(() => _ready = true);
      debugPrint('configured $_domain');
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error);
      debugPrint('configure failed $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          title: Text(
            _error != null
                ? 'Could not connect'
                : (_ready ? 'Ready' : 'Connecting'),
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: _ready
                  ? OpenVideoPlayer(
                      key: ValueKey(_mode),
                      videoId: _mode == 'video' ? 'DdXGnZvrBZu' : null,
                      playlistId: _mode == 'playlist' ? '5tXyasXrAIp' : null,
                      onContentStarted: () => debugPrint('content-started'),
                      onFailed: (error) => debugPrint('failed $error'),
                      onPreviewLimit: (url) => debugPrint('preview-limit $url'),
                    )
                  : const SizedBox.expand(),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  '$_error',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton(
                  onPressed: () => setState(() => _mode = 'video'),
                  child: const Text('Video'),
                ),
                TextButton(
                  onPressed: () => setState(() => _mode = 'playlist'),
                  child: const Text('Playlist'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
