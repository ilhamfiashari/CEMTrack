Pod::Spec.new do |s|
  s.name             = 'flutter_litert_flex'
  s.version          = '1.2.0'
  s.summary          = 'Stub: FlexDelegate (SELECT_TF_OPS) disabled on iOS for this app.'
  s.description      = <<-DESC
Vendored stub for iOS. The upstream flutter_litert_flex podspec downloads a
~500MB TensorFlowLiteFlex archive and rebuilds it with a custom dedup step
that (in this project's testing) stripped symbols the archive itself still
needs, breaking the linker. Android is unaffected and keeps using the real
upstream package unmodified. See admin_repository_impl.dart, where
FlexDelegate is only added on non-iOS platforms.
  DESC
  s.homepage         = 'https://github.com/hugocornellier/flutter_litert'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Hugo Cornellier' => 'hugo@hugocornellier.com' }
  s.source           = { :path => '.' }
  s.source_files     = 'Classes/**/*'
  s.dependency 'Flutter'

  s.platform = :ios, '13.0'
  s.swift_version = '5.0'
end
