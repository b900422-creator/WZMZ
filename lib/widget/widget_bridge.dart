import 'package:flutter/widgets.dart';
import 'package:home_widget/home_widget.dart';

import '../game/hero_state.dart';

/// 앱, Android 위젯, iOS 위젯이 함께 쓰는 저장소와 이름.
class WidgetBridge {
  /// iOS 앱과 위젯 확장이 데이터를 나눠 쓰는 App Group. Xcode에서 같은 값으로 켜야 한다.
  static const appGroupId = 'group.com.wzmz.wzmz';
  static const iOSWidgetName = 'HeroWidget';
  static const androidWidgetName = 'com.wzmz.wzmz.widget.HeroWidgetReceiver';

  /// 위젯 버튼이 보내는 주소.
  static const scheme = 'wzmz';
  static const actionCollect = 'collect';
  static const actionDrink = 'drink';
  static const actionRefresh = 'refresh';

  static const _stateKey = 'hero_state';

  static Future<void> init() async {
    await HomeWidget.setAppGroupId(appGroupId);
    await HomeWidget.registerInteractivityCallback(interactivityCallback);
  }

  static Future<HeroState> load(DateTime now) async {
    final raw = await HomeWidget.getWidgetData<String>(_stateKey);
    return HeroState.tryDecode(raw) ?? HeroState.initial(now);
  }

  /// 상태를 저장하고 위젯을 다시 그리게 한다.
  ///
  /// 위젯(네이티브)은 계산을 하지 않고 아래 평평한 값만 읽어서 그린다.
  static Future<void> save(HeroState s) async {
    await Future.wait([
      HomeWidget.saveWidgetData<String>(_stateKey, s.encode()),
      HomeWidget.saveWidgetData<int>('hero_level', s.level),
      HomeWidget.saveWidgetData<int>('hero_hp', s.hp),
      HomeWidget.saveWidgetData<int>('hero_max_hp', s.maxHp),
      HomeWidget.saveWidgetData<int>('hero_coins', s.coins),
      HomeWidget.saveWidgetData<int>('hero_pending', s.pendingCoins),
      HomeWidget.saveWidgetData<bool>('hero_resting', s.isResting),
      HomeWidget.saveWidgetData<String>('hero_event', s.lastEvent),
    ]);
    await HomeWidget.updateWidget(
      iOSName: iOSWidgetName,
      qualifiedAndroidName: androidWidgetName,
    );
  }

  /// 지난 시간을 반영한 뒤 [action]을 적용하고 저장한다.
  static Future<HeroState> apply(String? action) async {
    final now = DateTime.now();
    var s = (await load(now)).advance(now);
    switch (action) {
      case actionCollect:
        s = s.collect();
      case actionDrink:
        s = s.drink();
    }
    await save(s);
    return s;
  }
}

/// 앱이 꺼져 있어도 위젯 버튼을 누르면 백그라운드에서 호출된다.
@pragma('vm:entry-point')
Future<void> interactivityCallback(Uri? uri) async {
  WidgetsFlutterBinding.ensureInitialized();
  await HomeWidget.setAppGroupId(WidgetBridge.appGroupId);
  if (uri?.scheme != WidgetBridge.scheme) return;
  await WidgetBridge.apply(uri!.host);
}
