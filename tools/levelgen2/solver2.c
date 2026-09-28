// V2 솔버의 C 포트 (굽기용). rs2.py 의 World·solve·density 와 같은 규칙·같은 탐색 순서.
// 빌드: gcc -O2 -o solver2 solver2.c -lm   (주의: -ffast-math 금지. 동시 도착 순서가 부동소수 비교에 달려 있다)
// 입력(stdin):
//   N E S maxCuts maxLinks maxShells need core budget
//   nsrc src...
//   노드 N줄 "x y type hp shield npath path..."   type: 0 seal 1 source 2 core 3 conduit 4 curse 5 shield 6 deflect 7 warden 8 purifier
//   선 E줄 "a b directed cursed"
//   점선 자리 S줄 "a b"
// 출력: "NONE" / "NONE budget" / "OK c l s used good total | cuts | links | shells | launches(p j …)"
//   good/total = 최소 해와 같은 크기(끊기 c·잇기 l·껍데기 s)의 준비 조합 × 정화 선택 가운데 풀리는 비율 (풀이 밀도 v2)
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define MAXN 48
#define MAXE 160
#define MAXQ 8192
enum { SEAL, SOURCE, CORE, CONDUIT, CURSE, SHIELD, DEFLECT, WARDEN, PURIFIER };
#define INERT(t) ((t) == WARDEN || (t) == PURIFIER)
#define NON_EMIT(t) ((t) == CURSE || (t) == SHIELD || (t) == CORE || INERT(t))

static int N, E0, S, E, maxCuts, maxLinks, maxShells, need, core, nsrc, src[4];
static long budget, used;
static double nx[MAXN], ny[MAXN], elen[MAXE];
static int ntype[MAXN], nhp[MAXN], nsh[MAXN], npath[MAXN], path[MAXN][8];
static int ea[MAXE], eb[MAXE], edir[MAXE], ecursed[MAXE];
static int inc[MAXN][MAXE], incn[MAXN];

typedef struct { double t; int seq, to, edge, violet; } Ev;
static int hp[MAXN], broken[MAXN], relayed[MAXN], sh[MAXN], shell[MAXN], purified[MAXN], spent[MAXN];
static int cut[MAXE], off[MAXE], cursed[MAXE];
static Ev q[MAXQ];
static int qn, seqc, failed, got, released;
static double now;

static void reset(void) {
  for (int i = 0; i < N; i++) {
    hp[i] = nhp[i]; broken[i] = 0; relayed[i] = 0; shell[i] = 0; purified[i] = 0; spent[i] = 0;
    sh[i] = ntype[i] == SHIELD ? nsh[i] : (ntype[i] == DEFLECT ? 1 : 0);
  }
  for (int k = 0; k < E; k++) { cut[k] = 0; off[k] = k >= E0; cursed[k] = ecursed[k]; }
  qn = 0; seqc = 0; failed = 0; got = 0; released = 0; now = 0;
}
static void do_fail(void) { failed = 1; qn = 0; }
static int type_of(int i) { return purified[i] ? SEAL : ntype[i]; }
static int curse_like_at(int i) { int t = type_of(i); return t == CURSE || t == SHIELD; }
static int other(int k, int i) { return ea[k] == i ? eb[k] : ea[k]; }

