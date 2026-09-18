// rune_seal 솔버의 C 포트 (레벨 굽기용). lib/core/world.dart + solver.dart 와 같은 규칙·같은 탐색 순서.
// 빌드: gcc -O2 -o solver solver.c -lm   (주의: -ffast-math 금지. 동시 도착 순서가 부동소수 비교에 달려 있다)
// 입력(stdin): N E maxTaps maxCuts maxShells budget / 노드 N줄 "x y type hp shield" / 선 E줄 "a b directed"
//   type: 0 seal, 1 curse, 2 shield, 3 deflect, 4 warden
// 출력: "NONE" 또는 "OK taps cuts shells used ok total | cutSet | tapOrder | shellSet"
//   ok/total = 찾은 준비 동작(끊기·보호막)에서 성공하는 탭 조합 수 / 전체 탭 조합 수 (풀이 밀도)
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define MAXN 40
#define MAXE 120
#define MAXQ 8192
enum { SEAL, CURSE, SHIELD, DEFLECT, WARDEN, PURIFIER };
#define INERT(t) ((t) == WARDEN || (t) == PURIFIER)

static int N, E, maxTaps, maxCuts, maxShells;
static long budget, used;
static double nx[MAXN], ny[MAXN], elen[MAXE];
static int ntype[MAXN], nhp[MAXN], nsh[MAXN];
static int ea[MAXE], eb[MAXE], edir[MAXE], ecursed[MAXE];
static int npath[MAXN], path[MAXN][8];
static int inc[MAXN][MAXE], incn[MAXN];

typedef struct { double t; int to, edge, curse, seq, walker; } Ev;
static int hp[MAXN], broken[MAXN], sh[MAXN], shell[MAXN], cut[MAXE];
static int cursed[MAXE], purified[MAXN], walk_target[MAXN], explode_at[MAXN], spent[MAXN];
static Ev q[MAXQ];
static int qn, seqc, failed;
static double now;

