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
enum { SEAL, CURSE, SHIELD, DEFLECT, WARDEN };

static int N, E, maxTaps, maxCuts, maxShells;
static long budget, used;
static double nx[MAXN], ny[MAXN], elen[MAXE];
static int ntype[MAXN], nhp[MAXN], nsh[MAXN];
static int ea[MAXE], eb[MAXE], edir[MAXE];
static int inc[MAXN][MAXE], incn[MAXN];

typedef struct { double t; int to, edge, curse, seq; } Ev;
static int hp[MAXN], broken[MAXN], sh[MAXN], shell[MAXN], cut[MAXE];
static Ev q[MAXQ];
static int qn, seqc, failed;
static double now;

static void reset(void) {
  for (int i = 0; i < N; i++) {
    hp[i] = nhp[i]; broken[i] = 0; shell[i] = 0;
    sh[i] = ntype[i] == SHIELD ? nsh[i] : (ntype[i] == DEFLECT ? 1 : 0);
  }
  memset(cut, 0, sizeof(int) * E);
  qn = 0; seqc = 0; failed = 0; now = 0;
}
static void do_fail(void) { failed = 1; qn = 0; }
static void emit_from(int i, int curse, int except) {
  for (int j = 0; j < incn[i]; j++) {
    int k = inc[i][j];
    if (cut[k] || k == except) continue;
    if (edir[k] && ea[k] != i) continue;
    int to = ea[k] == i ? eb[k] : ea[k];
    if (!curse && ntype[to] == SEAL && broken[to]) continue;
    if (curse && ntype[to] != SEAL) continue;
    if (ntype[to] == WARDEN) continue;
    if (qn >= MAXQ) { do_fail(); return; }
    q[qn].t = now + elen[k]; q[qn].to = to; q[qn].edge = k; q[qn].curse = curse; q[qn].seq = seqc++; qn++;
  }
}
static void hit(int i, int curse, int via) {
  int t = ntype[i];
  if (t == WARDEN) return;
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
static int tap(int i) {
  int t = ntype[i];
  if (t == CURSE || t == SHIELD) { do_fail(); return 1; }
  if (t == DEFLECT || t == WARDEN || broken[i]) return 0;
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
    hit(ev.to, ev.curse, ev.edge);
  }
}
static int add_shell(int i) {
  if (ntype[i] == WARDEN || (ntype[i] == SEAL && broken[i]) || shell[i] >= 3) return 0;
  shell[i]++; return 1;
}
static int solved(void) {
  if (failed || qn) return 0;
  for (int i = 0; i < N; i++) if (ntype[i] == SEAL && !broken[i]) return 0;
  return 1;
}

typedef struct { int nc, ns, c[4], s[4]; } Prep;
static Prep *preps; static int npreps;
static int cands[MAXE], ncands, targets[MAXN], ntargets, seals[MAXN], nseals;

static int test(const Prep *p, const int *taps, int k) {
  used++;
  reset();
  for (int j = 0; j < p->nc; j++) cut[p->c[j]] = 1;
  for (int j = 0; j < p->ns; j++) if (!add_shell(p->s[j])) return 0;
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
  int tp = p->nc + p->ns, tq = r->nc + r->ns;
  if (tp != tq) return tp < tq ? -1 : 1;
  if (p->ns != r->ns) return p->ns < r->ns ? -1 : 1;
  int c = lexcmp(p->c, p->nc, r->c, r->nc);
  return c ? c : lexcmp(p->s, p->ns, r->s, r->ns);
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
  for (int i = 0; i < N; i++) if (scanf("%lf %lf %d %d %d", &nx[i], &ny[i], &ntype[i], &nhp[i], &nsh[i]) != 5) return 2;
  for (int k = 0; k < E; k++) {
    if (scanf("%d %d %d", &ea[k], &eb[k], &edir[k]) != 3) return 2;
    double dx = nx[ea[k]] - nx[eb[k]], dy = ny[ea[k]] - ny[eb[k]];
    elen[k] = sqrt(dx * dx + dy * dy);
    inc[ea[k]][incn[ea[k]]++] = k; inc[eb[k]][incn[eb[k]]++] = k;
  }
  if (maxCuts > 4) maxCuts = 4;
  if (maxShells > 4) maxShells = 4;
  for (int i = 0; i < N; i++) { if (ntype[i] == SEAL) seals[nseals++] = i; if (ntype[i] != WARDEN) targets[ntargets++] = i; }
  for (int k = 0; k < E; k++) {
    int a = ntype[ea[k]], b = ntype[eb[k]];
    if ((a == SEAL || a == WARDEN) && (b == SEAL || b == WARDEN)) continue;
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
  for (int a = 0; a < ncs; a++) for (int b = 0; b < nss; b++) {
    if (npreps >= cap) break;
    Prep *p = &preps[npreps++]; p->nc = CS[a][0]; p->ns = SS[b][0];
    for (int j = 0; j < p->nc; j++) p->c[j] = CS[a][j + 1];
    for (int j = 0; j < p->ns; j++) p->s[j] = SS[b][j + 1];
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
        printf("\n");
        return 0;
      }
      if (used > budget) { printf("NONE budget\n"); return 0; }
    }
  }
  printf("NONE\n");
  return 0;
}
