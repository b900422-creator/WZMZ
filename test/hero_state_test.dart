import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:wzmz/game/hero_state.dart';

void main() {
  final t0 = DateTime(2026, 12, 9, 9);

  test('10분이 안 지나면 아무 일도 없다', () {
    final s = HeroState.initial(t0);
    expect(s.advance(t0.add(const Duration(minutes: 9))), same(s));
  });

  test('지난 시간만큼 조우를 처리하고 자투리 시간은 남긴다', () {
    final s = HeroState.initial(t0)
        .advance(t0.add(const Duration(minutes: 35)), random: Random(1));
    expect(s.wins + s.losses, 3);
    expect(s.updatedAt, t0.add(const Duration(minutes: 30)));
  });

  test('오래 방치해도 최대 조우 수까지만 처리한다', () {
    final now = t0.add(const Duration(days: 3));
    final s = HeroState.initial(t0).advance(now, random: Random(2));
    expect(s.updatedAt, now);
    expect(
      s.wins + s.losses,
      lessThanOrEqualTo(HeroState.maxEncountersPerAdvance),
    );
  });

  test('보상 받기는 쌓인 돈을 지갑으로 옮긴다', () {
    final s = HeroState.initial(t0).copyWith(pendingCoins: 42).collect();
    expect(s.coins, 42);
    expect(s.pendingCoins, 0);
  });

  test('음료수는 돈을 내고 체력을 회복한다', () {
    final s = HeroState.initial(t0).copyWith(hp: 10, coins: 15).drink();
    expect(s.coins, 5);
    expect(s.hp, 60);
  });

  test('돈이 없으면 음료수를 못 산다', () {
    final s = HeroState.initial(t0).copyWith(hp: 10, coins: 0).drink();
    expect(s.hp, 10);
  });

  test('JSON으로 저장하고 다시 읽어도 같다', () {
    final s = HeroState.initial(t0).copyWith(coins: 7, wins: 3);
    final back = HeroState.tryDecode(s.encode())!;
    expect(back.toJson(), s.toJson());
  });
}
