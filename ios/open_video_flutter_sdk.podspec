#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint open_video_flutter_sdk.podspec` to validate before publishing.
#
Pod::Spec.new do |s|
  s.name             = 'open_video_flutter_sdk'
  s.version          = '0.1.0'
  s.summary          = 'Open Video player for Flutter apps.'
  s.description      = <<-DESC
Shows the shipped Open Video player. Ads and pixels stay in the native core.
                       DESC
  s.homepage         = 'https://github.com/ezoic/open-video-flutter-sdk'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Ezoic Inc' => 'support@ezoic.com' }
  s.source           = { :path => '.' }
  s.source_files = 'open_video_flutter_sdk/Sources/open_video_flutter_sdk/**/*'
  s.dependency 'Flutter'
  s.dependency 'OpenVideo', '~> 0.1.0'
  s.static_framework = true
  s.platform = :ios, '15.0'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.9'

  # If your plugin requires a privacy manifest, for example if it uses any
  # required reason APIs, update the PrivacyInfo.xcprivacy file to describe your
  # plugin's privacy impact, and then uncomment this line. For more information,
  # see https://developer.apple.com/documentation/bundleresources/privacy_manifest_files
  # s.resource_bundles = {'open_video_flutter_sdk_privacy' => ['open_video_flutter_sdk/Sources/open_video_flutter_sdk/PrivacyInfo.xcprivacy']}
end
