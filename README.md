# 위젯용사 (WZMZ)

홈 화면 위젯에서 즐기는 방치형 게임입니다. 배경 그림 없이 위젯을 투명하게 두어, 사용자의 배경화면 위에 용사만 서 있는 데스크톱 마스코트 같은 느낌을 냅니다. 판타지가 아닌 현실 동네가 무대이고, 머리가 큰 2~3등신 도트 캐릭터로 80~90년대 일본 액션 게임의 분위기를 냅니다. 캐릭터와 그림은 모두 새로 만듭니다.

## 게임 루프

- 용사는 10분마다 동네에서 시비 거는 상대와 한 번 싸웁니다. 위젯은 실시간으로 움직이지 않으므로, 앱이나 위젯 버튼이 실행될 때 지난 시간만큼 몰아서 계산합니다 (최대 6시간 분량).
- 이기면 돈과 경험치를 얻고, 지면 체력이 깎입니다. 체력이 0이 되면 쉬면서 회복합니다.
- 위젯 버튼은 두 개입니다. **보상 받기**는 쌓인 돈을 지갑으로 옮기고, **음료수**는 10원을 내고 체력을 50 회복합니다.

## 구조

| 위치 | 내용 |
| --- | --- |
| `lib/game/hero_state.dart` | 게임 상태와 규칙. 순수 Dart라 테스트하기 쉽습니다 |
| `lib/widget/widget_bridge.dart` | 상태 저장, 위젯 갱신, 위젯 버튼 콜백 ([home_widget](https://pub.dev/packages/home_widget)) |
| `lib/main.dart` | 앱 화면 |
| `android/app/src/main/kotlin/com/wzmz/wzmz/widget/HeroWidget.kt` | Android 위젯 (Jetpack Glance), 투명 배경 |
| `ios/HeroWidget/HeroWidget.swift` | iOS 위젯 (WidgetKit) |
| `ios/Runner/BackgroundIntent.swift` | iOS 17 위젯 버튼용 App Intent |

계산은 Dart에서만 합니다. 네이티브 위젯은 Dart가 저장한 값(`hero_level`, `hero_hp` 등)을 읽어서 그리기만 하고, 버튼은 `wzmz://collect`, `wzmz://drink` 주소로 Dart 백그라운드 콜백을 부릅니다.

## 실행

```sh
flutter pub get
flutter test
flutter run
```

Android는 앱을 한 번 실행한 뒤 홈 화면을 길게 눌러 "위젯용사" 위젯을 추가하면 됩니다.

## iOS 위젯 설정 (Xcode에서 한 번)

위젯 확장 타깃은 Xcode에서만 만들 수 있어서, 소스 파일만 저장소에 있고 타깃은 아직 없습니다.

1. `ios/Runner.xcworkspace`를 Xcode로 엽니다.
2. File > New > Target > Widget Extension을 고르고 이름을 `HeroWidget`으로 합니다. Live Activity와 Configuration Intent는 끕니다.
3. Xcode가 만든 기본 Swift 파일을 지우고, `ios/HeroWidget/HeroWidget.swift`를 HeroWidget 타깃에 추가합니다.
4. `ios/Runner/BackgroundIntent.swift`의 Target Membership에서 Runner와 HeroWidget을 모두 체크합니다.
5. Runner와 HeroWidget 두 타깃 모두 Signing & Capabilities에서 App Groups를 켜고 `group.com.wzmz.wzmz`를 추가합니다. 저장소의 `Runner.entitlements`, `HeroWidget.entitlements`를 그대로 써도 됩니다.
6. HeroWidget 타깃의 Frameworks에 `home_widget` 패키지를 추가합니다.
7. HeroWidget 타깃의 최소 iOS 버전을 17.0으로 맞춥니다 (버튼은 iOS 17부터 동작).

## 투명 배경

- Android: 위젯이 배경을 그리지 않아서 배경화면이 그대로 보입니다.
- iOS: 위젯을 진짜 투명하게 만드는 공식 방법이 없습니다. 앱에서 사용자의 빈 홈 화면 스크린샷을 받아 위젯 자리만큼 잘라 `hero_bg_path`에 저장하면, 위젯이 그 그림을 배경으로 깔아 투명해 보이게 합니다. 이 자르기 화면은 아직 만들지 않았습니다.

## 다음 작업

- 도트 스프라이트 (지금은 글자로 자리만 잡아 둠)
- iOS 배경화면 자르기 화면
- 장비, 성장 같은 앱 안의 깊은 관리