static void reset(void) {
  for (int i = 0; i < N; i++) {
    hp[i] = nhp[i]; broken[i] = 0; shell[i] = 0;
    sh[i] = ntype[i] == SHIELD ? nsh[i] : (ntype[i] == DEFLECT ? 1 : 0);
    purified[i] = 0; walk_target[i] = -1; explode_at[i] = -1; spent[i] = 0;
  }
  memset(cut, 0, sizeof(int) * E);
  for (int k = 0; k < E; k++) cursed[k] = ecursed[k];
  qn = 0; seqc = 0; failed = 0; now = 0;
}
static void do_fail(void) { failed = 1; qn = 0; }
static int type_of(int i) { return purified[i] ? SEAL : ntype[i]; }
static int curse_like_at(int i) { int t = type_of(i); return t == CURSE || t == SHIELD; }
static int edge_between(int a, int b) {
  for (int j = 0; j < incn[a]; j++) { int k = inc[a][j]; if (ea[k] == b || eb[k] == b) return k; }
  return -1;
}
static void emit_from(int i, int curse, int except) {
  for (int j = 0; j < incn[i]; j++) {
    int k = inc[i][j];
    if (cut[k] || k == except) continue;
    if (edir[k] && ea[k] != i) continue;
    int to = ea[k] == i ? eb[k] : ea[k];
    int tt = type_of(to);
    if (!curse && tt == SEAL && broken[to]) continue;
    if (curse && tt != SEAL) continue;
    if (INERT(ntype[to])) continue;
    if (qn >= MAXQ) { do_fail(); return; }
    q[qn].t = now + elen[k]; q[qn].to = to; q[qn].edge = k; q[qn].curse = curse; q[qn].seq = seqc++; q[qn].walker = -1; qn++;
  }
}
static void hit(int i, int curse, int via) {
  if (INERT(ntype[i])) return;
  int t = type_of(i);
  if (!curse && shell[i] > 0) { shell[i]--; return; }
  switch (t) {
    case SEAL:
      if (curse) {
        if (broken[i]) { broken[i] = 0; hp[i] = 1; } else { hp[i] = hp[i] + 1 > 4 ? 4 : hp[i] + 1; }
        return;
      }
      if (broken[i]) return;
      hp[i]--;
      if (hp[i] <= 0) { broken[i] = 1; emit_from(i, 0, -1); }
      break;
    case CURSE: if (!curse) do_fail(); break;
    case SHIELD:
      if (curse) return;
      if (sh[i] > 0) sh[i]--; else do_fail();
      break;
    case DEFLECT:
      if (curse || sh[i] <= 0) return;
      sh[i]--; emit_from(i, 1, via);
      break;
  }
}
static void explode(int p, int at) {
  spent[p] = 1; walk_target[p] = -1;
  for (int j = 0; j < incn[at]; j++) {
    int k = inc[at][j];
    if (cursed[k]) cursed[k] = 0;
    int o = ea[k] == at ? eb[k] : ea[k];
    if (curse_like_at(o)) { purified[o] = 1; hp[o] = 1; sh[o] = 0; }
  }
  if (curse_like_at(at)) { purified[at] = 1; hp[at] = 1; sh[at] = 0; }
}
static void walk_step(int p, int from, int idx) {
  int to = path[p][idx], k = edge_between(from, to);
  walk_target[p] = idx;
  if (k < 0) { explode(p, from); return; }
  if (qn >= MAXQ) { do_fail(); return; }
  q[qn].t = now + elen[k]; q[qn].to = to; q[qn].edge = k; q[qn].curse = 0; q[qn].seq = seqc++; q[qn].walker = p; qn++;
}
static int launch(int p, int ex) {
  if (ntype[p] != PURIFIER || spent[p] || walk_target[p] >= 0 || npath[p] == 0) return 0;
  explode_at[p] = (ex < 0 || ex >= npath[p]) ? npath[p] - 1 : ex;
  walk_step(p, p, 0);
  return 1;
}
static int tap(int i) {
  if (curse_like_at(i)) { do_fail(); return 1; }
  int t = type_of(i);
  if (t == DEFLECT || INERT(ntype[i]) || broken[i]) return 0;
  hit(i, 0, -1);
  return 1;
}
static void run(void) {
  int guard = 0;
  while (!failed) {
    if (++guard > 5000) { do_fail(); break; }
    int m = -1;
    for (int j = 0; j < qn; j++)
      if (m < 0 || q[j].t < q[m].t || (q[j].t == q[m].t && q[j].seq < q[m].seq)) m = j;
    if (m < 0) break;
    Ev ev = q[m];
    for (int j = m; j < qn - 1; j++) q[j] = q[j + 1];  // removeAt: 순서 유지
    qn--;
    now = ev.t;
    if (ev.walker >= 0) {
      int p = ev.walker, idx = walk_target[p];
      if (idx >= explode_at[p] || idx >= npath[p] - 1) explode(p, ev.to); else walk_step(p, ev.to, idx + 1);
    } else if (cursed[ev.edge]) {
      do_fail();
    } else {
      hit(ev.to, ev.curse, ev.edge);
    }
  }
}
static int add_shell(int i) {
  if (INERT(ntype[i]) || (type_of(i) == SEAL && broken[i]) || shell[i] >= 3) return 0;
  shell[i]++; return 1;
}
static int solved(void) {
  if (failed || qn) return 0;
  for (int i = 0; i < N; i++) if (type_of(i) == SEAL && !broken[i]) return 0;
  return 1;
}

typedef struct { int nc, ns, nl, c[4], s[4], l[8]; } Prep;
static Prep *preps; static int npreps;
static int cands[MAXE], ncands, targets[MAXN], ntargets, seals[MAXN], nseals;

static int test(const Prep *p, const int *taps, int k) {
  used++;
  reset();
  for (int j = 0; j < p->nc; j++) cut[p->c[j]] = 1;
  for (int j = 0; j < p->ns; j++) if (!add_shell(p->s[j])) return 0;
  for (int j = 0; j < p->nl; j++) {
    now = 0;
    if (!launch(p->l[2 * j], p->l[2 * j + 1])) return 0;
    run();
    if (failed) return 0;
  }
  for (int j = 0; j < k; j++) {
    now = 0;
    if (!tap(taps[j])) return 0;
    run();
    if (failed) return 0;
  }
  return solved();
}

