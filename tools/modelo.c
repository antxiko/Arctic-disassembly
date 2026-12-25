/* Las reglas de Arctic escritas en C desde el listado (b01:9738-A0FC y 8770-88F7), y un buscador de soluciones por tandas.
   Cada bola son los mismos 15 bytes que la ficha del juego en 0xCA53, para poder compararlas con la RAM del cartucho. */
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <stdio.h>
typedef uint8_t u8; typedef uint16_t u16; typedef uint64_t u64;
#define EXP __declspec(dllexport)
#define MAXB 11
enum {TIPO, EST, VEL, DIR, PASO, CAS, RESTO, X, Y, PX, PY, LARGO, ALTO, LARGO0, VEL0, TAM};
typedef struct { u8 b[MAXB][TAM]; u8 n, izq, der, mal; } Est;
static u8 base[1024], fam[1024], tabla[0x4000];     /* rejilla, familia de aguja (1 izquierda, 2 derecha) y banco 1 */
static Est ini;
EXP Est act;

static u8 celda(const Est *s, int x, int y) {
    int i = ((y & 255) * 33 - y + x) & 1023;                       /* 32 y + x */
    return base[i] + (fam[i] == 1 ? s->izq * 0x20 : fam[i] == 2 ? s->der * 0x20 : 0);
}
EXP u8 luz[64][3], hoyo[64][3]; EXP int n_luz, n_hoyo, apunta = 0;      /* lo que se enciende y se apaga, para tools/dibujos.py */
static void enciende(int k, int x, int y) { if (apunta && n_luz < 64) { luz[n_luz][0] = k; luz[n_luz][1] = x; luz[n_luz++][2] = y; } }
static void pon_hoyo(int k, int x, int y) { if (apunta && n_hoyo < 64) { hoyo[n_hoyo][0] = k; hoyo[n_hoyo][1] = x; hoyo[n_hoyo++][2] = y; } }
static int mirada;                                  /* que familias de agujas se han mirado (para el buscador) */
static void vuelve(u8 *b) { b[DIR] = (b[DIR] + 8) & 15; b[PASO] = b[LARGO] - b[PASO]; }
/* b01:9E4D: un punto en su direccion; las impares alternan */
static void avanza(u8 *b) {
    int d = b[DIR], imp = b[PASO] & 1, x = 0, y = 0;
    switch (d) {
    case 0: y = -1; break; case 1: y = -1; if (!imp) x = 1; break; case 2: y = -1; x = 1; break; case 3: x = 1; if (imp) y = -1; break;
    case 4: x = 1; break; case 5: x = 1; if (imp) y = 1; break; case 6: x = 1; y = 1; break; case 7: y = 1; if (imp) x = 1; break;
    case 8: y = 1; break; case 9: y = 1; if (imp) x = -1; break; case 10: y = 1; x = -1; break; case 11: x = -1; if (!imp) y = 1; break;
    case 12: x = -1; break; case 13: x = -1; if (!imp) y = -1; break; case 14: y = -1; x = -1; break; case 15: y = -1; if (!imp) x = -1; break; }
    b[PX] += x; b[PY] += y; b[PASO]++;
}
static void delante(const u8 *b, int *x, int *y) {          /* 9855: la casilla de al lado, solo en cruz */
    *x = b[X]; *y = b[Y]; if (b[DIR] == 0) --*y; else if (b[DIR] == 8) ++*y; else if (b[DIR] == 4) ++*x; else --*x;
}
/* b01:97BA: lo que hace la casilla en el paso en que esta la bola */
static void casilla(const Est *s, u8 *b) {
    u8 v = celda(s, b[X], b[Y]); b[CAS] = v;
    if (v < 5) return;
    if (b[PASO] == 4) mirada |= fam[((b[Y] & 255) * 32 + b[X]) & 1023];
    if ((v < 0x10 || (v >= 0x20 && v < 0x60)) && b[PASO] != 4) return;
    if (v >= 0xB2) return;
    const u8 *p = tabla + ((tabla[0x19BD + 2 * v] | tabla[0x19BE + 2 * v] << 8) - 0x8000);
    for (; *p != 0xFF; p += 3) {
        if (*p != b[PASO]) continue;
        u8 q = p[1], d = p[2];
        if (!(q & 0xF0)) { if (q == b[DIR]) { b[DIR] = d; return; } continue; }
        switch (q & 0xF0) {
        case 0x20: { int x, y; delante(b, &x, &y); b[EST] = 2 + ((celda(s, x, y) & 1) ^ 1); pon_hoyo(b[EST] & 1, x, y); b[DIR] = (b[DIR] + 8) & 15; return; }
        case 0x30: { int k = d == 4 ? 2 : d == 0 ? 4 : d == 8 ? 6 : 0, v = d == 0 || d == 8; enciende(k, b[X] - v, b[Y] - !v); enciende(k + 1, b[X] + v, b[Y] + !v); }
                   if (d == b[DIR]) { b[VEL] = b[VEL] + 1 < 16 ? b[VEL] + 1 : 16; return; }
                   if (--b[VEL] == 0) { vuelve(b); b[VEL] = 1; } return;
        case 0x40: if (d == b[DIR]) { b[ALTO]--; b[VEL] = b[VEL] + 1 < 16 ? b[VEL] + 1 : 16; return; }
                   b[ALTO]++; if (--b[VEL] == 0) { b[DIR] = (b[DIR] + 8) & 15; b[ALTO]--; b[VEL] = 1; } return;
        case 0x50: if (d != b[DIR]) return;
                   if (!(q & 15)) { b[ALTO]++; if (--b[VEL] == 0) { vuelve(b); b[ALTO]--; b[VEL] = 1; } }
                   else { b[VEL] = b[VEL] + 1 < 16 ? b[VEL] + 1 : 16; b[ALTO]--; } return;
        default: vuelve(b); enciende(8, b[X], b[Y]); return;
        }
    }
}
static const int8_t DX[16] = {0, 0, 1, 1, 1, 1, 1, 0, 0, 0, -1, -1, -1, -1, -1, 0}, DY[16] = {-1, -1, -1, 0, 0, 0, 1, 1, 1, 1, 1, 0, 0, 0, -1, -1};
EXP int g_choque = 300;
/* b01:9F32: pasa a la casilla siguiente y mide cuanto dura */
static void pasa(const Est *s, u8 *b) {
    b[X] += DX[b[DIR]]; b[Y] += DY[b[DIR]]; b[PASO] = 0;
    u8 v = celda(s, b[X], b[Y]);
    if (v >= 0x1C && v < 0x20) b[LARGO] = 4;
    else if (v >= 0x78 && v < 0x80) b[LARGO] = tabla[0x1FD6 + v - 0x78] == b[DIR] ? 4 : 8;
    else if (v != 0x80) b[LARGO] = 8;
    casilla(s, b);
}
static int cruce(u8 v) { return v >= 0x86 && v < 0x9C && v != 0x90 && v != 0x91; }
/* b01:9FDE: choca con la primera que tenga a menos de 8 puntos y a la misma altura */
static void choques(Est *s, u8 *a) {
    int i;
    for (i = 0; i < s->n; i++) {
        u8 *o = s->b[i]; int dx, dy, d;
        if (!(cruce(a[CAS]) && cruce(o[CAS])) && a[ALTO] != o[ALTO]) continue;
        dx = (int8_t)(a[PX] - o[PX]); dy = (int8_t)(a[PY] - o[PY]); if (dx < 0) dx = -dx; if (dy < 0) dy = -dy;
        if (!(dx | dy) || dx >= 8 || dy >= 8) continue;
        d = ((a[DIR] - o[DIR]) & 15) - 4;
        if (d >= 0 && d < 9 && !(o[EST] & 2)) { vuelve(o); casilla(s, o); }
        if (!(a[EST] & 2)) vuelve(a);
        if (!(o[EST] & 2)) { u8 v = a[VEL]; a[VEL] = o[VEL]; o[VEL] = v; }
        if ((a[TIPO] == 3 && o[TIPO] < 2) || (o[TIPO] == 3 && a[TIPO] < 2)) s->mal = 1;
        avanza(a); return;
    }
}
static void vacia(const Est *s, const u8 *b) {             /* 8866: el hoyo que deja detras */
    int x = b[X], y = b[Y]; if (!apunta) return; if (b[DIR] == 0) y++; else if (b[DIR] == 8) y--; else if (b[DIR] == 4) x--; else x++;
    pon_hoyo((celda(s, x, y) & 1) ^ 1, x, y);
}
static void suelta(Est *s, int est) {                      /* 87E7 y 882E */
    int i; for (i = 0; i < s->n; i++) { u8 *b = s->b[i]; if ((b[EST] & 3) == est && !(b[EST] & 4)) { b[EST] = 4; b[LARGO] = 8; b[PASO] = 4; vacia(s, b); } }
}
enum {NADA, ABAJO, ARRIBA, DERECHA, IZQUIERDA, RETURN};
/* una vuelta del juego; devuelve 1 si esta resuelto, 2 si ha perdido */
static int vuelta(Est *s, int tecla) {
    int i;
    switch (tecla) {
    case ABAJO: suelta(s, 3); break; case ARRIBA: suelta(s, 2); break; case DERECHA: s->der ^= 1; break; case IZQUIERDA: s->izq ^= 1; break;
    case RETURN: suelta(s, 3); suelta(s, 2); }
    for (i = 0; i < s->n; i++) {
        u8 *b = s->b[i]; b[RESTO] = b[VEL];
        if (b[EST] & 2) continue;
        if (b[PASO] == b[LARGO]) pasa(s, b);
        for (;;) {
            avanza(b); if (b[EST] & 4) b[EST] = 0;
            choques(s, b); casilla(s, b); if (b[EST] & 2) break;
            if (b[PASO] == b[LARGO]) pasa(s, b);
            if (--b[RESTO] == 0) break;
        }
    }
    if (s->mal) return 2;
    for (i = 0; i < s->n; i++) { u8 *b = s->b[i]; if (b[TIPO] < 2 && !((b[EST] & 2) && (b[EST] & 1) == b[TIPO])) return 0; }
    return 1;
}
/* escenario: rejilla de 32 x 28 y bolas de 8 bytes, como las da la ROM */
EXP void carga(const u8 *banco1, const u8 *rejilla, const u8 *bolas, int n) {
    int i; memcpy(tabla, banco1, 0x4000); memset(base, 0, sizeof base); memcpy(base, rejilla, 896); memset(fam, 0, sizeof fam);
    for (i = 0; i < 896; i++) { u8 v = base[i]; fam[i] = v == 0x91 || (v >= 0x20 && v < 0x30) ? 1 : v == 0x90 || (v >= 0x30 && v < 0x50) ? 2 : 0; }
    memset(&ini, 0, sizeof ini); ini.n = n;
    for (i = 0; i < n; i++) { const u8 *q = bolas + 8 * i; u8 *b = ini.b[i];      /* 852C y 8796 */
        b[TIPO] = q[0]; b[EST] = 4; b[DIR] = q[2]; b[LARGO] = b[LARGO0] = q[3]; b[ALTO] = q[4]; b[X] = q[5]; b[Y] = q[6]; b[PX] = 8 * q[5] + 4;
        b[PY] = 8 * q[6] + 4; b[PASO] = 4; b[VEL] = b[VEL0] = q[7]; }
    act = ini;
}
EXP void reinicia(void) { act = ini; }
EXP int da_vuelta(int tecla) { return vuelta(&act, tecla); }
/* la vuelta en dos partes, como el juego: primero las teclas (hoyos que se vacian) y luego las bolas (luces y hoyos que se llenan) */
EXP void solo_teclas(int tecla) { n_hoyo = 0; apunta = 1; if (tecla == ABAJO || tecla == RETURN) suelta(&act, 3); if (tecla == ARRIBA || tecla == RETURN) suelta(&act, 2);
    if (tecla == DERECHA) act.der ^= 1; if (tecla == IZQUIERDA) act.izq ^= 1; apunta = 0; }
