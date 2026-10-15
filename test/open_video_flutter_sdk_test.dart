import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_video_flutter_sdk/open_video_flutter_sdk.dart';

void main() {
  testWidgets('player stays black until configure finishes', (tester) async {
    OpenVideo.configured.value = false;
    await tester.pumpWidget(
      const MaterialApp(
        home: OpenVideoPlayer(videoId: 'DdXGnZvrBZu'),
      ),
    );
    expect(
      find.byWidgetPredicate(
        (widget) => widget is ColoredBox && widget.color == const Color(0xFF000000),
      ),
      findsOneWidget,
    );
    expect(find.byType(UiKitView), findsNothing);
    expect(find.byType(AndroidView), findsNothing);
  });

  test('a second configure hides players until it finishes', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const channel = MethodChannel(openVideoMethodChannelName);
    final reply = Completer<Object?>();
    messenger.setMockMethodCallHandler(channel, (_) => reply.future);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    OpenVideo.configured.value = true;
    final pending = OpenVideo.configure('example.com');
    expect(OpenVideo.configured.value, isFalse);
    reply.complete(null);
    await pending;
    expect(OpenVideo.configured.value, isTrue);
  });

  test('an earlier configure finishing late does not show players', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const channel = MethodChannel(openVideoMethodChannelName);
    final replies = <Completer<Object?>>[];
    messenger.setMockMethodCallHandler(channel, (_) {
      final reply = Completer<Object?>();
      replies.add(reply);
      return reply.future;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    final first = OpenVideo.configure('first.com');
    final second = OpenVideo.configure('second.com');
    replies[0].complete(null);
    await first;
    expect(OpenVideo.configured.value, isFalse);
    replies[1].complete(null);
    await second;
    expect(OpenVideo.configured.value, isTrue);
  });

  test('a failed configure leaves players hidden', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const channel = MethodChannel(openVideoMethodChannelName);
    messenger.setMockMethodCallHandler(
      channel,
      (_) async => throw PlatformException(code: 'configure'),
    );
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    OpenVideo.configured.value = true;
    await expectLater(
      OpenVideo.configure('example.com'),
      throwsA(isA<PlatformException>()),
    );
    expect(OpenVideo.configured.value, isFalse);
  });
}