static int lexcmp(const int *x, int nx_, const int *y, int ny_) {
  if (nx_ != ny_) return nx_ < ny_ ? -1 : 1;
  for (int i = 0; i < nx_; i++) if (x[i] != y[i]) return x[i] < y[i] ? -1 : 1;
  return 0;
}
static int prepcmp(const void *a, const void *b) {
  const Prep *p = a, *r = b;
  int tp = p->nc + p->ns + p->nl, tq = r->nc + r->ns + r->nl;
  if (tp != tq) return tp < tq ? -1 : 1;
  if (p->ns != r->ns) return p->ns < r->ns ? -1 : 1;
  if (p->nl != r->nl) return p->nl < r->nl ? -1 : 1;
  int c = lexcmp(p->c, p->nc, r->c, r->nc);
  if (c) return c;
  c = lexcmp(p->s, p->ns, r->s, r->ns);
  return c ? c : lexcmp(p->l, 2 * p->nl, r->l, 2 * r->nl);
}

static int cur[8], found[8], have, mode_count; static long okc, totc;
static const Prep *curprep; static int K;
static void rec(int start, int depth) {
  if (!mode_count && (have || used > budget)) return;
  if (depth == K) {
    int r = test(curprep, cur, K);
    if (mode_count) { totc++; okc += r; }
    else if (r) { have = 1; memcpy(found, cur, sizeof(int) * K); }
    return;
  }
  for (int i = start; i < nseals && (mode_count || !have); i++) { cur[depth] = seals[i]; rec(i, depth + 1); }
}