EXP int solo_bolas(void) { int r; n_luz = n_hoyo = 0; act.mal = 0; apunta = 1; r = vuelta(&act, NADA); apunta = 0; return r; }
EXP void hoyos_salida(void) { int i; n_hoyo = 0; apunta = 1; for (i = 0; i < act.n; i++) if (act.b[i][TIPO] < 2) vacia(&act, act.b[i]); apunta = 0; }
EXP int tam_est(void) { return sizeof(Est); }

/* ---------------------------------------------------------------- distancias: pasos hasta el hoyo de cada color, eligiendo las agujas */
static int dist[2][896 * 16];
static void una_bola(Est *s, int x, int y, int d) { memset(s, 0, sizeof *s); s->n = 1; u8 *b = s->b[0]; b[X] = x; b[Y] = y; b[DIR] = d; b[LARGO] = 8; b[VEL] = 8; }
EXP int sig[896 * 16][4]; static u8 fin[896 * 16][4], lon[896 * 16][4];
EXP void distancias(void) {
    int c, k, cambia; for (c = 0; c < 2; c++) for (k = 0; k < 896 * 16; k++) dist[c][k] = 1 << 20;
    for (k = 0; k < 896 * 16; k++) for (c = 0; c < 4; c++) {        /* de una casilla (entrando con esa direccion) a la siguiente */
        Est s; una_bola(&s, (k >> 4) & 31, k >> 9, k & 15); s.izq = c & 1; s.der = c >> 1; u8 *b = s.b[0]; int n = 0;
        sig[k][c] = -1; fin[k][c] = 0; lon[k][c] = 0; if (!base[k >> 4]) continue;
        { u8 v = celda(&s, b[X], b[Y]); if (v >= 0x1C && v < 0x20) b[LARGO] = 4; else if (v >= 0x78 && v < 0x80) b[LARGO] = tabla[0x1FD6 + v - 0x78] == b[DIR] ? 4 : 8; }
        casilla(&s, b); while (b[PASO] != b[LARGO] && n < 40 && !(b[EST] & 2)) { avanza(b); casilla(&s, b); n++; }
        if (b[EST] & 2) { fin[k][c] = 1 + (b[EST] & 1); lon[k][c] = n; continue; }
        pasa(&s, b); if (b[X] < 32 && b[Y] < 28) { sig[k][c] = (b[Y] * 32 + b[X]) << 4 | b[DIR]; lon[k][c] = n; }
        /* `pasa` ya ha aplicado la casilla nueva en el paso 0: lo de dentro se vuelve a hacer, y es lo mismo */
    }
    do { cambia = 0;
        for (k = 0; k < 896 * 16; k++) for (c = 0; c < 4; c++) { int q;
            for (q = 0; q < 2; q++) { int v = 1 << 20; if (fin[k][c]) { if (fin[k][c] - 1 == q) v = lon[k][c]; } else if (sig[k][c] >= 0) v = dist[q][sig[k][c]] + lon[k][c];
                if (v < dist[q][k]) { dist[q][k] = v; cambia = 1; } }
            /* un choque la da la vuelta: seguiria por la casilla de la que viene, en sentido contrario */
            if (c == 0 && base[k >> 4]) { int d = k & 15, x = ((k >> 4) & 31) - DX[d], y = (k >> 9) - DY[d];
                if (x >= 0 && x < 32 && y >= 0 && y < 28 && base[y * 32 + x]) for (q = 0; q < 2; q++) { int v = dist[q][(y * 32 + x) << 4 | ((d + 8) & 15)] + g_choque;
                    if (v < dist[q][k]) { dist[q][k] = v; cambia = 1; } } } }
    } while (cambia);
}
/* lo que le queda a una bola: si sale de un hoyo, desde la casilla de al lado (al hoyo donde esta no vuelve a entrar sin salir) */
static int queda(const u8 *b, int c) {
    int x = b[X], y = b[Y], v = base[y * 32 + x], mas = 0; const u8 *p;
    if (v >= 5 && v < 0xB2) { p = tabla + ((tabla[0x19BD + 2 * v] | tabla[0x19BE + 2 * v] << 8) - 0x8000); if (p[0] != 0xFF && p[1] == 0x20) { delante(b, &x, &y); mas = 4; } }
    return x < 32 && y < 28 ? dist[c][(y * 32 + x) << 4 | b[DIR]] + mas : 1 << 20;
}
EXP int distancia(int c, int x, int y, int d) { u8 b[TAM] = {0}; b[X] = x; b[Y] = y; b[DIR] = d; return queda(b, c); }