static void emit(int i, int violet, int except) {
  for (int j = 0; j < incn[i]; j++) {
    int k = inc[i][j];
    if (cut[k] || off[k] || k == except) continue;
    if (edir[k] && ea[k] != i) continue;
    int to = other(k, i), tt = type_of(to);
    if (tt == SOURCE || INERT(ntype[to])) continue;
    if (violet && tt != SEAL) continue;
    if (!violet && tt == SEAL && broken[to]) continue;
    if (!violet && tt == CONDUIT && relayed[to]) continue;
    if (qn >= MAXQ) { do_fail(); return; }
    q[qn].t = now + elen[k]; q[qn].seq = seqc++; q[qn].to = to; q[qn].edge = k; q[qn].violet = violet; qn++;
  }
}
static void hit(int i, int violet, int via) {
  int t = type_of(i);
  if (!violet && shell[i] > 0) { shell[i]--; return; }
  switch (t) {
    case SEAL:
      if (violet) {
        if (broken[i]) { broken[i] = 0; hp[i] = 1; } else hp[i] = hp[i] + 1 > 4 ? 4 : hp[i] + 1;
        return;
      }
      if (broken[i]) return;
      if (--hp[i] <= 0) { broken[i] = 1; emit(i, 0, -1); }
      break;
    case CONDUIT:
      if (violet || relayed[i]) return;
      relayed[i] = 1; emit(i, 0, via);
      break;
    case CURSE: if (!violet) do_fail(); break;
    case SHIELD:
      if (violet) return;
      if (sh[i] > 0) sh[i]--; else do_fail();
      break;
    case DEFLECT:
      if (violet || sh[i] <= 0) return;
      sh[i]--; emit(i, 1, via);
      break;
    case CORE: if (!violet) got++; break;
  }
}
static int real_edge_between(int a, int b) {
  for (int j = 0; j < incn[a]; j++) { int k = inc[a][j]; if (k < E0 && (ea[k] == b || eb[k] == b)) return k; }
  return -1;
}
static void explode(int p, int at) {
  spent[p] = 1;
  for (int j = 0; j < incn[at]; j++) {
    int k = inc[at][j];
    if (k >= E0) continue;
    if (cursed[k]) cursed[k] = 0;
    int o = other(k, at);
    if (curse_like_at(o)) { purified[o] = 1; hp[o] = 1; sh[o] = 0; }
  }
  if (curse_like_at(at)) { purified[at] = 1; hp[at] = 1; sh[at] = 0; }
}
static int purify_at(int p, int j) {
  if (ntype[p] != PURIFIER || spent[p] || npath[p] == 0) return 0;
  if (j < 0) j = 0;
  if (j > npath[p] - 1) j = npath[p] - 1;
  int frm = p;
  for (int idx = 0; idx <= j; idx++) {
    int to = path[p][idx];
    if (real_edge_between(frm, to) < 0) break;
    frm = to;
  }
  explode(p, frm);
  return 1;
}
static int add_shell(int i) {
  int t = ntype[i];
  if (INERT(t) || t == CORE || t == SOURCE || (type_of(i) == SEAL && broken[i]) || shell[i] >= 3) return 0;
  shell[i]++;
  return 1;
}
static void run(void) {
  int guard = 0;
  while (!failed && qn) {
    if (++guard > 5000) { do_fail(); break; }
    int m = 0;
    for (int j = 1; j < qn; j++)
      if (q[j].t < q[m].t || (q[j].t == q[m].t && q[j].seq < q[m].seq)) m = j;
    Ev ev = q[m];
    q[m] = q[--qn];  // 순서는 (t, seq)로만 정해지므로 빈자리를 끝으로 메워도 된다
    now = ev.t;
    if (cursed[ev.edge]) do_fail(); else hit(ev.to, ev.violet, ev.edge);
  }
}

// ── 후보 ──
static int cands[MAXE], ncands, targets[MAXN], ntargets;
static int purs[4], npurs;
#define MAXLO 4096
static int LO[MAXLO][9], nlo;  // [m, p, j, p, j, …]

// 준비 동작 한 벌 시험
static int test(const int *cs, int c, const int *ls, int l, const int *ss, int s, const int *lo) {
  used++;
  reset();
  for (int j = 0; j < lo[0]; j++) if (!purify_at(lo[1 + 2 * j], lo[2 + 2 * j])) return 0;
  for (int j = 0; j < c; j++) { int k = cs[j]; if (cursed[k] || off[k]) return 0; cut[k] = 1; }
  for (int j = 0; j < l; j++) { int k = E0 + ls[j]; if (!off[k]) return 0; off[k] = 0; }
  for (int j = 0; j < s; j++) if (!add_shell(ss[j])) return 0;
  released = 1; now = 0;
  for (int j = 0; j < nsrc; j++) { broken[src[j]] = 1; emit(src[j], 0, -1); }
  run();
  return !failed && qn == 0 && got >= need;
}

// 조합 순회 (사전순): idx[0..k-1] ⊂ [0, n)
static int comb_first(int *idx, int k, int n) { if (k > n) return 0; for (int i = 0; i < k; i++) idx[i] = i; return 1; }
static int comb_next(int *idx, int k, int n) {
  int j = k - 1; while (j >= 0 && idx[j] == n - k + j) j--;
  if (j < 0) return 0;
  idx[j]++; for (int i = j + 1; i < k; i++) idx[i] = idx[i - 1] + 1;
  return 1;
}
// 중복조합 순회 (사전순)
static int multi_first(int *idx, int k, int n) { if (k > 0 && n == 0) return 0; for (int i = 0; i < k; i++) idx[i] = 0; return 1; }
static int multi_next(int *idx, int k, int n) {
  int j = k - 1; while (j >= 0 && idx[j] == n - 1) j--;
  if (j < 0) return 0;
  idx[j]++; for (int i = j + 1; i < k; i++) idx[i] = idx[j];
  return 1;
}

// 크기 (c, l, s)·정화 선택 lo 의 모든 조합을 사전순으로 돈다. mode 0: 첫 해에서 멈춤(out 채움), 1: 전부 세기.
static int oc[4], ol[4], os_[4];
static long good, total;
static int sweep(int c, int l, int s, const int *lo, int mode) {
  int ci[8], li[8], si[8], cs[8], ls[8], ss[8];
  if (!comb_first(ci, c, ncands)) return 0;
  do {
    for (int j = 0; j < c; j++) cs[j] = cands[ci[j]];
    if (!comb_first(li, l, S)) return 0;
    do {
      for (int j = 0; j < l; j++) ls[j] = li[j];
      if (!multi_first(si, s, ntargets)) break;
      do {
        for (int j = 0; j < s; j++) ss[j] = targets[si[j]];
        if (mode == 0 && used > budget) return -1;
        int r = test(cs, c, ls, l, ss, s, lo);
        if (mode == 1) { total++; good += r; }
        else if (r) { memcpy(oc, cs, sizeof(int) * c); memcpy(ol, ls, sizeof(int) * l); memcpy(os_, ss, sizeof(int) * s); return 1; }
      } while (multi_next(si, s, ntargets));
    } while (comb_next(li, l, S));
  } while (comb_next(ci, c, ncands));
  return 0;
}

