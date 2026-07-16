Pod::Spec.new do |s|
  s.name                = 'CometChatStarscream'
  s.version             = '1.0.2'
  s.summary             = 'CometChat fork of Starscream (WebSocket) — a CometChatSDK runtime dependency.'
  s.homepage            = 'https://www.cometchat.com'
  s.license             = { :type => 'Commercial', :text => 'CometChat' }
  s.author              = 'CometChat'
  s.platform            = :ios, '13.0'
  s.source              = { :http => 'https://library.cometchat.io/ios/v4.0/xcode15/CometChatStarscream_1_0_2.xcframework.zip' }
  s.vendored_frameworks = 'CometChatStarscream.xcframework'
end
