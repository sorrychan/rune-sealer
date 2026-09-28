"""V2 손 판 (1단계 규칙 확인용, I·II 개념). 6단계에서 Dart 도입 판으로 다시 쓴다.

표기: 룬 = 이름 → (x, y, 종류[, 고리]). 종류 S 기원, K 핵, s 봉인, c 통로, X 저주, H 방패 저주.
선: 'a-b' 보통, 'a>b' 흐르는 선(a→b), 'a~b' 붉은 선. 점선 자리: 'a:b'.
intro=True 는 해방만 가르치는 판(무준비로 풀리는 것이 정답)이라 관문 검사에서 뺀다.
"""
from rs2 import Node, Edge, Level, SEAL, SOURCE, CORE, CONDUIT, CURSE, SHIELD, DEFLECT

TYPES = {'S': SOURCE, 'K': CORE, 's': SEAL, 'c': CONDUIT, 'X': CURSE, 'H': SHIELD, 'D': DEFLECT}


def make(name, runes, lines, slots=(), need=1, intro=False, note='', lesson=None):
    """lesson: 캠페인 도입 판으로 쓸 때의 개념 id (None이면 규칙 확인용으로만 남긴다)."""
    names = list(runes)
    idx = {k: i for i, k in enumerate(names)}
    nodes = []
    for k in names:
        x, y, t, *hp = runes[k]
        nodes.append(Node(x, y, TYPES[t], hp[0] if hp else 1))
    edges = []
    for ln in lines:
        for sep, kw in (('>', dict(directed=True)), ('~', dict(cursed=True)), ('-', {})):
            if sep in ln:
                a, b = ln.split(sep)
                edges.append(Edge(idx[a], idx[b], **kw))
                break
    sl = [(idx[a], idx[b]) for a, b in (s.split(':') for s in slots)]
    src = [i for i, o in enumerate(nodes) if o.type == SOURCE]
    core = next(i for i, o in enumerate(nodes) if o.type == CORE)
    lv = Level(nodes, edges, sl, src, core, need, name=name)
    lv.names, lv.intro, lv.note, lv.lesson = names, intro, note, lesson
    return lv


