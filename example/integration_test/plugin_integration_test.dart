import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:open_video_flutter_sdk/open_video_flutter_sdk.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('player stays black before configure', (tester) async {
    const channel = MethodChannel(openVideoMethodChannelName);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    OpenVideo.configured.value = false;
    await tester.pumpWidget(
      const MaterialApp(home: OpenVideoPlayer(videoId: 'DdXGnZvrBZu')),
    );
    expect(
      find.byWidgetPredicate(
        (widget) => widget is ColoredBox && widget.color == const Color(0xFF000000),
      ),
      findsOneWidget,
    );
  });
}
