Pod::Spec.new do |s|
  s.name             = 'flutter_native_splash'
  s.version          = '2.4.7'
  s.summary          = 'Flutter Native Splash Screen Plugin for macOS'
  s.description      = 'A Flutter plugin for customizing the native splash screen on macOS'
  s.homepage         = 'http://example.com'
  s.license          = { :type => 'MIT' }
  s.author           = { 'Your Name' => 'you@example.com' }
  s.source           = { :path => '.' }
  s.source_files = 'flutter_native_splash/Sources/flutter_native_splash/**/*'
  s.platform          = :osx, '10.11'
  s.swift_version = '5.0'
  s.dependency 'FlutterMacOS'
end
