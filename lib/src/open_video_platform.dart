import 'package:flutter/services.dart';

const openVideoMethodChannelName = 'com.ezoic/open_video_flutter_sdk';
const openVideoViewType = 'com.ezoic/open_video_flutter_sdk/player';

String openVideoEventChannelName(int viewId) =>
    '$openVideoMethodChannelName/events/$viewId';

const MethodChannel openVideoMethodChannel = MethodChannel(
  openVideoMethodChannelName,
);

Future<void> configureOpenVideo(String domain) {
  return openVideoMethodChannel.invokeMethod<void>('configure', {
    'domain': domain,
  });
}
