import 'package:material_ui/material_ui.dart';

import 'game/hero_state.dart';
import 'widget/widget_bridge.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await WidgetBridge.init();
  runApp(const WzmzApp());
}

class WzmzApp extends StatelessWidget {
  const WzmzApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '위젯용사',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFE04A2F)),
      ),
      home: const HeroScreen(),
    );
  }
}

/// 앱 화면. 깊은 관리(장비, 성장)는 나중에 여기에 붙인다.
class HeroScreen extends StatefulWidget {
  const HeroScreen({super.key});

  @override
  State<HeroScreen> createState() => _HeroScreenState();
}

class _HeroScreenState extends State<HeroScreen> with WidgetsBindingObserver {
  HeroState? _state;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _run(WidgetBridge.actionRefresh);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // 위젯에서 바뀐 값을 앱으로 돌아올 때 다시 읽는다.
    if (state == AppLifecycleState.resumed) _run(WidgetBridge.actionRefresh);
  }

  Future<void> _run(String action) async {
    final s = await WidgetBridge.apply(action);
    if (mounted) setState(() => _state = s);
  }

  @override
  Widget build(BuildContext context) {
    final s = _state;
    return Scaffold(
      appBar: AppBar(title: const Text('위젯용사')),
      body: s == null
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Lv.${s.level}',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(value: s.hp / s.maxHp),
                  Text('체력 ${s.hp} / ${s.maxHp}'),
                  const SizedBox(height: 16),
                  Text('지갑 ${s.coins}원 · 받을 보상 ${s.pendingCoins}원'),
                  Text('전적 ${s.wins}승 ${s.losses}패'),
                  const SizedBox(height: 16),
                  Text(s.lastEvent),
                  const Spacer(),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          onPressed: () => _run(WidgetBridge.actionCollect),
                          child: const Text('보상 받기'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _run(WidgetBridge.actionDrink),
                          child: Text('음료수 (${HeroState.drinkCost}원)'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}