/* ---------------------------------------------------------------- citas
   Hay bolas que por su via no vuelven nunca a un hoyo suyo: necesitan que otra las haga dar la vuelta. Una cita es un sitio
   (casilla y rumbo) donde un choque la dejaria en buen camino; se mide lo que les falta a las dos hasta alli. */
#define NE (896 * 16)
#define MAXC 160
#define LEJOS (1 << 20)
static int seco[2][NE], nc_[2], valor[2][MAXC * 12]; static uint16_t ella[2][MAXC][NE], otra[2][MAXC][NE];
EXP int g_citas = 0; static int nh[2]; static uint16_t ah[2][12][NE]; EXP void hoyos_sueltos(void);
static void atras(uint16_t *t) {                            /* t[] trae 0 en las metas y 65535 en lo demas */
    int k, c, cambia; do { cambia = 0; for (k = NE - 1; k >= 0; k--) { if (!base[k >> 4]) continue; for (c = 0; c < 4; c++) if (sig[k][c] >= 0 && t[sig[k][c]] != 65535) { int v = t[sig[k][c]] + lon[k][c]; if (v < t[k]) { t[k] = v; cambia = 1; } } }
        for (k = 0; k < NE; k++) { if (!base[k >> 4]) continue; for (c = 0; c < 4; c++) if (sig[k][c] >= 0 && t[sig[k][c]] != 65535) { int v = t[sig[k][c]] + lon[k][c]; if (v < t[k]) { t[k] = v; cambia = 1; } } } } while (cambia);
}
static int vuelta_de(int k) { int d = k & 15, x = ((k >> 4) & 31) - DX[d], y = (k >> 9) - DY[d]; return x < 0 || x > 31 || y < 0 || y > 27 || !base[y * 32 + x] ? -1 : (y * 32 + x) << 4 | ((d + 8) & 15); }
EXP void citas(unsigned semilla) {
    int q, k, i, guarda = g_choque; static int vale[NE]; g_choque = 1 << 19; distancias(); g_choque = guarda; memcpy(seco, dist, sizeof seco); srand(semilla); hoyos_sueltos();
    /* a que estados llega alguna bola desde la salida */
    static u8 pisa[NE]; static int cola[NE]; int a = 0, z = 0; memset(pisa, 0, sizeof pisa);
    for (i = 0; i < ini.n; i++) { u8 b[TAM]; memcpy(b, ini.b[i], TAM); int x = b[X], y = b[Y]; delante(b, &x, &y); if (b[DIR] & 3) { x = b[X]; y = b[Y]; } if (x > 31 || y > 27) continue; k = (y * 32 + x) << 4 | b[DIR]; if (!pisa[k]) { pisa[k] = 1; cola[z++] = k; } }
    while (a < z) { k = cola[a++]; for (i = 0; i < 4; i++) if (sig[k][i] >= 0 && !pisa[sig[k][i]]) { pisa[sig[k][i]] = 1; cola[z++] = sig[k][i]; } }
    for (q = 0; q < 2; q++) { int n = 0; nc_[q] = 0;
        for (k = 0; k < NE; k++) { int r; int h, sirve = 0; if (!pisa[k] || (r = vuelta_de(k)) < 0) continue; for (h = 0; h < nh[q]; h++) sirve |= ah[q][h][k] == 65535 && ah[q][h][r] != 65535; if (sirve) vale[n++] = k; }
        while (n > MAXC) { int j = rand() % n; vale[j] = vale[--n]; }
        for (i = 0; i < n; i++) { int cx = (vale[i] >> 4) & 31, cy = vale[i] >> 9, dx, dy, d; memset(ella[q][i], 255, sizeof ella[q][i]); memset(otra[q][i], 255, sizeof otra[q][i]); ella[q][i][vale[i]] = 0; { int h; for (h = 0; h < nh[q]; h++) valor[q][i * 12 + h] = ah[q][h][vuelta_de(vale[i])] == 65535 ? 20000 : ah[q][h][vuelta_de(vale[i])]; }
            for (dy = -1; dy < 2; dy++) for (dx = -1; dx < 2; dx++) { int x = cx + dx, y = cy + dy; if (x < 0 || x > 31 || y < 0 || y > 27 || !base[y * 32 + x]) continue; for (d = 0; d < 16; d++) otra[q][i][(y * 32 + x) << 4 | d] = 0; }
            atras(ella[q][i]); atras(otra[q][i]); }
        nc_[q] = n; }
}
EXP int cuantas_citas(int q) { return nc_[q]; }
static int sitio(const u8 *b) {                             /* el estado de la bola; en un hoyo, la casilla por la que sale */
    int x = b[X], y = b[Y], v = base[y * 32 + x]; const u8 *p;
    if (v >= 5 && v < 0xB2) { p = tabla + ((tabla[0x19BD + 2 * v] | tabla[0x19BE + 2 * v] << 8) - 0x8000); if (p[0] != 0xFF && p[1] == 0x20) delante(b, &x, &y); }
    return x < 32 && y < 28 ? (y * 32 + x) << 4 | b[DIR] : 0;
}
static int bien(const u8 *b) { return (b[EST] & 2) && (b[EST] & 1) == b[TIPO]; }
EXP int g_cita = 200, g_peso = 2, g_reparto = 8;
#define MAXH 12
static int nh[2], hoyo_k[2][MAXH]; static uint16_t ah[2][MAXH][NE];   /* lo que falta hasta cada hoyo, sin choques */
EXP void hoyos_sueltos(void) {
    int q, k, i, d; nh[0] = nh[1] = 0;
    for (k = 0; k < 896; k++) { int v = base[k]; if (v != 0x13 && v != 0x80) continue;
        for (q = 0; q < 2; q++) { int ya = 0; for (d = 0; d < 16; d += 4) for (i = 0; i < 4; i++) if (fin[k << 4 | d][i] == 1 + q) ya = 1;
            if (!ya || nh[q] >= MAXH) continue; memset(ah[q][nh[q]], 255, sizeof ah[q][0]);
            for (d = 0; d < 16; d++) for (i = 0; i < 4; i++) if (fin[k << 4 | d][i] == 1 + q) ah[q][nh[q]][k << 4 | d] = lon[k << 4 | d][i];
            atras(ah[q][nh[q]]); hoyo_k[q][nh[q]++] = k; } }
}
EXP int cuantos_hoyos(int q) { return nh[q]; }
/* por etapas: basta con que haya `meta` bolas en casa, contando solo los hoyos marcados en `cuenta` */
EXP u8 cuenta[1024]; EXP int meta = 0;
static int en_casa(const Est *s) { int i, n = 0; for (i = 0; i < s->n; i++) { const u8 *b = s->b[i]; if (b[TIPO] < 2 && bien(b) && cuenta[b[Y] * 32 + b[X]]) n++; } return n; }
EXP int aplica(int marca) { int p = 0, op = marca >> 4; while (!(marca >> p & 1)) p++; act.izq = p & 1; act.der = p >> 1; return vuelta(&act, op == 3 ? RETURN : op == 1 ? ABAJO : op == 2 ? ARRIBA : NADA); }
EXP void desde_aqui(void) { ini = act; }
EXP int cuantas_en_casa(void) { return en_casa(&act); }
static int cuesta(const Est *s, int soltar) {
    int i, j, q, h, total = 0, u = 0, ss[MAXB]; for (i = 0; i < s->n; i++) ss[i] = sitio(s->b[i]);
    for (q = 0; q < 2; q++) {
        static int dp[1 << MAXH], dn[1 << MAXH]; int N = 1 << nh[q], m; for (m = 1; m < N; m++) dp[m] = LEJOS; dp[0] = 0;
        for (i = 0; i < s->n; i++) { const u8 *b = s->b[i]; int c[MAXH], falta = 0, en = (b[EST] & 2) ? b[Y] * 32 + b[X] : -1; if (b[TIPO] != q) continue;
            for (h = 0; h < nh[q]; h++) { if (hoyo_k[q][h] == en) { c[h] = 0; continue; } if (meta && !cuenta[hoyo_k[q][h]]) { c[h] = 1500; continue; } int v = ah[q][h][ss[i]]; c[h] = v == 65535 ? LEJOS : v + 20 + (en >= 0 ? soltar : 0); if (v == 65535) falta = 1; }
            if (falta) for (m = 0; m < nc_[q]; m++) { int d = ella[q][m][ss[i]], o = 65535, k; if (d == 65535) continue;
                for (j = 0; j < s->n; j++) if (j != i && s->b[j][TIPO] != 3) { int v = otra[q][m][ss[j]]; if (v != 65535 && (s->b[j][EST] & 2)) v += soltar; if (v < o) o = v; }
                if (o == 65535) continue; k = g_cita + (d > o ? d : o) + (d < o ? d : o) / g_peso + (en >= 0 ? soltar : 0);
                for (h = 0; h < nh[q]; h++) { int w = k + valor[q][m * MAXH + h] / 2; if (w < c[h]) c[h] = w; } }
            for (m = 0; m < N; m++) dn[m] = LEJOS;
            for (m = 0; m < N; m++) if (dp[m] < LEJOS) for (h = 0; h < nh[q]; h++) if (!(m >> h & 1)) { int w = dp[m] + (c[h] > 6000 ? 6000 : c[h]); if (w < dn[m | 1 << h]) dn[m | 1 << h] = w; }
            memcpy(dp, dn, sizeof(int) * N);
        }
        { int mj = LEJOS; for (m = 0; m < N; m++) if (dp[m] < mj) mj = dp[m]; total += mj; }
    }
    return total;
}
/* ---------------------------------------------------------------- el buscador
   Un estado son solo las bolas: las agujas se eligen cuando una bola las pisa, y de cada vuelta se guarda que posturas valian
   (bit 2 x derecha + izquierda) y que se soltaba. tools/modelo.py lo convierte despues en teclas, una por vuelta como mucho. */
