import 'dart:convert';
import 'dart:math';

/// 위젯용사 게임 상태.
///
/// 위젯은 실시간으로 움직이지 않으므로, 게임 시간은 "마지막으로 계산한 뒤
/// 얼마나 지났는가"로 진행한다. [advance]가 지난 시간만큼 조우(싸움)를 몰아서
/// 처리한다.
class HeroState {
  /// 한 번의 조우에 걸리는 시간.
  static const encounterInterval = Duration(minutes: 10);

  /// 한 번에 몰아서 처리하는 최대 조우 수 (6시간 분량).
  static const maxEncountersPerAdvance = 36;

  /// 음료수 한 캔 가격과 회복량.
  static const drinkCost = 10;
  static const drinkHeal = 50;

  const HeroState({
    required this.level,
    required this.exp,
    required this.hp,
    required this.coins,
    required this.pendingCoins,
    required this.wins,
    required this.losses,
    required this.updatedAt,
    required this.lastEvent,
  });

  factory HeroState.initial(DateTime now) => HeroState(
    level: 1,
    exp: 0,
    hp: maxHpFor(1),
    coins: 0,
    pendingCoins: 0,
    wins: 0,
    losses: 0,
    updatedAt: now,
    lastEvent: '용사가 동네 순찰을 시작했다.',
  );

  final int level;
  final int exp;
  final int hp;

  /// 지갑에 있는 돈.
  final int coins;

  /// 싸움에서 얻었지만 아직 "보상 받기"를 누르지 않은 돈.
  final int pendingCoins;
  final int wins;
  final int losses;

  /// 마지막으로 [advance]가 계산을 끝낸 시각.
  final DateTime updatedAt;

  /// 위젯에 한 줄로 보여 줄 최근 사건.
  final String lastEvent;

  static int maxHpFor(int level) => 80 + level * 20;
  static int expToNext(int level) => 30 + level * 20;

  int get maxHp => maxHpFor(level);
  bool get isResting => hp <= 0;

  /// 지난 시간만큼 조우를 처리한다. [random]을 넘기면 결과를 고정할 수 있다.
  HeroState advance(DateTime now, {Random? random}) {
    final elapsed = now.difference(updatedAt);
    if (elapsed < encounterInterval) return this;

    final count = min(
      elapsed.inMinutes ~/ encounterInterval.inMinutes,
      maxEncountersPerAdvance,
    );
    final rng = random ?? Random(updatedAt.millisecondsSinceEpoch);

    var s = this;
    for (var i = 0; i < count; i++) {
      s = s._encounter(rng);
    }
    // 처리하지 못한 자투리 시간은 다음 계산으로 넘긴다.
    final consumed = encounterInterval * count;
    final nextUpdatedAt =
        elapsed.inMinutes ~/ encounterInterval.inMinutes >
            maxEncountersPerAdvance
        ? now
        : updatedAt.add(consumed);
    return s.copyWith(updatedAt: nextUpdatedAt);
  }

  HeroState _encounter(Random rng) {
    if (isResting) {
      final healed = min(maxHp, hp + 30);
      return copyWith(
        hp: healed,
        lastEvent: healed >= maxHp ? '푹 쉬고 다시 순찰에 나섰다.' : '편의점 앞에서 쉬는 중...',
      );
    }

    // 레벨이 오를수록 이길 확률이 오른다 (최대 90%).
    final winChance = min(0.9, 0.55 + level * 0.03);
    if (rng.nextDouble() < winChance) {
      final reward = 5 + level * 2 + rng.nextInt(5);
      var nextExp = exp + 12;
      var nextLevel = level;
      var event = '시비 걸던 녀석을 혼내 줬다! +$reward원';
      if (nextExp >= expToNext(level)) {
        nextExp -= expToNext(level);
        nextLevel += 1;
        event = '레벨 업! Lv.$nextLevel';
      }
      return copyWith(
        level: nextLevel,
        exp: nextExp,
        hp: max(0, hp - (8 + rng.nextInt(8))),
        pendingCoins: pendingCoins + reward,
        wins: wins + 1,
        lastEvent: event,
      );
    }

    final nextHp = max(0, hp - (20 + rng.nextInt(15)));
    return copyWith(
      hp: nextHp,
      losses: losses + 1,
      lastEvent: nextHp <= 0 ? '한 대 크게 맞고 뻗었다...' : '얻어맞고 도망쳤다.',
    );
  }

  /// 쌓인 보상을 지갑으로 옮긴다.
  HeroState collect() {
    if (pendingCoins == 0) return this;
    return copyWith(
      coins: coins + pendingCoins,
      pendingCoins: 0,
      lastEvent: '$pendingCoins원을 챙겼다.',
    );
  }

  /// 돈을 내고 음료수를 마셔 체력을 회복한다.
  HeroState drink() {
    if (coins < drinkCost) {
      return copyWith(lastEvent: '음료수 살 돈이 없다.');
    }
    if (hp >= maxHp) {
      return copyWith(lastEvent: '이미 쌩쌩하다.');
    }
    return copyWith(
      coins: coins - drinkCost,
      hp: min(maxHp, hp + drinkHeal),
      lastEvent: '음료수를 마시고 기운을 차렸다.',
    );
  }

  HeroState copyWith({
    int? level,
    int? exp,
    int? hp,
    int? coins,
    int? pendingCoins,
    int? wins,
    int? losses,
    DateTime? updatedAt,
    String? lastEvent,
  }) => HeroState(
    level: level ?? this.level,
    exp: exp ?? this.exp,
    hp: hp ?? this.hp,
    coins: coins ?? this.coins,
    pendingCoins: pendingCoins ?? this.pendingCoins,
    wins: wins ?? this.wins,
    losses: losses ?? this.losses,
    updatedAt: updatedAt ?? this.updatedAt,
    lastEvent: lastEvent ?? this.lastEvent,
  );

  Map<String, Object> toJson() => {
    'level': level,
    'exp': exp,
    'hp': hp,
    'coins': coins,
    'pendingCoins': pendingCoins,
    'wins': wins,
    'losses': losses,
    'updatedAt': updatedAt.millisecondsSinceEpoch,
    'lastEvent': lastEvent,
  };

  factory HeroState.fromJson(Map<String, dynamic> json) => HeroState(
    level: json['level'] as int,
    exp: json['exp'] as int,
    hp: json['hp'] as int,
    coins: json['coins'] as int,
    pendingCoins: json['pendingCoins'] as int,
    wins: json['wins'] as int,
    losses: json['losses'] as int,
    updatedAt: DateTime.fromMillisecondsSinceEpoch(json['updatedAt'] as int),
    lastEvent: json['lastEvent'] as String,
  );

  String encode() => jsonEncode(toJson());

  static HeroState? tryDecode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      return HeroState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }
}
