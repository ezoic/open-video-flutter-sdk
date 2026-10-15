import 'package:flutter/material.dart';
import 'package:open_video_flutter_sdk/open_video_flutter_sdk.dart';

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
  String _status = 'Connecting';
  String _mode = _play == 'playlist' ? 'playlist' : 'video';
  Object? _error;

  @override
  void initState() {
    super.initState();
    _connect();
  }

  Future<void> _connect() async {
    try {
      await OpenVideo.configure('hackasaur.us');
      if (!mounted) return;
      setState(() {
        _status = 'Ready';
        _error = null;
      });
      debugPrint('configured hackasaur.us');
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
          title: Text(_error == null ? _status : 'Could not connect'),
        ),
        body: Column(
          children: [
            Expanded(
              child: OpenVideoPlayer(
                key: ValueKey(_mode),
                videoId: _mode == 'video' ? 'DdXGnZvrBZu' : null,
                playlistId: _mode == 'playlist' ? '5tXyasXrAIp' : null,
                onContentStarted: () => debugPrint('content-started'),
                onFailed: (error) => debugPrint('failed $error'),
                onPreviewLimit: (url) => debugPrint('preview-limit $url'),
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text('$_error', style: const TextStyle(color: Colors.white)),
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
