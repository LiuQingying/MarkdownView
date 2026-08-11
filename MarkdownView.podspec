Pod::Spec.new do |s|
  s.name             = 'MarkdownView'
  s.version          = '1.6.0'
  s.summary          = 'Markdown View for iOS (custom fork).'
  s.description      = <<-DESC
  Customized MarkdownView based on keitaoouchi/MarkdownView.
  Changes:
  - Expose open webView for host app access
  - Transparent body background in index.html
  - Reuse single WKWebView and support reload via JS
  DESC
  s.homepage         = 'https://github.com/LiuQingying/MarkdownView'
  s.license          = { :type => 'MIT', :file => 'LICENSE' }
  s.author           = { 'LiuQingying' => 'LiuQingying' }
  s.source           = { :git => 'https://github.com/LiuQingying/MarkdownView.git', :tag => s.version.to_s }

  s.ios.deployment_target = '15.0'
  s.swift_version = '5.0'

  s.source_files = 'MarkdownView/**/*.{swift}'
  s.resources    = 'webassets/dist/*'
  s.frameworks   = 'UIKit', 'WebKit'
end