typedef struct { Est s; int coste, padre; u8 marca; } Cand;
static u64 revuelve(const Est *s) {
    u64 h = 1469598103934665603ULL; int i, j;
    for (i = 0; i < s->n; i++) for (j = 0; j < LARGO0; j++) { if (j == RESTO || j == CAS) continue; h = (h ^ s->b[i][j]) * 1099511628211ULL; }
    h ^= h >> 29; h *= 0xBF58476D1CE4E5B9ULL; return h ^ h >> 32;
}
static int casa(const Est *s) { int i, m = 0; for (i = 0; i < s->n; i++) if (s->b[i][TIPO] < 2 && bien(s->b[i])) m |= 1 << i; return m; }
static int puntos(const Est *s, int soltar) {
    int i, t = 0; if (g_citas) return cuesta(s, soltar);
    for (i = 0; i < s->n; i++) { const u8 *b = s->b[i]; if (b[TIPO] > 1 || bien(b)) continue;
        int k = queda(b, b[TIPO]); if (k > 3000) k = 3000; t += k + ((b[EST] & 2) ? soltar : 0) + 20; }
    return t;
}
static int cmp(const void *a, const void *b) { int x = ((const int *)a)[0], y = ((const int *)b)[0]; return x < y ? -1 : x > y; }
static unsigned rn = 1; static int azar(void) { rn = rn * 1664525 + 1013904223; return rn >> 16 & 0x7FFF; }
/* devuelve las vueltas o -1; sal: por vuelta, posturas validas (bits 0-3) y lo soltado (bits 4 abajo, 5 arriba) */
EXP int busca(int ancho, int vueltas, int soltar, int cadencia, int ruido, int cupos, unsigned semilla, int bits, u8 *sal, int *info) {
    int cn = ancho * 4; rn = semilla + 1;
    Cand *a = malloc(sizeof(Cand) * ancho), *c = malloc(sizeof(Cand) * cn); int (*o)[2] = malloc(sizeof(int[2]) * cn);
    int **pad = calloc(vueltas + 1, sizeof(int *)); u8 **tec = calloc(vueltas + 1, sizeof(u8 *));
    u64 HB = 1ULL << bits, *vis = calloc(HB, 8), llenos = 0;
    int na = 1, t, i, k, res = -1, gana = -1, pico = 0; a[0].s = ini; a[0].coste = 0; a[0].padre = 0; a[0].marca = 0;
    for (t = 0; t < vueltas && na; t++) {
        int nc = 0;
        for (i = 0; i < na && res < 0; i++) {
            int h2 = 0, h3 = 0, mueve = 0, op;
            for (k = 0; k < a[i].s.n; k++) { int e = a[i].s.b[k][EST]; if (e & 2) { if (e & 1) h3 = 1; else h2 = 1; } else mueve |= a[i].s.b[k][TIPO] < 2; }
            for (op = 0; op < 4; op++) {
                if (((op & 1) && !h3) || ((op & 2) && !h2) || (op && mueve && (t + i) % cadencia)) continue;
                int hecho = 0, p;
                for (p = 0; p < 4 && nc < cn; p++) {
                    if (hecho >> p & 1) continue;
                    Cand *q = &c[nc]; q->s = a[i].s; q->s.izq = p & 1; q->s.der = p >> 1; mirada = 0;
                    int r = vuelta(&q->s, op == 3 ? RETURN : op == 1 ? ABAJO : op == 2 ? ARRIBA : NADA);
                    int m = 0, z; for (z = 0; z < 4; z++) if (!((z ^ p) & mirada)) m |= 1 << z; hecho |= m;
                    if (r == 2) continue;
                    q->padre = i; q->marca = m | op << 4;
                    if (meta ? en_casa(&q->s) >= meta : r == 1) { res = t + 1; gana = nc; break; }
                    u64 h = revuelve(&q->s); if (!h) h = 1; u64 w = h & (HB - 1); int pr = 0, ya = 0;
                    while (vis[w] && pr++ < 12) { if (vis[w] == h) { ya = 1; break; } w = (w + 1) & (HB - 1); }
                    if (ya) continue; if (!vis[w]) llenos++; vis[w] = h;
                    q->coste = puntos(&q->s, soltar) + (ruido ? azar() % ruido : 0); nc++;
                }
                if (res > 0) break;
            }
        }
        if (res > 0) { pad[t] = malloc(4); tec[t] = malloc(1); pad[t][0] = c[gana].padre; tec[t][0] = c[gana].marca; break; }
        if (nc > pico) pico = nc;
        for (i = 0; i < nc; i++) { o[i][0] = c[i].coste; o[i][1] = i; }
        if (nc > ancho) qsort(o, nc, sizeof o[0], cmp);
        { static int cupo[1 << MAXB]; int max = nc > ancho ? ancho / cupos + 1 : ancho; memset(cupo, 0, sizeof cupo); na = 0;
          int cab = nc < ancho ? nc : ancho; pad[t] = malloc(4 * (cab + 1)); tec[t] = malloc(cab + 1);
          for (i = 0; i < nc && na < ancho; i++) { Cand *q = &c[o[i][1]]; if (cupo[casa(&q->s)]++ >= max) continue; a[na] = *q; pad[t][na] = q->padre; tec[t][na++] = q->marca; } }
    }
    info[0] = pico; info[1] = t; info[2] = na; info[3] = (int)(llenos >> 10);
    if (res > 0) { int q = 0; for (t = res - 1; t >= 0; t--) { sal[t] = tec[t][q]; q = pad[t][q]; } }
    for (t = 0; t < vueltas; t++) { free(pad[t]); free(tec[t]); } free(pad); free(tec); free(a); free(c); free(o); free(vis);
    return res;
}