HAND = [
    # ── I: 해방 → 핵 → 봉인 룬은 중계점 ──
    make('해방', {'S': (.2, .5, 'S'), 'a': (.5, .5, 's'), 'K': (.8, .5, 'K')},
         ['S-a', 'a-K'], need=1, intro=True, note='길게 누르면 봉인 룬을 거쳐 핵까지 흐른다', lesson='release'),
    make('두 갈래', {'S': (.15, .5, 'S'), 'a': (.45, .28, 's'), 'b': (.45, .72, 's'), 'K': (.8, .5, 'K')},
         ['S-a', 'S-b', 'a-K', 'b-K'], need=2, intro=True, note='핵은 두 번 받아야 찬다. 갈래가 둘'),
    # ── 끊기 (V2에서는 저주가 있어야 끊을 이유가 생긴다 — 보고서 참고) ──
    make('샘 막기', {'S': (.15, .5, 'S'), 'a': (.45, .28, 's'), 'b': (.45, .62, 's'), 'K': (.8, .45, 'K'), 'X': (.45, .88, 'X')},
         ['S-a', 'S-b', 'a-K', 'b-K', 'b-X'], need=2, note='저주로 가는 선 하나를 끊는다. 먹이 선(S-b)을 끊으면 핵이 덜 찬다', lesson='cut'),
    make('두 샘', {'S': (.15, .5, 'S'), 'a': (.45, .3, 's'), 'b': (.45, .7, 's'), 'K': (.8, .5, 'K'), 'X': (.45, .1, 'X'), 'Y': (.45, .9, 'X')},
         ['S-a', 'S-b', 'a-K', 'b-K', 'a-X', 'b-Y'], need=2, note='저주가 둘. 둘 다 막아야 핵이 찬다', lesson='cut'),
    make('병목', {'S': (.15, .45, 'S'), 'a': (.45, .22, 's'), 'b': (.5, .6, 's'), 'K': (.82, .42, 'K'),
                'c': (.62, .8, 's'), 'd': (.84, .7, 's'), 'e': (.42, .86, 's'), 'X': (.76, .9, 'X')},
         ['S-a', 'S-b', 'a-K', 'b-K', 'b-c', 'c-d', 'c-e', 'd-X', 'e-X'], need=2,
         note='저주에 닿는 선은 둘인데 끊기는 하나. 저주 쪽 주머니의 입구를 끊는다', lesson='cut'),
    # ── II: 저주 → 통로 → 잇기 ──
    make('통로', {'S': (.15, .5, 'S'), 'p': (.38, .5, 'c'), 'a': (.62, .28, 's'), 'b': (.62, .72, 's'), 'K': (.86, .5, 'K'), 'X': (.38, .84, 'X')},
         ['S-p', 'p-a', 'p-b', 'a-K', 'b-K', 'p-X'], need=2, note='통로는 깨지지 않고 한 번 전달한다', lesson='conduit'),
    make('잇기', {'S': (.15, .5, 'S'), 'a': (.45, .3, 's'), 'd': (.45, .72, 's'), 'K': (.8, .5, 'K')},
         ['S-a', 'a-K', 'd-K'], slots=['a:d'], need=2, note='끊긴 쪽을 점선으로 잇는다', lesson='link'),
    make('고리 관문', {'S': (.15, .5, 'S'), 'a': (.42, .28, 's'), 'b': (.42, .72, 's'), 'g': (.62, .55, 's', 2), 'K': (.85, .35, 'K'),
                    'X': (.42, .92, 'X')},
         ['S-a', 'S-b', 'a-K', 'a-g', 'b-g', 'g-K', 'b-X'], need=2,
         note='고리 룬은 두 갈래에서 받아야 열린다. 먹이 선(S-b)을 끊으면 관문이 안 열린다', lesson='ring'),
    make('흐르는 선', {'S': (.15, .5, 'S'), 'a': (.45, .3, 's'), 'b': (.45, .7, 's'), 'K': (.8, .5, 'K'),
                    'X': (.45, .1, 'X'), 'Y': (.45, .9, 'X')},
         ['S-a', 'S-b', 'a-K', 'b-K', 'a>X', 'Y>b'], need=2, note='저주에서 나오는 화살표는 힘을 나르지 않는다. 끊을 곳은 하나', lesson='dir'),
    make('우회로', {'S': (.12, .5, 'S'), 'a': (.35, .25, 's'), 'b': (.35, .75, 's'), 'c': (.6, .2, 's'), 'd': (.6, .8, 'c'),
                  'K': (.85, .5, 'K'), 'e': (.6, .5, 's'), 'X': (.18, .88, 'X')},
         ['S-a', 'S-b', 'a-c', 'c-K', 'b-X', 'b-d', 'd-K', 'e-K'], slots=['a:e', 'b:e'], need=3,
         note='핵의 세 이웃을 모두 살려야 한다. 저주 쪽 갈래(b)를 살리려면 저주 선을 끊고, e는 잇는다', lesson='link'),
    # 대칭 판: 저주 주머니마다 입구 하나(a-c)와 저주 선 셋. 주머니 안의 핵 이웃 e를 살리려면 3번 끊어야 하고,
    # 입구를 끊고(1) 떠 있는 h를 이으면(1) 2번이면 된다. 먹이 선(S-a)을 끊으면 고리 관문 g가 안 열린다.
    make('두 저주', {'S': (.5, .12, 'S'), 'a': (.3, .3, 's'), 'b': (.7, .3, 's'), 'g': (.5, .5, 's', 2), 'K': (.5, .85, 'K'),
                   'c': (.18, .42, 'c'), 'm': (.08, .62, 's'), 'e': (.33, .68, 's'), 'X': (.2, .85, 'X'), 'h': (.3, .5, 's'),
                   'd': (.82, .42, 'c'), 'n': (.92, .62, 's'), 'f': (.67, .68, 's'), 'Y': (.8, .85, 'X'), 'i': (.7, .5, 's')},
         ['S-a', 'S-b', 'a-g', 'b-g', 'g-K', 'a-c', 'c-e', 'c-m', 'm-X', 'e-X', 'c-X', 'e-K', 'h-K',
          'b-d', 'd-f', 'd-n', 'n-Y', 'f-Y', 'd-Y', 'f-K', 'i-K'],
         slots=['a:h', 'b:i'], need=3, note='저주 주머니 입구를 끊고 점선으로 핵 이웃을 살린다'),
    # 굴절 시연(해방만): 가까운 굴절 룬이 튕긴 보라 힘이 막 깨진 a를 다시 봉인하고, 멀리 돌아온 금색 힘이 a를 다시 깨 핵이 두 번 받는다.
    # 굴절 룬이 없으면 핵은 한 번만 받는다 (test/v2/solver_test.dart 와 같은 판).
    make('다시 봉인', {'S': (.1, .5, 'S'), 'a': (.3, .5, 's'), 'K': (.9, .5, 'K'), 'd': (.2, .6, 'D'), 'b': (.1, .95, 's')},
         ['S-a', 'a-K', 'S-d', 'd-a', 'S-b', 'b-a'], need=2, intro=True, note='굴절 룬이 깨진 룬을 다시 봉인해 한 번 더 전달하게 한다', lesson='deflect'),
]
