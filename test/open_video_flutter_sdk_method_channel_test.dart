import 'package:flutter_test/flutter_test.dart';
import 'package:open_video_flutter_sdk/open_video_flutter_sdk.dart';

void main() {
  test('channel name is the planned name', () {
    expect(openVideoMethodChannelName, 'com.ezoic/open_video_flutter_sdk');
    expect(openVideoViewType, 'com.ezoic/open_video_flutter_sdk/player');
  });
}
