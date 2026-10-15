import 'package:flutter_test/flutter_test.dart';
import 'package:open_video_flutter_sdk_example/main.dart';

void main() {
  testWidgets('shows the player area', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Video'), findsOneWidget);
    expect(find.text('Playlist'), findsOneWidget);
  });
}