int main(void) {
  if (scanf("%d %d %d %d %d %ld", &N, &E, &maxTaps, &maxCuts, &maxShells, &budget) != 6) return 2;
  for (int i = 0; i < N; i++) {
    if (scanf("%lf %lf %d %d %d %d", &nx[i], &ny[i], &ntype[i], &nhp[i], &nsh[i], &npath[i]) != 6) return 2;
    if (npath[i] > 8) return 2;
    for (int j = 0; j < npath[i]; j++) if (scanf("%d", &path[i][j]) != 1) return 2;
  }
  for (int k = 0; k < E; k++) {
    if (scanf("%d %d %d %d", &ea[k], &eb[k], &edir[k], &ecursed[k]) != 4) return 2;
    double dx = nx[ea[k]] - nx[eb[k]], dy = ny[ea[k]] - ny[eb[k]];
    elen[k] = sqrt(dx * dx + dy * dy);
    inc[ea[k]][incn[ea[k]]++] = k; inc[eb[k]][incn[eb[k]]++] = k;
  }
  if (maxCuts > 4) maxCuts = 4;
  if (maxShells > 4) maxShells = 4;
  int has_pur = 0; for (int i = 0; i < N; i++) if (ntype[i] == PURIFIER) has_pur = 1;
  for (int i = 0; i < N; i++) {
    if (ntype[i] == SEAL || (has_pur && (ntype[i] == CURSE || ntype[i] == SHIELD))) seals[nseals++] = i;
    if (!INERT(ntype[i])) targets[ntargets++] = i;
  }
  for (int k = 0; k < E; k++) {
    if (ecursed[k]) continue;
    int a = ntype[ea[k]], b = ntype[eb[k]];
    if ((a == SEAL || INERT(a)) && (b == SEAL || INERT(b))) continue;
    if (edir[k] && (a == CURSE || a == SHIELD) && b == SEAL) continue;
    cands[ncands++] = k;
  }
  // 끊기 부분집합 × 보호막 중복조합
  int cap = 1 << 22; preps = malloc(sizeof(Prep) * cap); npreps = 0;
  int ci[4], si[4];
  // 부분집합 열거 (크기 0..maxCuts), 중복조합 열거 (크기 0..maxShells)
  int ncs = 0; static int CS[200000][5];
  for (int sz = 0; sz <= maxCuts; sz++) {
    int idx[4] = {0, 1, 2, 3};
    if (sz > ncands) break;
    while (1) {
      CS[ncs][0] = sz; for (int j = 0; j < sz; j++) CS[ncs][j + 1] = cands[idx[j]]; ncs++;
      int j = sz - 1; while (j >= 0 && idx[j] == ncands - sz + j) j--;
      if (j < 0) break; idx[j]++; for (int l = j + 1; l < sz; l++) idx[l] = idx[l - 1] + 1;
    }
  }
  int nss = 0; static int SS[200000][5];
  for (int sz = 0; sz <= maxShells; sz++) {
    int idx[4] = {0, 0, 0, 0};
    if (sz > 0 && ntargets == 0) break;
    while (1) {
      SS[nss][0] = sz; for (int j = 0; j < sz; j++) SS[nss][j + 1] = targets[idx[j]]; nss++;
      int j = sz - 1; while (j >= 0 && idx[j] == ntargets - 1) j--;
      if (j < 0) break; idx[j]++; for (int l = j + 1; l < sz; l++) idx[l] = idx[j];
    }
  }
  (void)ci; (void)si;
  // 정화 룬 출발 조합: 정화 룬마다 (안 보냄 | 순번 0..L-1). 최대 4개.
  int purs[MAXN], npurs = 0;
  for (int i = 0; i < N; i++) if (ntype[i] == PURIFIER && npath[i] > 0 && npurs < 4) purs[npurs++] = i;
  static int LS[20000][9]; int nls = 0;
  {
    int choice[4];
    for (int i = 0; i < npurs; i++) choice[i] = -1;
    while (1) {
      int m = 0; LS[nls][0] = 0;
      for (int i = 0; i < npurs; i++) if (choice[i] >= 0) { LS[nls][1 + 2 * m] = purs[i]; LS[nls][2 + 2 * m] = choice[i]; m++; }
      LS[nls][0] = m; nls++;
      // 다음 조합: 마지막 정화 룬부터 올린다 (첫 정화 룬이 가장 느리게 변해 사전순이 된다)
      int i = npurs - 1;
      while (i >= 0 && choice[i] == npath[purs[i]] - 1) { choice[i] = -1; i--; }
      if (i < 0) break;
      choice[i]++;
    }
  }
  for (int a = 0; a < ncs; a++) for (int b = 0; b < nss; b++) for (int d = 0; d < nls; d++) {
    if (npreps >= cap) break;
    Prep *p = &preps[npreps++]; p->nc = CS[a][0]; p->ns = SS[b][0]; p->nl = LS[d][0];
    for (int j = 0; j < p->nc; j++) p->c[j] = CS[a][j + 1];
    for (int j = 0; j < p->ns; j++) p->s[j] = SS[b][j + 1];
    for (int j = 0; j < 2 * p->nl; j++) p->l[j] = LS[d][j + 1];
  }
  qsort(preps, npreps, sizeof(Prep), prepcmp);

  for (K = 1; K <= maxTaps; K++) {
    for (int pi = 0; pi < npreps; pi++) {
      curprep = &preps[pi]; have = 0; mode_count = 0;
      rec(0, 0);
      if (have) {
        int sol[8]; memcpy(sol, found, sizeof(int) * K);
        mode_count = 1; okc = totc = 0; rec(0, 0);
        // 같은 크기(끊기 수·보호막 수)의 준비 동작 가운데 K번 탭으로 풀리는 것의 비율
        long pok = 0, ptot = 0; long okc0 = okc, totc0 = totc; const Prep *sp = curprep;
        for (int pj = 0; pj < npreps && ptot < 400; pj++) {
          if (preps[pj].nc != sp->nc || preps[pj].ns != sp->ns) continue;
          ptot++; curprep = &preps[pj]; have = 0; mode_count = 0; long save = budget; budget = 1L << 60; rec(0, 0); budget = save;
          pok += have;
        }
        curprep = sp; okc = okc0; totc = totc0;
        printf("OK %d %d %d %ld %ld %ld %ld %ld |", K, curprep->nc, curprep->ns, used, okc, totc, pok, ptot);
        for (int j = 0; j < curprep->nc; j++) printf(" %d", curprep->c[j]);
        printf(" |");
        for (int j = 0; j < K; j++) printf(" %d", sol[j]);
        printf(" |");
        for (int j = 0; j < curprep->ns; j++) printf(" %d", curprep->s[j]);
        printf(" |");
        for (int j = 0; j < 2 * curprep->nl; j++) printf(" %d", curprep->l[j]);
        printf("\n");
        return 0;
      }
      if (used > budget) { printf("NONE budget\n"); return 0; }
    }
  }
  printf("NONE\n");
  return 0;
}
