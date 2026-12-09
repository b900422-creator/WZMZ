//
//  HeroWidget.swift
//  위젯용사 iOS 홈 화면 위젯.
//
//  계산은 하지 않는다. Dart 쪽(lib/widget/widget_bridge.dart)이 App Group에 저장한
//  값을 읽어서 그리기만 하고, 버튼은 BackgroundIntent로 Dart 콜백을 부른다.
//
//  배경: iOS는 위젯을 진짜 투명하게 만들 수 없다. 앱이 사용자의 홈 화면 스크린샷에서
//  위젯 자리만큼 잘라 "hero_bg_path"에 저장하면 그 그림을 배경으로 깔아 투명해
//  보이게 한다. 아직 없으면 시스템 기본 배경이 보인다.
//

import SwiftUI
import WidgetKit

private let appGroupId = "group.com.wzmz.wzmz"

struct HeroEntry: TimelineEntry {
  let date: Date
  let level: Int
  let hp: Int
  let maxHp: Int
  let coins: Int
  let pending: Int
  let resting: Bool
  let event: String
  let backgroundPath: String?

  static let placeholder = HeroEntry(
    date: Date(), level: 1, hp: 100, maxHp: 100, coins: 0, pending: 0,
    resting: false, event: "용사가 동네 순찰을 시작했다.", backgroundPath: nil)
}

struct HeroProvider: TimelineProvider {
  func placeholder(in context: Context) -> HeroEntry { .placeholder }

  func getSnapshot(in context: Context, completion: @escaping (HeroEntry) -> Void) {
    completion(context.isPreview ? .placeholder : load())
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<HeroEntry>) -> Void) {
    // 30분 뒤에 다시 그려 달라고 요청한다. 실제 간격은 WidgetKit 예산에 따라 달라진다.
    let next = Calendar.current.date(byAdding: .minute, value: 30, to: Date())!
    completion(Timeline(entries: [load()], policy: .after(next)))
  }

  private func load() -> HeroEntry {
    let d = UserDefaults(suiteName: appGroupId)
    func int(_ key: String, _ fallback: Int) -> Int {
      d?.object(forKey: key) == nil ? fallback : d!.integer(forKey: key)
    }
    return HeroEntry(
      date: Date(),
      level: int("hero_level", 1),
      hp: int("hero_hp", 100),
      maxHp: int("hero_max_hp", 100),
      coins: int("hero_coins", 0),
      pending: int("hero_pending", 0),
      resting: d?.bool(forKey: "hero_resting") ?? false,
      event: d?.string(forKey: "hero_event") ?? "앱을 한 번 열어 주세요",
      backgroundPath: d?.string(forKey: "hero_bg_path"))
  }
}

struct HeroWidgetView: View {
  let entry: HeroEntry

  var body: some View {
    VStack(alignment: .leading, spacing: 4) {
      Spacer(minLength: 0)
      bubble(entry.event)
      // TODO: 도트 스프라이트로 교체. 지금은 자리만 잡아 둔 글자 캐릭터.
      Text(entry.resting ? "(-_-) zZ" : "(`_´)ノ")
        .font(.system(size: 26, weight: .bold))
        .foregroundStyle(.white)
      bubble("Lv.\(entry.level)  체력 \(entry.hp)/\(entry.maxHp)  \(entry.coins)원")
      if #available(iOS 17, *) {
        HStack(spacing: 6) {
          chip("보상 +\(entry.pending)", action: "collect")
          chip("음료수", action: "drink")
        }
      }
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
    .widgetURL(URL(string: "wzmz://open"))
    .heroBackground(entry.backgroundPath)
  }

  private func bubble(_ text: String) -> some View {
    Text(text)
      .font(.system(size: 11))
      .foregroundStyle(.white)
      .lineLimit(1)
      .padding(.horizontal, 8).padding(.vertical, 3)
      .background(Color.black.opacity(0.6), in: RoundedRectangle(cornerRadius: 8))
  }

  @available(iOS 17, *)
  private func chip(_ label: String, action: String) -> some View {
    Button(
      intent: BackgroundIntent(url: URL(string: "wzmz://\(action)"), appGroup: appGroupId)
    ) {
      Text(label).font(.system(size: 12, weight: .bold)).foregroundStyle(.white)
        .padding(.horizontal, 10).padding(.vertical, 5)
        .background(Color(red: 0.88, green: 0.29, blue: 0.18).opacity(0.85),
                    in: RoundedRectangle(cornerRadius: 12))
    }
    .buttonStyle(.plain)
  }
}

extension View {
  /// 잘라 둔 배경화면 조각이 있으면 그걸 배경으로, 없으면 투명(clear)으로 둔다.
  @ViewBuilder
  func heroBackground(_ path: String?) -> some View {
    if #available(iOS 17, *) {
      containerBackground(for: .widget) {
        if let path, let image = UIImage(contentsOfFile: path) {
          Image(uiImage: image).resizable().scaledToFill()
        } else {
          Color.clear
        }
      }
    } else {
      self
    }
  }
}

@main
struct HeroWidget: Widget {
  let kind = "HeroWidget"

  var body: some WidgetConfiguration {
    StaticConfiguration(kind: kind, provider: HeroProvider()) { entry in
      HeroWidgetView(entry: entry)
    }
    .configurationDisplayName("위젯용사")
    .description("배경화면 위에서 용사가 동네를 지킨다")
    .supportedFamilies([.systemSmall, .systemMedium])
    .contentMarginsDisabled()
  }
}
