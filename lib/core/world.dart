/// 규칙 엔진. 게임 화면과 솔버가 같은 코드를 쓰므로 "보이는 결과 = 검증된 결과"가 보장된다.
///
/// 시간 단위는 정규화 거리(선 길이)와 같다. 힘은 단위 시간당 정규화 거리 1을 이동한다.
library;

import 'dart:math' as math;

import 'level.dart';

/// 힘 하나가 선 위를 이동하는 이벤트.
class EnergyEvent {
  final double t; // 도착 시각
  final double start; // 출발 시각
  final int from, to; // 노드
  final int edge; // 선 인덱스
  final bool curse; // 굴절된 보라색 힘인가
  final int seq; // 동시 도착 시 순서 고정용

  const EnergyEvent({
    required this.t,
    required this.start,
    required this.from,
    required this.to,
    required this.edge,
    required this.curse,
    required this.seq,
  });
}

/// 화면 연출 훅. 솔버는 null을 넘긴다.
abstract class WorldFx {
  void onBreak(int i);
  void onRing(int i);
  void onReseal(int i);
  void onAbsorb(int i);
  void onDeflect(int i);

  /// 보호막 껍데기가 힘을 한 번 흡수했다.
  void onShellAbsorb(int i);

  /// i가 -1이면 룬과 무관한 실패(탭 소진 등).
  void onFail(int i);
}

class World {
  final Level level;
  final WorldFx? fx;

  late final List<int> hp;
  late final List<bool> broken;

  /// shield: 남은 방패 수 / deflect: 남은 굴절 횟수 / 그 외 0
  late final List<int> sh;
  late final List<bool> cut;

  /// 룬마다 씌워진 보호막 껍데기 수. 한 겹이 (보라색이 아닌) 힘을 한 번 흡수한다.
  late final List<int> shell;
  late final List<double> len;
  late final List<List<int>> inc;

  final List<EnergyEvent> queue = [];
  int _seq = 0;
  double now = 0;
  bool failed = false;

  World(this.level, [this.fx]) {
    final n = level.nodes;
    hp = n.map((o) => o.hp).toList();
    broken = List<bool>.filled(n.length, false);
    sh = n
        .map((o) => o.type == RuneType.shield
            ? o.shield
            : o.type == RuneType.deflect
                ? 1
                : 0)
        .toList();
    cut = List<bool>.filled(level.edges.length, false);
    shell = List<int>.filled(n.length, 0);
    len = level.edges
        .map((ed) => _dist(n[ed.a], n[ed.b]))
        .toList(growable: false);
    inc = List.generate(n.length, (_) => <int>[]);
    for (var k = 0; k < level.edges.length; k++) {
      inc[level.edges[k].a].add(k);
      inc[level.edges[k].b].add(k);
    }
  }

  /// 지금 상태를 그대로 복사한 조용한(연출 없는) 세계. 이동 중인 힘은 복사하지 않으므로
  /// 힘이 모두 멎은 뒤([queue]가 빈 상태)에만 의미가 있다. 힌트·솔버가 "여기서부터" 풀어 볼 때 쓴다.
  World copyQuiet() {
    final w = World(level);
    for (var i = 0; i < hp.length; i++) {
      w.hp[i] = hp[i];
      w.broken[i] = broken[i];
      w.sh[i] = sh[i];
      w.shell[i] = shell[i];
    }
    for (var k = 0; k < cut.length; k++) {
      w.cut[k] = cut[k];
    }
    return w;
  }

  static double _dist(RuneNode a, RuneNode b) {
    final dx = a.x - b.x, dy = a.y - b.y;
    return math.sqrt(dx * dx + dy * dy);
  }

  void _emitFrom(int i, bool curse, int exceptEdge) {
    for (final k in inc[i]) {
      if (cut[k] || k == exceptEdge) continue;
      final ed = level.edges[k];
      if (ed.directed && ed.a != i) continue; // 한 방향 선: 역류 불가
      final to = ed.other(i);
      final toNode = level.nodes[to];
      if (!curse && toNode.isSeal && broken[to]) continue;
      if (curse && !toNode.isSeal) continue; // 굴절 힘은 봉인 룬에만 작용
      if (toNode.isWarden) continue; // 수호 룬은 힘을 받지 않는다
      queue.add(EnergyEvent(
        t: now + len[k],
        start: now,
        from: i,
        to: to,
        edge: k,
        curse: curse,
        seq: _seq++,
      ));
    }
  }

  void _hit(int i, bool curse, int viaEdge) {
    final node = level.nodes[i];
    if (node.isWarden) return;
    if (!curse && shell[i] > 0) {
      shell[i]--;
      fx?.onShellAbsorb(i);
      return;
    }
    switch (node.type) {
      case RuneType.seal:
        if (curse) {
          if (broken[i]) {
            broken[i] = false;
            hp[i] = 1;
          } else {
            hp[i] = hp[i] + 1 > 4 ? 4 : hp[i] + 1;
          }
          fx?.onReseal(i);
          return;
        }
        if (broken[i]) return;
        hp[i]--;
        if (hp[i] <= 0) {
          broken[i] = true;
          fx?.onBreak(i);
          _emitFrom(i, false, -1);
        } else {
          fx?.onRing(i);
        }
      case RuneType.curse:
        if (!curse) _fail(i);
      case RuneType.shield:
        if (curse) return;
        if (sh[i] > 0) {
          sh[i]--;
          fx?.onAbsorb(i);
        } else {
          _fail(i);
        }
      case RuneType.deflect:
        if (curse || sh[i] <= 0) return;
        sh[i]--;
        fx?.onDeflect(i);
        _emitFrom(i, true, viaEdge);
      case RuneType.warden:
        break;
    }
  }

  void _fail(int i) {
    failed = true;
    queue.clear();
    fx?.onFail(i);
  }

  /// 룬을 직접 누른다. 탭이 소모됐으면 true.
  bool tap(int i) {
    final node = level.nodes[i];
    if (node.isCurseLike) {
      _fail(i);
      return true;
    }
    if (node.type == RuneType.deflect || node.isWarden || broken[i]) return false;
    _hit(i, false, -1);
    return true;
  }

  /// 룬 i에 보호막 껍데기를 한 겹 씌운다. 씌울 수 없는 곳이면 false.
  bool addShell(int i) {
    final node = level.nodes[i];
    if (node.isWarden || (node.isSeal && broken[i]) || shell[i] >= 3) return false;
    shell[i]++;
    return true;
  }

  void cutEdge(int k) {
    cut[k] = true;
    queue.removeWhere((ev) => ev.edge == k);
  }

  /// [until] 시각까지의 이벤트를 순서대로 처리한다. double.infinity면 전부.
  void step(double until) {
    var guard = 0;
    while (!failed) {
      if (++guard > 5000) {
        _fail(-1);
        break;
      }
      var m = -1;
      for (var j = 0; j < queue.length; j++) {
        final ev = queue[j];
        if (ev.t > until) continue;
        if (m < 0 ||
            ev.t < queue[m].t ||
            (ev.t == queue[m].t && ev.seq < queue[m].seq)) {
          m = j;
        }
      }
      if (m < 0) break;
      final ev = queue.removeAt(m);
      now = ev.t;
      _hit(ev.to, ev.curse, ev.edge);
    }
    if (until.isFinite && until > now) now = until;
  }

  bool get solved {
    if (failed || queue.isNotEmpty) return false;
    for (var i = 0; i < level.nodes.length; i++) {
      if (level.nodes[i].isSeal && !broken[i]) return false;
    }
    return true;
  }
}
