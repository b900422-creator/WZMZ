//
//  BackgroundIntent.swift
//  위젯 버튼(iOS 17+)이 부르는 App Intent. Runner와 HeroWidget 두 타깃에 모두 넣어야 한다.
//  home_widget 플러그인의 백그라운드 워커로 Dart 콜백(interactivityCallback)을 실행한다.
//

import AppIntents
import Foundation
import home_widget

@available(iOS 17, *)
public struct BackgroundIntent: AppIntent {
  static public var title: LocalizedStringResource = "위젯용사 버튼"

  @Parameter(title: "Widget URI")
  var url: URL?

  @Parameter(title: "AppGroup")
  var appGroup: String?

  public init() {}

  public init(url: URL?, appGroup: String?) {
    self.url = url
    self.appGroup = appGroup
  }

  public func perform() async throws -> some IntentResult {
    await HomeWidgetBackgroundWorker.run(url: url, appGroup: appGroup!)
    return .result()
  }
}

/// 앱이 완전히 꺼져 있어도 버튼이 동작하게 한다.
@available(iOS 17, *)
@available(iOSApplicationExtension, unavailable)
extension BackgroundIntent: ForegroundContinuableIntent {}