static int locmp(const void *a, const void *b) {
  const int *x = a, *y = b;
  if (x[0] != y[0]) return x[0] < y[0] ? -1 : 1;
  for (int i = 1; i <= 2 * x[0]; i++) if (x[i] != y[i]) return x[i] < y[i] ? -1 : 1;
  return 0;
}

int main(void) {
  if (scanf("%d %d %d %d %d %d %d %d %ld", &N, &E0, &S, &maxCuts, &maxLinks, &maxShells, &need, &core, &budget) != 9) return 2;
  if (scanf("%d", &nsrc) != 1 || nsrc > 4) return 2;
  for (int j = 0; j < nsrc; j++) if (scanf("%d", &src[j]) != 1) return 2;
  if (N > MAXN || E0 + S > MAXE) return 2;
  for (int i = 0; i < N; i++) {
    if (scanf("%lf %lf %d %d %d %d", &nx[i], &ny[i], &ntype[i], &nhp[i], &nsh[i], &npath[i]) != 6 || npath[i] > 8) return 2;
    for (int j = 0; j < npath[i]; j++) if (scanf("%d", &path[i][j]) != 1) return 2;
  }
  E = E0 + S;
  for (int k = 0; k < E; k++) {
    if (k < E0) { if (scanf("%d %d %d %d", &ea[k], &eb[k], &edir[k], &ecursed[k]) != 4) return 2; }
    else { if (scanf("%d %d", &ea[k], &eb[k]) != 2) return 2; edir[k] = 0; ecursed[k] = 0; }
    double dx = nx[ea[k]] - nx[eb[k]], dy = ny[ea[k]] - ny[eb[k]];
    elen[k] = sqrt(dx * dx + dy * dy);
    inc[ea[k]][incn[ea[k]]++] = k; inc[eb[k]][incn[eb[k]]++] = k;
  }
  if (maxCuts > 6) maxCuts = 6;
  if (maxLinks > S) maxLinks = S;
  if (maxLinks > 6) maxLinks = 6;
  if (maxShells > 4) maxShells = 4;
  for (int k = 0; k < E0; k++) {
    if (ecursed[k]) continue;
    int a = ntype[ea[k]], b = ntype[eb[k]];
    if (INERT(a) || INERT(b)) continue;
    if (edir[k] && NON_EMIT(a)) continue;
    if (!edir[k] && NON_EMIT(a) && NON_EMIT(b)) continue;
    cands[ncands++] = k;
  }
  for (int i = 0; i < N; i++) if (!INERT(ntype[i]) && ntype[i] != CORE && ntype[i] != SOURCE) targets[ntargets++] = i;
  for (int i = 0; i < N; i++) if (ntype[i] == PURIFIER && npath[i] > 0 && npurs < 4) purs[npurs++] = i;
  {
    int choice[4];
    for (int i = 0; i < npurs; i++) choice[i] = -1;
    while (nlo < MAXLO) {
      int m = 0;
      for (int i = 0; i < npurs; i++) if (choice[i] >= 0) { LO[nlo][1 + 2 * m] = purs[i]; LO[nlo][2 + 2 * m] = choice[i]; m++; }
      LO[nlo][0] = m; nlo++;
      int i = npurs - 1;
      while (i >= 0 && choice[i] == npath[purs[i]] - 1) { choice[i] = -1; i--; }
      if (i < 0) break;
      choice[i]++;
    }
    qsort(LO, nlo, sizeof(LO[0]), locmp);  // rs2.launch_options 를 (길이, 사전순)으로 정렬한 것과 같은 순서
  }

  for (int tot = 0; tot <= maxCuts + maxLinks + maxShells; tot++)
    for (int s = 0; s <= tot && s <= maxShells; s++)
      for (int l = 0; l <= tot - s && l <= maxLinks; l++) {
        int c = tot - s - l;
        if (c > maxCuts) continue;
        for (int li = 0; li < nlo; li++) {
          int r = sweep(c, l, s, LO[li], 0);
          if (r < 0) { printf("NONE budget\n"); return 0; }
          if (r > 0) {
            long usedAt = used;
            good = total = 0;
            for (int lj = 0; lj < nlo; lj++) sweep(c, l, s, LO[lj], 1);
            printf("OK %d %d %d %ld %ld %ld |", c, l, s, usedAt, good, total);
            for (int j = 0; j < c; j++) printf(" %d", oc[j]);
            printf(" |");
            for (int j = 0; j < l; j++) printf(" %d", ol[j]);
            printf(" |");
            for (int j = 0; j < s; j++) printf(" %d", os_[j]);
            printf(" |");
            for (int j = 0; j < LO[li][0]; j++) printf(" %d %d", LO[li][1 + 2 * j], LO[li][2 + 2 * j]);
            printf("\n");
            return 0;
          }
        }
      }
  printf("NONE\n");
  return 0;
}
