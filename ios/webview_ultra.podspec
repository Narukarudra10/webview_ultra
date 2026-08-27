#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint webview_ultra.podspec` to validate before publishing.
#
Pod::Spec.new do |s|
  s.name             = 'webview_ultra'
  s.version          = '0.0.1'
  s.summary          = 'An ultra-optimized multi-platform webview plugin for Flutter.'
  s.description      = <<-DESC
An ultra-optimized, feature-complete, lightweight multi-platform webview plugin for Flutter.
                       DESC
  s.homepage         = 'https://github.com/Narukarudra10/webview_ultra'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Rudra Naruka' => 'narukarudra10@gmail.com' }
  s.source           = { :path => '.' }
  s.source_files = 'webview_ultra/Sources/webview_ultra/**/*'
  s.dependency 'Flutter'
  s.platform = :ios, '13.0'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'

  # If your plugin requires a privacy manifest, for example if it uses any
  # required reason APIs, update the PrivacyInfo.xcprivacy file to describe your
  # plugin's privacy impact, and then uncomment this line. For more information,
  # see https://developer.apple.com/documentation/bundleresources/privacy_manifest_files
  # s.resource_bundles = {'webview_ultra_privacy' => ['webview_ultra/Sources/webview_ultra/PrivacyInfo.xcprivacy']}
end
